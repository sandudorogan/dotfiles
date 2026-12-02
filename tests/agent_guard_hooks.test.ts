import { describe, expect, test } from "bun:test";
import { mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { addedComments } from "../dot_claude/hooks/executable_no-comments.ts";

const tmp = mkdtempSync(join(tmpdir(), "agent-guard-"));

const run = (script: string, args: string[], stdin = "") =>
  Bun.spawnSync([script.endsWith(".ts") ? "bun" : "bash", script, ...args], { stdin: Buffer.from(stdin) });

describe("no-comments", () => {
  const edit = (file_path: string, old_string: string, new_string: string) =>
    addedComments({ tool_name: "Edit", tool_input: { file_path, old_string, new_string } });

  test("flags comment lines an Edit adds", () => {
    expect(edit("a.cljs", "(inc x)", ";; bump it\n(inc x)")).toEqual([";; bump it"]);
    expect(edit("a.py", "x = 1", "# set x\nx = 1")).toEqual(["# set x"]);
    expect(edit("a.ts", "f()", "// call f\n/* or not */\nf()")).toEqual(["// call f", "/* or not */"]);
  });

  test("keeps comments that were already there", () => {
    expect(edit("a.clj", ";; old\n(f)", "  ;; old\n(g)")).toEqual([]);
  });

  test("allows docstrings, pragmas and shebangs", () => {
    expect(edit("a.ts", "f()", "/** Public API. */\n// eslint-disable-next-line\nf()")).toEqual([]);
    expect(edit("a.py", "", "#!/usr/bin/env python\nimport x  # noqa\n# type: ignore")).toEqual([]);
    expect(edit("a.sh", "", "#!/bin/bash\n# shellcheck disable=SC2086")).toEqual([]);
  });

  test("ignores files that are not code", () => {
    expect(edit("README.md", "", "# Title")).toEqual([]);
    expect(edit("deps.edn", "", ";; why")).toEqual([]);
  });

  test("a Write of a new file flags all its comments", () => {
    const file_path = join(tmp, "new.clj");
    expect(
      addedComments({ tool_name: "Write", tool_input: { file_path, content: "(ns x)\n; hi" } }),
    ).toEqual(["; hi"]);
  });

  test("the script exits 2 and tells the agent what to do", () => {
    const input = { tool_name: "Edit", tool_input: { file_path: "a.clj", old_string: "", new_string: ";; why" } };
    const res = run("dot_claude/hooks/executable_no-comments.ts", [], JSON.stringify(input));
    expect(res.exitCode).toBe(2);
    expect(res.stderr.toString()).toContain("no explanatory comments");
  });
});

describe("cljfmt-fix", () => {
  const hook = "dot_claude/hooks/executable_cljfmt-fix.sh";
  const payload = (file_path: string) => JSON.stringify({ tool_input: { file_path } });

  test("formats a Clojure file in place", () => {
    const f = join(tmp, "fmt.clj");
    writeFileSync(f, "(defn f [x]\n      (inc x))\n");
    expect(run(hook, [], payload(f)).exitCode).toBe(0);
    expect(readFileSync(f, "utf8")).toBe("(defn f [x]\n  (inc x))\n");
  });

  test("reports unparsable code back to the agent", () => {
    const f = join(tmp, "broken.clj");
    writeFileSync(f, "(defn f [x]\n");
    const res = run(hook, [], payload(f));
    expect(res.exitCode).toBe(2);
    expect(res.stderr.toString()).toContain("cljfmt could not format");
  });

  test("skips other files", () => {
    expect(run(hook, [], payload(join(tmp, "x.ts"))).exitCode).toBe(0);
  });
});

describe("no-ai-trailer", () => {
  const hook = "dot_config/git/hooks/executable_no-ai-trailer";
  const msg = (text: string) => {
    const f = join(tmp, `msg-${Math.random()}`);
    writeFileSync(f, text);
    return run(hook, [f]);
  };

  test("rejects AI co-author and generated-with lines", () => {
    expect(msg("fix: x\n\nCo-Authored-By: Claude Opus <noreply@anthropic.com>\n").exitCode).toBe(1);
    expect(msg("fix: x\n\n🤖 Generated with [Claude Code](https://claude.com)\n").exitCode).toBe(1);
  });

  test("allows human co-authors and template comments", () => {
    expect(msg("fix: x\n\nCo-authored-by: Jane <jane@example.com>\n").exitCode).toBe(0);
    expect(msg("fix: x\n# Co-Authored-By: Claude is banned\n").exitCode).toBe(0);
  });
});

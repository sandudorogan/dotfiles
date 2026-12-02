#!/usr/bin/env bun
import { dirname, basename, extname } from "node:path";

type Input = {
  tool_name: string;
  tool_input: { file_path?: string; old_string?: string; new_string?: string; content?: string };
};

const markers: Record<string, RegExp> = {
  clj: /^\s*;/,
  py: /^\s*#(?!!|\s*(type:|noqa|pragma|fmt:|pyright:|ruff:))/,
  sh: /^\s*#(?!!|\s*shellcheck)/,
  js: /^\s*(\/\/(?!\s*(eslint|@ts-|prettier|biome))|\/\*(?!\*))/,
};

const langs: Record<string, string> = {
  ".clj": "clj", ".cljs": "clj", ".cljc": "clj", ".bb": "clj",
  ".py": "py",
  ".sh": "sh", ".bash": "sh", ".zsh": "sh",
  ".js": "js", ".mjs": "js", ".jsx": "js", ".ts": "js", ".tsx": "js",
};

const lines = (s = "") => s.split("\n");

const committed = (file: string) => {
  const git = Bun.spawnSync(["git", "show", `HEAD:./${basename(file)}`], { cwd: dirname(file) });
  return git.success ? git.stdout.toString() : "";
};

export const addedComments = ({ tool_name, tool_input }: Input) => {
  const marker = markers[langs[extname(tool_input.file_path ?? "")]];
  if (!marker) return [];
  const [before, after] =
    tool_name === "Edit"
      ? [tool_input.old_string, tool_input.new_string]
      : [committed(tool_input.file_path!), tool_input.content];
  const existing = new Set(lines(before).map((l) => l.trim()));
  return lines(after).filter((l) => marker.test(l) && !existing.has(l.trim()));
};

if (import.meta.main) {
  const input: Input = await Bun.stdin.json();
  const hits = addedComments(input);
  if (hits.length) {
    console.error(
      [
        `You added code comments to ${input.tool_input.file_path}:`,
        ...hits.map((l) => `  ${l.trim()}`),
        "",
        "Policy: no explanatory comments. Delete them and make the code say it instead:",
        "rename, extract a well-named function, or simplify. Docstrings for public API stay.",
      ].join("\n"),
    );
    process.exit(2);
  }
}

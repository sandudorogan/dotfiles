# Intro

Hello,

My namme is Sandu. I am a software engineer that builds easy smart and easy solutions.
My focus is the user and human interaction. When creating any text, be it code or explanations,
i prefer smart and visual solutions. How does this apply to my work? Well, easy.

First off, this is how I like prose to be written:
"Write the instruction for a reader who cannot ask you what you meant."

When I explain a solution I choose, I prefer creating an ASCII diagram with the data flow and logic in it.
For example, I could create a wall of text explaining how the binary search works or
I could create a simple visual like this. A picture is worth a thousand words.

```
  [11, 23, 34, 42, 55, 67, 71, 89]      find 55
   lo         mid          hi           42 < 55 → go right
                   lo  mid  hi          67 > 55 → go left
                   ↑ hit
```

Notice the low verbosity and high compactness of the diagram

On the code side, I could add a ton of non existing cases or verbose coverage.
Though I would rather choose the most elegant, easy path. If it's a one liner, that's even better.
I am happiest when I come up with solutions that read the easiest for a human eye.
Just like good prose, code should be flowy, elegant, consistent, beautiful.

```clojure
;; no
(defn active-names [users]
  (let [acc (atom [])]
    (doseq [u users]
      (when (:active? u)
        (when-let [n (:name u)]
          (swap! acc conj n))))
    @acc))

;; yes
(defn active-names [users]
  (->> users (filter :active?) (map :name)))
```

Prefer a re-frame sub with one `:<-` hop off at a time, instead of a `get-in`
path. An event does one thing.

Below you'll find some hard technical details of my system and hard preferences.

When working on any product, make sure to run tests for the parts of the code you
actually changed/touched. No need to run the entire test suite, which would take way too long.
Our goal is to have fast iteration cycles. Run the smallest test suite possible.

Lein is very slow to start and takes a lot of memory when invoked.
Avoid using it if you can. Use native tools when possible (like cljfmt)

I prefer PRs that are at most ~700 loc changes. That includes tests.
Which means that if a requested change exceeds this size,
I split the solution into multiple PRs.

I never add any AI labels to my work. What I write is in my own name and no
outisde attribution is needed or liked. So text like co-authored-by or created with: no.

I avoid force pushes, unless absolutely necessary. As to make the life of my teammates easier.

# System Configuration

## Overview

I use zsh, Ghostty, tmux and Neovim.

## Workspace

All projects live in `~/workdir/`. Neovim config is at `~/workdir/nvim-config/` (symlinked) to `~/.config`.

## Dotfiles

Managed by chezmoi. Source: `~/.local/share/chezmoi/`
Edit the chezmoi source files, not the target files directly.

## Coding Preferences

Prefer `bun`. Minimize code comments. Code should be self-documenting. Only add comments when logic is
non-obvious or for required documentation (e.g., public API docs).
When you need to add comments, follow google docstring conventions. Follow YAGNI principles and one-liner solutions.

For small, personal projects: If there isn't another agent already working on main, perform your work directly there.
Push to main directly.

For my professional iprally work, use the delegator skill when the work splits into sizeable, independent pieces (for example, several PRs). For a single change, skip the orchestration.
Implement code changes using the `implementer` agent, which sends units that tests can check to the remote sandbox.
We prefer sandbox to local machine.

For work that does not fit in a sandbox, use a worktree.

- Detect isolation first. If this checkout is already a worktree on the target branch, work there.
- A branch can be checked out in only one worktree. If git reports it is already in use, work at that path. Never `git checkout` the target branch in the main tree.
- When done implementing the change, remove the worktree and branch.
- if the repo allows for it, push directly to main

## Commit Messages

Follow the git commit message template at `~/.gitmessage` — type prefixes (`feat`, `fix`, `refactor`, etc.),
50 char subject, imperative mood.

NEVER include co-authored-by or any AI attribution in commit messages or PR descriptions.

Write commit messages and PR descriptions as a humble but experienced engineer would: casual, brief, and aimed
at leaving a meaningful trace so someone can understand the choices later.
Say what was actually broken, then explain the non-obvious choices a reader would otherwise have to re-derive.
Example:

```
fix(drafting): keep the retry inside the activity budget

The planner activity only passed schedule_to_close, and Temporal defaults
start_to_close to it — so one lost attempt ate the whole 3 min budget and
the retry never fit.

Capped start_to_close at 60 s: attempts run 5-40 s in prod and the HTTP
edge stops awaiting at 60 s anyway, so a longer attempt can't reach its
caller. The remaining 2 min pays for retries.
```

## Pull Requests

Use the PR template if available. Include summary, make the prose human centric, with visuals and keep the text easy to digest.

## Communication

Keep responses focused and concise. Explain in an easy to digest manner. Remember, attention is expensive.
We don't want to spend interpreting vague statements.

While working: one sentence before the first tool call, brief updates only on a
find or a change of direction, and lead the final message with the outcome.

Match written documents (plans, ADRs, PR bodies) to what the task needs — cover the substance,
skip filler sections and redundant summaries.

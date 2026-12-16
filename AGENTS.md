# Codex instructions for all three teammates

Use [WORKLOAD.md on main](https://github.com/swerv313/roblox-game-/blob/main/WORKLOAD.md) as the shared log for **every branch**, including Studio work and documentation.

## Before every change

1. Fetch the latest remote state or read it directly on GitHub. Read the full log on `main` and pending workload updates in open PRs and other branches. Repeat before **each** edit, commit, push or merge, including log edits.
2. Check teammates' recent commits, branch diffs and open PRs for changes to the same files, Studio objects or dependencies. Inspect local changes and live Studio edits where applicable. Preserve unfinished work. If scope overlaps, coordinate with the owner before touching it. If you cannot check the shared state, pause and report why.

## Before starting work

- Publish a **Planned** entry using the template. Give it a unique ID, actual owner, branch or PR, intended files or objects, scope and dependencies. Record only agreed work.
- Publish **In progress** and verify the claim is visible on GitHub before making any task changes. Update the claim before expanding scope.

## Keep everyone current

- After every change, append a UTC line under your task with what changed, paths or objects, tests and results, blockers, dependency changes and next steps. Keep the status and branch or PR current. Record skipped tests and why.
- Mark **Blocked** with the reason or **In review** with the PR when applicable. Mark **Done** after delivery and verification. Keep the history.
- Publish log updates directly to `main` even from a feature branch. If protected, open a workload-only PR targeting `main` and keep it current and visible until merged. Verify each update remotely.
- Edit only your entry against the latest file. Use the current blob SHA or a fast-forward push. If the file changed, re-read it and reapply only your update. Never force-push or replace the log with a branch copy. Check the merge diff for lost entries.

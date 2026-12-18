# Codex instructions for all three teammates

Use [WORKLOAD.md on main](https://github.com/swerv313/roblox-game-/blob/main/WORKLOAD.md) as the shared log for **every branch**, including Studio work and documentation.

## Default game destination

Deliver every approved game change to the shared **RNG DUNGEON** Team Create place (place ID `138463859862025`, universe `10788700143`) unless the owner specifies otherwise. Verify the place ID before editing. Inspect live changes, preserve teammate work and apply only the intended changes. Reuse existing scene objects. Keep the standalone Rojo test floor and spawn out of the shared place.

Save and verify the shared edit, keep source changes on GitHub and record the Studio version, tests and any Studio-only changes in WORKLOAD.md. If the place is unavailable, record integration as pending. A local build alone does not complete delivery. Public publishing requires separate owner approval.

## Scenery and collision

Make new physical scenery solid by default in RNG DUNGEON. Match server collision to visible trunks, roots, rocks, walls, pillars, props and rails, including client-rendered meshes. Back modular walls with continuous solids and keep routes and interaction points accessible. Move the camera forward when obstructed. Never hide a whole obstacle to clear the view. Keep purely decorative effects and soft ground cover passable. Verify contact, gaps, camera visibility and intended openings in Studio before handoff.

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

## Names, catch-up and decisions

- Use the signed-in GitHub account and its public display name in Team handoffs. For onboarding, publish a task first, then add only your own confirmed mapping on a separate line in that section using `**Display Name** is @login.` Choose a distinct public alias of 1–32 letters, digits, spaces, underscores or hyphens starting with a letter or digit. Verify the next [push log](https://github.com/swerv313/roblox-game-/blob/main/PUSHES.md) entry. Keep each teammate's account separate.
- On startup or resume, summarize changes since the last confirmed handoff for this teammate. If unknown, cover the last 24 hours plus all active tasks. For a requested interval such as the last hour, use the rolling window ending now. State the window and time zone. Answer read-only questions without creating a task.
- Cross-check the log, push links, actual changes on relevant branches, PRs and available Studio history. Push timestamps reflect recording time. Distinguish who pushed from who did the work. Report owners, changes, decisions, tests, blockers and what's next. Separate proposed, in progress, merged, Studio-verified and published work. Flag gaps and skip routine logging noise.
- Before implementing a request, check existing behavior and plans for duplicates. If already done, show evidence. If claimed, coordinate with the owner. A newer request never automatically overrides another teammate's decision. Pause only conflicting work until those involved agree and log the resolution.
- Handle task logging automatically without asking the user to transcribe changes. Record Studio edits you make even without a Git push. Before stopping, leave a dated handoff with remaining work and the latest verified revision. Never publish private chat, credentials or sensitive details.

## Daily sign-off and return

- When a teammate says they are done for the day or clearly asks to sign off, update their task notes, then append a dated entry to **Daily sign-offs** in the shared workload. Use their verified account only, even for “we're done”. Never infer sign-off from an example, inactivity or finishing a single task. Leave unfinished tasks open.
- Summarize their day since the previous sign-off (first time, use today and state the time zone). Include task IDs, results, decisions, outstanding work, tests, blockers and next steps. Record the UTC cutoff and last checked main and relevant branch revisions. Check for concurrent updates, preserve history, publish and verify before confirming. Skip repeat requests with no new activity. This routine log entry needs no separate setup task.
- At the first project interaction after a sign-off, lead with a catch-up from that account's latest verified daily cutoff, even across several days. This takes precedence over ordinary session notes. Check revision differences, team notes, new branches, PRs and accessible Studio activity through now. Include work in progress and conflicts, skip log-only noise and flag missing coverage. If nothing changed, say so within the checked sources. Never advance a daily cutoff just because someone read the summary.

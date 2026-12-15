---
name: setup-repo
description: Set up or tidy a repo's agent rules (AGENTS.md, CLAUDE.md, TASKS.md, DECISIONS.md) so /factory:feature works well in it. Inspects the repo, asks the user a few questions, writes the files, and opens one PR. Use when the user says "set up this repo", "add agent rules", or "/factory:setup-repo".
argument-hint: "[optional notes about the project]"
---

# Set up repo rules

You write the **project-specific** rules for this repo. The `/factory:feature` skill carries
the general rules (workflow, git, testing integrity, when to ask, how to talk to the user).
**Don't repeat any of that in the repo files.** Repo files hold only what's true of this project.

Run this once per existing repo. For a repo with no code yet, use `/factory:new-project`
(`/new-project` as a project file), which sets up the rules as part of the foundation.

**When `/factory:new-project` loads this skill**, use only the "Rule files" section below, with
its answers, on its foundation branch. Don't create a branch, commit, push, or open a PR from
this skill in that case; the foundation owns those.

**When run on its own**, it needs a GitHub remote and at least one commit on `main`; if either
is missing, stop and say so. Load the `factory:feature` skill (`feature` as a project file) and
follow its Rules, its "How to talk to the user", and its Phase 4 for publishing, CI, and merge.
Branch name: `agent-rules` (or `tidy-agent-rules`).

## Phase 1 — Inspect (no questions yet)

Read, don't change anything. Find out:

- **Stack and package managers:** languages, versions, lockfiles, and any dependency cooldown
  already set.
- **Components:** separate top-level parts (`api/`, `web/`, `app/`); each is a commit scope.
- **Check commands:** what must pass before pushing; prefer the exact commands CI runs.
- **Direct dependencies:** these become the starting approved list.
- **Existing rules:** `AGENTS.md`, `CLAUDE.md`, nested ones, `TASKS.md`, `DECISIONS.md`, any plan.
- **GitHub settings (read only):** merge settings (`gh api repos/{owner}/{repo}`) and `main`
  protection (`.../rulesets`). Never change them; report what's missing.
- **CI cost:** macOS jobs, or full CI reruns on push to `main`. Report them; don't change them.

## Phase 2 — Ask (one message)

Summarize what you found in a few lines, then ask using the question rules in
`factory:feature` ("How to talk to the user"), skipping anything the repo already answers:

1. **Approved packages:** "I'll pre-approve the current direct dependencies listed below. Any
   to leave off, or others to add?"
2. **Dependency cooldown:** if the package manager supports it and it isn't set, "Require
   package versions to be public for 7 days before use?" (Recommend yes.)
3. **Data and security rules:** what must never be logged, committed, or sent anywhere (real
   personal or financial data, tokens, credentials). Suggest rules based on what the project
   handles.
4. **Owner-only steps:** accounts, signing, secrets, cloud consoles, app store records, anything
   only the user can do.
5. **Not doing:** anything deliberately out of scope that an agent might be tempted to add
   (analytics, accounts, third-party services).
6. **Plan location:** if a plan lives in a separate repo, recommend moving it into this repo
   (`docs/PLAN.md`) so plan updates ride along in feature PRs. The user decides; if it stays
   separate, the rules point to it.
7. **AI attribution:** "Turn off Co-Authored-By trailers and session links in commits and PRs?"
   (Recommend yes.)
8. **Owner's familiarity:** "Which parts of this project do you know well, and which less (for
   example backend yes, iOS or front-end design no)?" Agents use this to explain unfamiliar
   terms and to back recommendations with evidence you can accept without judging the details.
9. **Standing rules:** anything every feature must follow that isn't covered above (for
   example, "never log request bodies", "examples stay domain-neutral", "the engine must stay
   UI-free").

Wait for answers. Anything they don't answer, leave out rather than guess.

## Phase 3 — Write and publish

Create the branch as `factory:feature` Phase 3 step 1 does (clean start, from `origin/main`),
write the files in "Rule files" below, and commit with `docs: add agent rules` (or
`docs: tidy agent rules`; `chore:` if you changed package-manager config). No review round is
needed for rule files. Then follow `factory:feature` Phase 4 to push, open the PR, wait for CI,
and merge. In the report, add:

```
Rules removed as covered by the plugin: <list, or "none">
Owner steps (GitHub settings I can't change): <e.g. squash-only merges, protect main>
CI cost notes: <e.g. "CI reruns on every push to main", or "none">
```

---

## Rule files

Write these (no branching, committing, or pushing here):

- **`AGENTS.md`** from the template below. Keep it under about 100 lines.
- **`CLAUDE.md`** containing only `@AGENTS.md`, so Claude Code and other agents read the same
  file. If a `CLAUDE.md` with real content exists, merge its content into `AGENTS.md` first.
- **Component `AGENTS.md` files** (such as `api/AGENTS.md`) only when a component has its own
  tools, commands, or coding standards. Each starts with "These rules add to the root
  `AGENTS.md`, which always applies."
- **`TASKS.md`** and **`DECISIONS.md`** if missing, using the headers below. Record the user's
  answers as the first decisions, unless `DECISIONS.md` already holds them.
- **`docs/features/.gitkeep`** so feature docs have a home.
- **`.claude/settings.json`** with attribution off, if the user said yes:
  ```json
  { "attribution": { "commit": "", "pr": "", "sessionUrl": false } }
  ```
  Merge into an existing file; don't drop other keys.
- **Dependency cooldown**, if the user said yes, set in config so it's enforced: uv
  `exclude-newer = "7 days"` under `[tool.uv]`; pnpm `minimumReleaseAge: 10080` in
  `pnpm-workspace.yaml`. Other package managers: only a setting their current docs confirm. None
  available (SwiftPM): say so and leave the rule out. Name the enforcing config in `AGENTS.md`.

**Existing rules:** preserve every project-specific rule the user already wrote, word for word
where possible. Remove only rules the plugin now covers (git workflow, commit style, generic
test-integrity rules, when to ask). List each removed rule in the PR so the user can veto it.
Never drop a rule because it seems unimportant.

## AGENTS.md template

```markdown
# <Project>: notes for coding agents

<One sentence: what this project is and who uses it.>

## Owner

- Familiar with: <areas>. Less familiar with: <areas>. In those, explain terms plainly and back
  each recommendation with what you found.

## Project rules

- <Standing rules every feature follows. Features add to this list when the user sets a new one.>

## Watch for

- <5–10 pitfalls specific to this project, one line each, drawn from its stack and what it
  does. Start from the matching files in factory:feature's `references/` folder, then make them
  concrete for this repo. Features add a line when they find a new one.>

## Before you write code

1. Read `README.md`, `TASKS.md`, and `DECISIONS.md`<, and `docs/PLAN.md` / the plan in REPO>.
2. <Anything else an agent must know first, such as "the engine must build on Linux".>

## Stack and commands

- <Language/runtime and version>, managed with <tool>. <Lockfile> is committed.
- Before you push, run: <exact commands, per component if needed>.
- Commit scopes: <api, web, infra, ...>.

## Dependencies

- Add only packages on the approved list. For anything else, ask first: what it does, why it's
  needed, and the alternative without it. When the user approves one, add it here in the same PR.
- <Cooldown rule and which config enforces it, if any.>

### Approved packages

- <Component>: <packages>
- <Component, dev only>: <packages>

## Code

- <Project-specific standards: typing strictness, error handling, money as Decimal, theme
  tokens, folder structure, generated files not to edit.>
- <Or: "Each component's AGENTS.md holds its standards: api/AGENTS.md, web/AGENTS.md.">

## Tests

- <Where tests go and how they're named.>
- <What tests must never touch: real data, real external services; use fakes or recordings.>

## Security and data

- <Never commit: secrets, .env files, real data exports.>
- <Never log: ...>

## Owner-only steps

- <Steps only the user can do. When a task reaches one, stop and say exactly which.>

## Not doing

- <Out-of-scope features an agent shouldn't add without asking.>
```

## TASKS.md header

```markdown
# Tasks

The live checklist. Each item names the files it lives in. No `TODO` in code without an entry
here.

## Now
- [ ] <first task>

## Later
```

## DECISIONS.md header

```markdown
# Decisions

Choices made while building <Project>, newest at the bottom. IDs are stable; code comments and
tests can refer to them. Each entry has the question, the options, the answer, and who decided
(user, or the agent's call for the user to review).

## D-001: <title>
**Question:** ...
**Options:** ...
**Answer (<date>, user):** ...
```

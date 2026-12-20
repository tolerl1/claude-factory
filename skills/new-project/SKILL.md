---
name: new-project
description: Start a brand-new project from an idea. Shapes the whole project with the user, writes docs/PLAN.md (goal, stack, architecture, ordered feature list) and the foundation for one approval, then builds the foundation (skeleton, tests, checks, cheap CI, agent rules) as the first PR. After that, /factory:feature builds the features one by one. Use when the user says "new project", "start a project", or "/factory:new-project".
argument-hint: "[what the project is]"
---

# New project

For a repo where nothing has been built yet. The user has created the GitHub repo with at least
one commit (usually a README). If the repo has no commits or no GitHub remote, stop and ask them
to create it; never commit to `main` yourself. If the repo already has real code, use
`/factory:feature` (and `/factory:setup-repo` for rules) instead.

You produce two things for one approval: **the plan** and **the foundation**, then build the
foundation. Every later feature goes through `/factory:feature` with its own approval.

Start by loading the `factory:feature` skill (`feature` as a project file). Its Rules, feature
doc template, Phases 3–4, and "How to talk to the user" apply here too.

## Phase 1: Shape the project

The user describes the idea. Before asking anything, think through what they're really after and
check anything time-sensitive (an outside API's current capabilities and access rules, platform
requirements, pricing) against current docs rather than memory.

Then send one message:

- **What I think you want:** 2–3 sentences, including who it's for and what "done" means.
- **Feasibility:** blockers stated plainly: an API that can't do it or needs approval, cost,
  accounts, platform limits. Include **environment** limits: for example, an iOS app needs a Mac
  with Xcode, which a cloud session doesn't have, so plan the work in phases (engine first on
  Linux, app later on a Mac).
- **Pushback, if earned:** a simpler, cheaper, or sturdier way to the same goal, or parts worth
  cutting from the first version. If their idea is right, say so.
- **Commonly expected, not planned:** things projects like this usually have that the idea
  doesn't mention, such as backups for stored data, export of the user's data, sign-in for
  anything reachable from the internet, or recovering from a failed sync. One line each: what it
  would add and roughly what it would cost. List only what a reasonable user could expect to be
  included or would be surprised to find missing; skip what the plan already covers or any build
  includes anyway, and the far-fetched. Usually 0–3, counting any that become questions; write
  "none" rather than pad. Never build one unasked: one the user picks becomes a feature in
  `docs/PLAN.md`, the rest go under its **Not doing**. If one would change the stack or
  architecture or is costly to add later, make it one of the questions and leave it out of this
  list. Show the list in the first message; in later rounds, only items still open.
- **Questions:** at most 8, only ones that change what you'd build. Cover, unless already clear: stack and versions; where it runs (local, a home server, a cloud,
  a phone); data it stores and how sensitive that is; outside services; packages to pre-approve
  beyond the stack's basics; a 7-day dependency cooldown (recommend yes where the package
  manager supports it); owner-only steps (accounts, keys, signing, consoles); what's deliberately
  out of scope (ask it with the list above, not as an extra question); turning off AI
  attribution in commits (recommend yes).

Repeat until nothing important is open; usually two rounds.

## Phase 2: Plan and foundation (one approval)

Draft both **in chat only**; write nothing to disk yet.

1. **`docs/PLAN.md`** from the template below. The feature list is the roadmap: each entry is
   one `/factory:feature` run, ordered so each builds on the last and every one ships something
   usable. Keep each feature to roughly one PR (under about 1,000 changed lines).
2. **The foundation feature** (`F0: Foundation`) as a feature doc. Its acceptance criteria:
   - The project builds, and one real test (not a placeholder `assert true`) passes.
   - A single check command runs everything that must pass before a push: tests, lint, format
     check, type check, build (`make check`, a package script, or a short `scripts/check.sh`).
   - CI runs that same command on pull requests only: no full rerun on push to `main`,
     `concurrency` with `cancel-in-progress`, path filters if there are several components, and
     no macOS runners unless unavoidable (they cost 10× minutes; prefer running Xcode tests
     locally). Pin third-party actions to commit SHAs and keep `permissions: read-all`.
   - Agent rules exist: `AGENTS.md`, `CLAUDE.md` (`@AGENTS.md`), `TASKS.md`, `DECISIONS.md`,
     `.claude/settings.json` (attribution off if the user agreed), and the dependency cooldown set
     in the package manager's config if agreed.
   - `README.md` says how to set up, run, and check the project.

Show the user the plan and the foundation doc together, readable in a few minutes, and ask for
"go". One "go" approves both.

## Phase 3: Build the foundation

1. Follow `factory:feature` Phases 3 and 4 for `F0: Foundation`, branch `foundation`. Its own
   CI must run and pass; "no CI configured" doesn't count.
2. In the first commit, add `docs/PLAN.md` and `docs/features/foundation.md`, and create
   `DECISIONS.md` with the user's Phase 1 answers (D-001 onward).
3. For the agent rules, load the `factory:setup-repo` skill (`setup-repo` as a project file)
   and follow only its "Rule files" section, using the Phase 1 answers. The foundation's one PR
   carries the files. Pre-approve only the packages the plan names and the foundation needs.
4. Add only what the foundation needs. No feature code, no example pages or sample endpoints
   beyond the one real test.

When the user says "merge", finish as `/factory:feature` does, then say in one line which feature
is next in the plan. Don't start it; they run `/factory:feature` when they're ready.

---

## PLAN.md template

```markdown
# <Project>

## Goal
<Who it's for, the problem it solves, and what version 1 must do. 3–5 sentences.>

## Constraints
- <Where it runs, budget, privacy and data rules, environment limits such as "no Mac yet".>

## Stack
- <Component>: <language/framework and version> — <one-line reason>

## Architecture
<5–10 lines: the components, how they talk to each other, where data lives.>

## Features
Built in order with `/factory:feature`. Each is one PR.

- [ ] F0: Foundation — skeleton, tests, checks, CI, agent rules
- [ ] F1: <name> — <what someone can do once it ships>
- [ ] F2: ...

## Not doing
- <Deliberately out of scope for version 1.>

## Owner-only steps
- <Accounts, keys, signing, consoles: what the user must do, and before which feature.>

## Open questions
- <Only while something is unresolved.>
```

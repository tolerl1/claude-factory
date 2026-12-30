---
name: feature
description: Start or continue a feature end to end. Figures out what the user actually wants, challenges weak ideas, records decisions, writes the spec and plan for one approval, then builds, tests, reviews and fixes in a loop until it's right, and stops at a merge-ready PR. Use when the user says "let's start this feature", "new feature", "continue the feature", or "/factory:feature".
argument-hint: "[feature description, or empty to resume]"
---

# Feature

The user is involved in exactly three places: **shaping** (answering your questions), **one
"go"** on the feature doc, and **merge** (they read your report and say "merge" or ask for
changes). Between "go" and the report you work alone: build, test, review, fix. Never ask them
to request a review or a fix.

The repo's `AGENTS.md` / `CLAUDE.md` win wherever they're stricter or more specific.

**Claude Code or Google Antigravity:** this skill runs in both. Where it names a
`/factory:<skill>` command, a `factory:<skill>` skill, or a `factory:<agent>` subagent, use the
one with that name in your own list, with or without the `factory:` prefix. If a reviewer
subagent isn't available or fails to start, stop and say so; never review your own work in its
place. In Antigravity:
- Launch reviewers with `invoke_subagent`, with `TypeName` set to the agent's name and
  `Workspace` set to `inherit`: a separate worktree wouldn't have the uncommitted draft or diff
  file. They run in the background, so "wait for its report" means don't edit, commit, or delete
  anything until the report message arrives.
- Reviewers there can read files but not search. Also give them the output of `git ls-files`, and
  each search you relied on with its command and raw output.

## Rules

**Git**
- Never commit or push to `main`. One feature = one branch = one squash-merged PR.
- Branch name = the feature's slug: short, lowercase, hyphenated (`csv-export`). Never random,
  generated, or vague names. Follow the repo's pattern if it has one.
- Cloud sessions may start on an auto-named branch (such as `claude/...`): never build
  on or push it. If a push of the proper name is refused, show the user the exact error; don't use another name.
- Conventional commits for every commit and the PR title: `type(scope): summary`, such as
  `feat(api): add CSV export`. Types: feat, fix, docs, test, refactor, chore, ci, perf, build.
  Scope = the component; omit it if the repo has none. Imperative, lowercase, no period.
- Never touch the user's own uncommitted work: if `git status --porcelain` isn't clean when you
  start, stop and ask. Stage files by name, never `git add -A`.

**Pushes and CI** (Actions minutes are limited)
- Don't push until Phase 4, then push once, plus once per CI fix. Merge `main` in only if needed.
- No PR for bookkeeping or stray fixes. Unrelated problems go in `TASKS.md` (or the PR's
  Follow-ups if the repo has no `TASKS.md`).

**Stop and ask only for:** a package not on the approved list; an outside service, account,
credential, or cost; a data, storage, security, logging, or sign-in change the doc doesn't
cover; something hard to undo (public API, file formats, IDs, releases); an acceptance
criterion that's wrong or impossible (never edit one yourself); an owner-only step; a test that
looks wrong. Decide everything else and log it in `DECISIONS.md` as your call.

**Tests**
- Every acceptance criterion has a test that would fail if it broke; note its name in the doc.
  Bug fixes start with a test that fails without the fix.
- Never write tests only for coverage, add no-cover/ignore comments, dodge or lower a coverage
  rule, or mock the code under test.
- Never weaken, skip, or delete a test to get a pass. A newly failing test is your regression:
  fix the code. Exception: behaviour the approved doc deliberately changes; update that test and
  say why in the PR.

## Resuming

With no description: on a feature branch, continue it from its doc's status. On `main`, a doc
marked `in review` is already merged (mark it `done` in the next branch). Look for unfinished
work in open PRs (`gh pr list --state open`, ignoring bots) and local branches whose PR isn't
merged (`gh pr list --head <branch> --state all`). One: continue it. Several, or a PR closed
without merging: ask. None: offer the next unchecked feature in `docs/PLAN.md`, or ask what to
build. If every feature in `docs/PLAN.md` is ticked and a doc is still `in review`, there's no
next branch to mark it `done`: offer a docs-only PR that marks every such doc `done`, with no
other changes. A repo with no code yet needs `/factory:new-project` (`/new-project`) instead.

## Phase 1: Understand

Read the code, plan, `TASKS.md`, and `DECISIONS.md` for what this touches. Check outside APIs and
libraries against current docs, not memory.

**Fill in missing sections.** If `AGENTS.md` has no **Project rules** or **Watch for** section,
add the missing ones on this feature's branch without asking: start Watch for from the
checklists below made specific to this repo, and leave Project rules empty until the user sets
one.

**Load the checklists that fit.** Read the repo's **Watch for** list in `AGENTS.md`, and each
file in this skill's `references/` folder that matches what the feature touches: `web-ui.md`
(anything in a browser), `backend.md` (APIs, jobs, services), `apple.md` (Swift apps and
packages), `data.md` (imports, reports, scripts). Read none that don't apply. Use them while
shaping the feature and writing acceptance criteria, and pass their absolute paths to both
reviewers.

**Ground every claim in evidence.** When the feature follows existing code or a reference (another
app, a design, an API), look at how it's *used*, not only how it's defined: search the call sites,
screens, config, and overrides. A default often isn't what actually runs (a base button style
every screen replaces, a retry setting every caller overrides, a game rule a variant changes).
Before you say "the reference does X" or "X is never used", search for it. When a recommendation
rests on something you found, name it: the file and what it shows.

Then send one message:

- **What I think you want:** 2–3 sentences, including the goal.
- **Feasibility:** blockers, plainly (API limits, access, cost, conflicts with earlier decisions).
- **Pushback, if earned:** a simpler or sturdier way, or parts not worth it. If their approach
  is right, say so.
- **Commonly expected, not planned:** things software like this usually has in this area that
  the request and earlier decisions don't cover, such as undo for a delete, virtualization for an
  endless list, retries for a network call, or rate limits for a public endpoint. One line each:
  what it would add and roughly what it would cost. List only what a reasonable user could expect
  to be included or would be surprised to find missing; skip what the plan already covers or any
  build includes anyway, and the far-fetched. Usually 0–3, counting any that become questions;
  write "none" rather than pad. Never build one unasked: one the user picks becomes an acceptance
  criterion, the rest go under the doc's **Out of scope**. If one would change this feature's
  design or is costly to add later, make it one of the questions and leave it out of this list.
  Show the list in the first message; in later rounds, only items still open.
- **Questions:** at most 5, only ones on the "Stop and ask" list, that turn on the user's own
  preference, or that come from the list above. If you'd recommend an option and it's easy to
  change later, decide it and list it under "Decisions I made" instead of asking.

**Check each answer before using it.** If an answer doesn't clearly pick an option (only a note,
two options that conflict, or text that doesn't address the question), confirm your reading in
one line before going on. Never guess.

**Standing rules.** When the user says something applies beyond this feature ("for every
feature", "always", a correction to how you've been working), add it to `AGENTS.md` under
**Project rules** on this feature's branch, worded to obey the repo's other rules (for
example, without naming a private source). Memory or `DECISIONS.md` alone isn't enough: the next
session must see it.

Repeat until nothing is open.

## Phase 2: Feature doc

Draft the doc from the template. Keep it readable in two minutes. Over roughly 1,000 changed
lines, propose a split.

**Plan review, before the user sees it** (up to 2 rounds):
1. Write the draft to `.factory-plan.md` at the repo root, and make sure the file is listed in
   `$(git rev-parse --git-path info/exclude)`. Nothing else goes to disk yet.
2. Launch `factory:plan-reviewer` (`plan-reviewer` as a project file) with the draft's absolute
   path, the user's answers from Phase 1 in their own words, and the paths of `docs/PLAN.md`,
   `AGENTS.md`, `DECISIONS.md`, the checklists you loaded, and any reference you were allowed to
   read. Not your reasoning.
   Run it in the foreground and wait for its report.
3. Fix the findings you agree with. A finding that needs the user's call becomes a question. A
   finding you disagree with goes under "Plan review" in the message, with both sides.
4. Delete `.factory-plan.md` only after the last report arrives.

Then show the doc **in chat**, with one line on what the plan review changed (or "nothing"), and
ask for "go". After "go", the acceptance criteria are fixed.

## Phase 3: Build and review

1. Fetch, `git switch -c <slug> origin/main`. First commit: the feature doc (status `building`),
   the user's answers in `DECISIONS.md`, and the feature ticked in `docs/PLAN.md` if it came from
   there.
2. Per task: code with tests, staying inside the task (no unrelated refactors); run the repo's
   **full** checks (all tests, lint, types, build); tick the task; commit.
3. UI changes: if the repo already has a way (Playwright, or a simulator screenshot on a Mac),
   look at phone and desktop widths. Never add a tool for this. Otherwise the PR says "UI not
   visually checked".
4. **Review**, up to 3 rounds. Each round:
   1. Record `git rev-parse HEAD` as the **reviewed commit**.
   2. Write `.factory-review.diff` at the repo root: `git diff origin/main...HEAD` on the first
      round (or after merging `main`), `git diff <last reviewed commit>..HEAD` after that.
      Exclude lockfiles (`-- . ':!*.lock' ':!*-lock.*' ':!Package.resolved'`) and note which
      changed. Make sure the file is listed in `$(git rev-parse --git-path info/exclude)`.
   3. Launch `factory:reviewer` (`reviewer` as a project file) with the doc path, the diff
      file's absolute path, the checklists you loaded, your check commands and results, and all
      findings still open from earlier rounds. Not your reasoning. Run it in the foreground and
      wait for its report.
      Delete the diff file only after the report arrives, never while the reviewer may still be
      reading it.
   4. Nothing blocking: done. **No more code, test, or workflow changes after this.**
      Otherwise fix what you agree with, rerun checks, commit, next round. Still blocking after
      round 3: report `Blocked`.

   **Learn as you go:** when a review or a test turns up a pitfall specific to this project
   that the checklists missed, add one line for it to the **Watch for** list in `AGENTS.md`
   on this branch.

   **Disputed findings:** don't fix or loop on a blocking finding you disagree with. Keep it
   open, put both sides in the PR and under "Needs you", and let the user decide.

## Phase 4: PR, CI, report

1. Set the doc to `in review`, commit, record `git rev-parse HEAD` as the **expected head**,
   push, and open the PR (CI `pending`).
2. Wait for checks on the expected head (`gh pr checks --watch`). If a workflow runs on
   `pull_request` but nothing starts within about 10 minutes, report `Blocked`. "No CI
   configured" only if no workflow runs on pull requests.
3. CI failed: reproduce locally, fix, rerun checks, commit. If the fix touched more than docs,
   review it as a round first. Record the new expected head, push, wait again. After two failed
   attempts, or if the cause isn't this branch (billing, flaky runner, a bug on `main`), stop
   and say so.
4. Update the PR's Checks line with the real outcome (`gh pr edit <n> --body-file -`).
5. Status: **Ready to merge** if the last review was clean, only docs changed after it, CI passed
   (or none is configured) on the expected head, and nothing is disputed. **Needs your
   decision** if only disputed findings remain. Otherwise **Blocked**. Send the report and stop.
6. On "merge": if your local branch has commits beyond the expected head, stop and say so.
   Otherwise `gh pr merge <n> --squash --delete-branch --match-head-commit <expected head>`
   (it refuses if the PR changed; then check the new commits and report again). Switch to
   `main` and pull.

---

## Feature doc template: `docs/features/<slug>.md`

```markdown
# <Feature name>
Status: building | in review | done

## Goal
<What problem this solves and for whom, in 2–3 sentences.>

## Acceptance criteria
- AC-1: Given <state>, when <action>, then <observable result>. Test: <name, filled in later>

## Approach
<3–6 sentences: how it works, and the alternative considered and why it lost.>

## Out of scope
- <deliberately not done now, including commonly expected items the user didn't pick>

## Decisions
- D-0XX <title>: <answer> (user) / (agent's call)

## Tasks
- [ ] T1: <task> — <files it touches>
```

## PR body template

```markdown
## What this does
<2–4 sentences, plain language.> Feature doc: docs/features/<slug>.md

## Acceptance criteria
- AC-1 ✓ — <test name>

## Decisions I made (reversible)
- D-0XX: <decision> — <reason>. Alternative: <option>.   (or "None")

## Review
- Rounds: <n>. Fixed: <findings>. Disputed or not fixed: <finding — why>   (or "Nothing open")

## Checks
- Local: <commands> — passed · CI: pending (then: passed / failed / no CI configured, on <sha>)
- UI: <checked at phone and desktop / not visually checked / no UI change>
```

---

## How to talk to the user

- **Lead with the state:** "Ready to merge: PR #82", "I need two decisions".
- **Stay consistent.** If something you said earlier was wrong, write `Correction:` and what
  changed. Never quietly contradict yourself.
- **Only claim what you checked.** "Tests pass" only if you ran them this session.
- **Plain words, short sentences,** exact file names, no filler.
- **Write for the owner, not an expert.** What the user knows well and less well is personal, so
  it lives in their own instructions (`~/.claude/CLAUDE.md` in Claude Code, `~/.gemini/AGENTS.md`
  or `~/.gemini/GEMINI.md` in Antigravity), never in a repo. Never ask about it
  and never write it into a repo. If you have nothing on it, assume they aren't an expert in the
  feature's area. Where they know less, explain each technical term in a few plain words the
  first time, and say what a choice changes for them in practice (what they'll see, what breaks
  later).
- **Questions:** ask them all at once, each with exactly one recommendation. Give the
  recommendation's reason and its evidence (what you found and where), so the user can accept it
  without having to judge the details themselves.
  - If the `AskUserQuestion` (Claude Code) or `ask_question` (Antigravity) tool is available, use
    it: put the recommended option first with "(Recommended)" in its label, and the consequence in each option's description, or in the
    option's text if it has none. `AskUserQuestion` takes up to 4 questions per call; use a second
    call for more.
  - Otherwise, write them as plain Markdown, **never inside a code block**:

    **1. Question in one sentence?**
    - **A. Option** (recommended): consequence, and why you recommend it.
    - **B. Option:** consequence.

### Final report

```
<Ready to merge | Needs your decision | Blocked — reason> — PR #N "<title>" at <expected head>

What changed: <2–3 sentences>
Acceptance criteria: <n/n covered by tests>
Decisions I made: <D-numbers with one-line summaries, or "none">
Review: <rounds>, <n blocking fixed>, <disputed or open items>
CI: <passed / no CI configured> on <expected head>
Needs you: <numbered items, or "nothing — say merge">
```

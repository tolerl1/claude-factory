# factory

A small Claude Code plugin for personal projects.

- `/factory:new-project`: for a repo with nothing built yet (create it on GitHub with a README
  first). Shapes the project with you, drafts `docs/PLAN.md` and the foundation for one "go",
  then builds the foundation as the first PR: skeleton, tests, one check command, cheap CI, and
  agent rules.
- `/factory:feature`: describe a feature, or run it with no description to resume or take the
  next feature from `docs/PLAN.md`. Shapes it with you, drafts a feature doc for one "go", then
  builds, tests, reviews and fixes on its own and stops at a CI-green PR. Reply `merge`.
- `/factory:setup-repo`: once per existing repo. Inspects it, asks a few questions, and opens one
  PR with `AGENTS.md`, `CLAUDE.md`, `TASKS.md` and `DECISIONS.md`.
- `factory:reviewer`: the subagent `/factory:feature` uses. Sonnet, truly read-only (no Bash or edit
  tools); reviews a diff file the builder hands it, cold, for up to 3 rounds.

## Install

**Everywhere at once (recommended):** add the plugin to your claude.ai account at
[claude.ai/customize/plugins](https://claude.ai/customize/plugins) by adding the marketplace
`tolerl1/claude-factory`. Cloud sessions load it at the start of each new session, and terminal
sessions signed in to the same account sync it too.

**Terminal only:**

```
/plugin install factory --marketplace tolerl1/claude-factory
```

**Fallback for cloud sessions:** commit the files into a project's `.claude/` folder
(`skills/feature/`, `skills/new-project/`, `skills/setup-repo/`, `agents/reviewer.md`). As
project files, the commands drop the `factory:` prefix (`/feature`) and the agent is `reviewer`.

## Updating

Third-party marketplaces don't auto-update by default. After pushing changes, run
`claude plugin update factory@claude-factory`, or turn on auto-update for the marketplace in
`/plugin` → Marketplaces.

## License

MIT. See `LICENSE`.

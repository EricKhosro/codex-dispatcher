# Phase 0: building the project map

Read this when the project does not document its own map (a documented map wins over anything inferred here).

Before Phase 1, build a short map of the project and write it into the state file under `## Project map`. Read the project's instruction file (`AGENTS.md`, or `CLAUDE.md` if that is what it has), the workspace config (`package.json`, `pnpm-workspace.yaml` or the equivalent) and the folder layout, then record, one line each:

- the front-end apps, the backend app, and any desktop or mobile shell
- the UI package or installed component library, the shared primitives (`Button`, fields, cards, modals), where the design tokens live (Tailwind preset, CSS variables file or theme file), and any design or UI docs
- the shared form, API client, contracts, metadata / options and i18n packages
- the typecheck, lint and test commands, exactly as the `package.json` scripts name them (never invent one; if a layer has none, write `none`)
- test isolation: how to give one test run its own database or other shared state (the variable or script, and the naming), or `none`
- live checks: the skill or command that verifies a screen in the running app, or `none`
- which project skills in `.agents/skills` check or enforce a layer (forms, translations, layout); the planner names the relevant one in a package's brief

A role that does not exist in the project is written as `none`; packages and checks for that role are then simply not planned. Hand the map to the planner and to every agent you spawn, so none of them rediscovers it.

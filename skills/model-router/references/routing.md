# Routing rubric

Model names, prices and defaults checked on 2026-12-28. This file is identical in `model-router` and `dispatch`: change both together, along with the package routes in dispatch's `references/team-run.md`.

## Models

| Tier | Model | Relative token price | Use |
| --- | --- | --- | --- |
| small | `gpt-6-luna` | 1x | clear, repeatable, narrowly scoped work |
| visual | `gpt-6.1-terra` | 10x | reading screenshots, operating an app; needs Codex CLI 0.159.0 or later |
| main | `gpt-6.2-sol` | 20x | everyday coding, planning and tool use |
| top | `gpt-6.3-astra` | 80x | investigations across services, open design problems |

If a spawn rejects a model, choose from the models that the error or `list_agent_models` lists, and name the substitution in the route line:

1. the same tier in another generation (another Luna, Terra, Sol or Astra);
2. otherwise the next tier up;
3. if there is no top tier, the main tier one effort step higher.

If two or more tiers are missing, tell the user that their Codex or model list is out of date.

## Classes

Judge the reasoning the work needs: depth, novelty, uncertainty, constraints that interact, and how hard the result is to verify. Topic words (auth, token, security), prompt length, urgency and file count do not show difficulty.

| Class | Signals | Model | Effort |
| --- | --- | --- | --- |
| conversation | answerable from context, confirmation, small follow-up | inline | n/a |
| mechanical | no judgement: bulk renames, formatting, version bumps, wide lookups, boilerplate from a clear pattern | `gpt-6-luna` | `high` |
| visual | the work is mainly looking at screens or operating an app | `gpt-6.1-terra` | `medium` |
| build | specified code, tests or docs; a fix whose cause is known; scoped research | `gpt-6.2-sol` | `medium` |
| debug | cause unknown: failing test, stack trace, regression, race; review of a risky diff | `gpt-6.2-sol` | `high` |
| design | architecture, tradeoffs, ambiguous requirements, migration plan | `gpt-6.3-astra` | `medium` |

## Adjust, one step at most

Name the reason in the route line.

- **build down** to `gpt-6-luna`, `high`: the user spelled out the exact change.
- **build up** to `gpt-6.2-sol`, `high`: constraints interact, or the change must hold together across modules.
- **debug up** to `gpt-6.3-astra`, `medium`: the bug crosses systems.
- **design up** to `gpt-6.3-astra`, `high`: the approach itself is open and must stay correct across systems that can disagree (offline sync, concurrent writers, moving live data). Naming several parts, or a feature the project does not have yet, is not enough.
- **mechanical down** to inline: one or two tool calls.
- Torn between two options: take the lower one.
- Risk does not change the route. For auth, permissions, payments, secrets, or deleting or migrating data, name the risk in the brief, require the check that proves the change safe, and read the diff before relaying. Inline, name the risk in the route line.
- Being asked to write a command is not permission to run it. Before anything that deletes or overwrites data, or cannot be undone, is run, inline or by an agent, show the user the exact command and what it would affect (a count, when a read-only query can give it) and wait for a yes. Put this in the brief too.
- A follow-up keeps the route of the work it continues. A correction never goes below the work it challenges.
- A model or effort the user names wins over everything here, including the inline rules; take the missing half from the class. `gpt-6-luna` named alone runs at `high`.
- `xhigh` is for escalation. `max` and `ultra` are used only when the user names them; `ultra` also delegates on its own, which bypasses this routing.

## Escalate

This section alone decides the route after a failed attempt, including when the user says a fix did not work; the adjustments above do not apply. Count from the model and effort that actually ran.

When a result is blocked, wrong or fails its check, first ask why:

- **The brief was missing something**: fix the brief and retry on the same route, once.
- **The work needed more reasoning**: from `gpt-6-luna` or `gpt-6.1-terra` go to `gpt-6.2-sol`, `high`. From `gpt-6.2-sol` or `gpt-6.3-astra` raise effort one step (`medium`, `high`, `xhigh`). From `gpt-6.2-sol`, `xhigh` go to `gpt-6.3-astra`, `high`.

Pass on what failed and print a new route line each time. After three retries in total, stop and report to the user.

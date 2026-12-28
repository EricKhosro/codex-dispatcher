# Codex dispatcher

Two Codex skills, `model-router` and `dispatch`, that send each prompt to the GPT model and reasoning effort it needs. They are rewritten from Claude Code skills; the projects the method draws on are credited in each skill's `NOTICE.md`.

- `$model-router`: answers inline or hands each prompt to one subagent on a chosen model and effort.
- `$dispatch`: does the same, and can also run a planner, implementers and reviewers for larger jobs. Use one or the other in a session.

**Status:** experimental. File formats and the snapshot script are tested, and the routing rules were checked in dry runs with Claude agents playing the Codex session. The skills have not been run in Codex yet.

## Before installing

1. Update Codex. GPT-6.1 Terra needs 0.159.0 or later.
2. Open `/model` and check that `gpt-6.2-sol`, `gpt-6.3-astra`, `gpt-6.1-terra` and `gpt-6-luna` are listed. Codex refuses to spawn a model that is not in its list. If you connect through a proxy, it must offer them too.
3. Run the session on GPT-6.2 Sol at medium effort. GPT-5.6 Sol and Terra are being retired from Codex.
4. Do not run the session on Ultra. It delegates on its own and bypasses the routing.

## Install for every project

```bash
git clone https://github.com/EricKhosro/codex-dispatcher.git
SRC="$PWD/codex-dispatcher"
mkdir -p ~/.agents/skills ~/.codex/agents
cp -R "$SRC/skills/model-router" "$SRC/skills/dispatch" ~/.agents/skills/
cp "$SRC"/agents/*.toml ~/.codex/agents/
```

For one project, use `.agents/skills` and `.codex/agents` in its root. Restart Codex if the skills do not appear.

## Use

```text
$dispatch
$dispatch fix the failing checkout test
$dispatch off
```

A team run keeps its notes in `.dispatch/state.md` and adds one line per package to `.dispatch/results.md`. After several runs, use the results to correct the routing table.

After a long session is compacted, type `$dispatch` again if route lines stop appearing.

## First test

Start `$model-router`, ask for a small, exactly specified edit, and check with `/subagents` that the child runs on `gpt-6-luna`. If it shows the session's model, the route was not applied.

## What changed from the Claude versions

| Claude version | Here | Reason |
| --- | --- | --- |
| Haiku, Sonnet, Opus, Fable | Luna, Terra, Sol, Astra, mapped by kind of work | OpenAI publishes its own task guidance |
| hook in the skill repeats the rules on every prompt | none; invoke again after compaction | Codex hooks are global and need separate approval |
| agent files name a model | they name none | a model in the file overrides the one chosen per package |
| subagents start empty | every spawn asks for no history | newer Codex tools copy the whole conversation by default |
| reviewer has no edit tools | told not to edit; the tree is compared before and after | Codex agent files cannot restrict the sandbox |
| baseline stored as a git branch | `scripts/snapshot.sh`, stored in `.dispatch/` | the Codex sandbox keeps `.git` read-only |
| about eight agents at once | three working at once | matches the newer tools' default limit |
| long agent prompts and team rules | rewritten at roughly half the length | OpenAI advises trimming broad instructions; not yet compared on real tasks |
| table of enforcer skills, offer of a QA pass | removed | those skills are not installed for Codex |

## Updating models

Edit `skills/model-router/references/routing.md` and copy it over the one in `skills/dispatch/references/`. Then check the routes in `skills/dispatch/references/team-run.md`, the examples in both `SKILL.md` files, and this README.

## Sources

- [Models in Codex](https://learn.chatgpt.com/docs/models)
- [Model selection](https://developers.openai.com/api/docs/guides/model-selection)
- [Subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents)
- [Skills](https://learn.chatgpt.com/docs/build-skills)
- [Hooks](https://learn.chatgpt.com/docs/hooks)
- [Sandbox and protected paths](https://learn.chatgpt.com/docs/agent-approvals-security)
- [API prices](https://developers.openai.com/api/docs/pricing)
- [Codex source](https://github.com/openai/codex), read at tag `rust-v0.154.0` and at `main` on 2026-12-28

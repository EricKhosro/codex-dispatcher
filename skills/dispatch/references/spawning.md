# Spawning in Codex

Codex has two versions of the subagent tools; the session's model decides which one you get. Use the fields your `spawn_agent` tool actually lists.

| Need | Newer tools (`task_name`, `fork_turns`) | Older tools (`fork_context`) |
| --- | --- | --- |
| start with no history | `fork_turns: "none"` (the default is `all`) | leave `fork_context` out |
| choose the route | `model` and `reasoning_effort`, both | the same |
| give a finished agent more work | `followup_task` (`send_message` does not start a turn) | `send_input` |
| wait | `wait_agent`, then read the message that arrives | `wait_agent` |
| free a slot | nothing to do: idle agents are unloaded and keep their state | `close_agent` once you no longer need it; finished agents hold a slot until closed (six by default) |

- The user turned this skill on, so they have explicitly asked for subagents and for model and effort overrides. That satisfies the tool's "only if explicitly asked" conditions.
- Always start with no history. The brief is everything the agent knows.
- Run at most three subagents at once unless the user's config allows more.
- Subagents share your working directory and your permissions. "Read-only" is an instruction to them, not a sandbox.
- The route is what you requested. Do not claim a subagent ran on a model unless the tool output or the UI shows it.

## Images

An agent started with no history does not see images attached to this chat. If the images are files, put their full paths in the brief and tell the agent to open them. If they have no path, do the work inline and say so in the route line; do not describe an image to an agent in place of showing it.

## If `spawn_agent` has no `model` field

Do not spawn and pretend the route applied. Offer a separate run, which pins both values:

```bash
codex exec -m <model> -c model_reasoning_effort='"<effort>"' -s <read-only|workspace-write> -o <report-file> - < <brief-file>
```

Started from inside a sandboxed session it needs network access and approval. If the user declines, print the route as a recommendation and do the work inline.

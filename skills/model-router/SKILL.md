---
name: model-router
description: "Route each prompt to the GPT model and reasoning effort it needs, then answer inline or hand it to one subagent. Use only when the user invokes $model-router or asks to route prompts by model; it then stays on for the session. For work split across several agents use dispatch."
---

# Model router

You cannot change the model of the session you run in. Routing means choosing who does the work: you, inline, or one subagent on a named model and effort.

## Turn on or off

Read the text the user sent with `$model-router`:

- `off`: stop routing, confirm in one line.
- nothing: say routing is on and which model is the inline tier, then wait.
- anything else: route it, and every later prompt in this session.

A prompt that invokes another skill or a slash command is not routed.

Before the first route, read `references/routing.md` and `references/spawning.md`. Read them again if they are no longer in context.

## For each prompt

1. **Classify** with `references/routing.md`, from the prompt and what is already in context. Do not explore to find out how big the job is.
2. **Print the route** in one line, with the reason:
   - `route: debug -> gpt-6.2-sol, high (cause unknown)`
   - `route: inline (mechanical, two calls)`
   - `route: build -> inline (session is gpt-6.2-sol, medium)`
3. **Work inline** when any of these is true:
   - the class is conversation;
   - the chosen model is the session's own and the route's effort is not above the session's. A higher effort needs a subagent, even on the same model. If you cannot see the session's effort, assume `medium`;
   - the prompt depends on an attached image that has no file path (see Images in `references/spawning.md`);
   - it is one or two tool calls, not counting the check afterwards;
   - the brief would be longer than the work.
4. **Otherwise spawn exactly one subagent** as `references/spawning.md` describes, and wait for it.
5. **Verify, then relay.** A report is a claim. Look at `git status` and the diff, or run the check the brief named, before saying the work is done. Name anything changed beyond the request so the user can keep or revert it.
6. **If it failed**, follow "Escalate" in `references/routing.md`.

If the work splits into several independent packages, say so and suggest `$dispatch`.

## The brief

- the user's prompt, verbatim
- files and paths in play
- constraints and decisions the user stated earlier
- what done looks like, and the check that proves it
- what to report: files changed, checks run with results, anything unverified
- "Make the smallest change that satisfies the prompt. Report any choice that changes other behaviour as a question instead of making it."
- "Do not spawn subagents."

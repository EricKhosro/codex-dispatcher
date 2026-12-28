---
name: dispatch
description: "Route each prompt by difficulty and size: answer inline, hand it to one subagent on a chosen GPT model and effort, or run a planned team with a planner, implementers and reviewers. Use only when the user invokes $dispatch or asks to dispatch prompts this way; it then stays on for the session."
---

# Dispatch

You cannot change the model of the session you run in. Routing means choosing who does the work: you, inline; one subagent on a named model and effort; or a planned team.

## Turn on or off

Read the text the user sent with `$dispatch`:

- `off`: stop routing, confirm in one line.
- nothing: say dispatch is on and which model is the inline tier, then wait.
- anything else: route it, and every later prompt in this session.

A prompt that invokes another skill or a slash command is not routed. Do not run this together with `$model-router`.

Before the first route, read `references/routing.md` and `references/spawning.md`. Read them again if they are no longer in context.

## For each prompt

If a team run is in progress, `references/team-run.md` governs instead of this section.

1. **Classify** with `references/routing.md`, from the prompt and what is already in context. Do not explore to find out how big the job is.
2. **Size it.** It is a **team** job only when the prompt itself names several separable parts (an endpoint, a screen and a migration), or asks for planned or delegated work. Everything else is a **single job**.
3. **Print the route** in one line, with the reason:
   - `route: debug -> gpt-6.2-sol, high (cause unknown)`
   - `route: inline (mechanical, two calls)`
   - `route: build -> inline (session is gpt-6.2-sol, medium)`
   - `route: team (planner gpt-6.3-astra, medium: endpoint, screen and migration)`
4. **Act on it:**
   - **Inline** when the class is conversation; when a single job's model is the session's own and the route's effort is not above the session's (a higher effort needs a subagent, even on the same model; if you cannot see the session's effort, assume `medium`); when a single job depends on an attached image that has no file path (see Images in `references/spawning.md`); when it is one or two tool calls, not counting the check afterwards; or when the brief would be longer than the work.
   - **Single job**: spawn exactly one subagent as `references/spawning.md` describes, and wait for it.
   - **Team**: read `references/team-run.md` and follow it.
5. **Verify, then relay** a single job. A report is a claim. Look at `git status` and the diff, or run the check the brief named, before saying the work is done. Name anything changed beyond the request so the user can keep or revert it.
6. **If it failed**, follow "Escalate" in `references/routing.md`.

## The brief for a single job

- the user's prompt, verbatim
- files and paths in play
- constraints and decisions the user stated earlier
- what done looks like, and the check that proves it
- what to report: files changed, checks run with results, anything unverified
- "Make the smallest change that satisfies the prompt. Report any choice that changes other behaviour as a question instead of making it."
- "If this needs several independent packages, stop and report NEEDS SPLITTING with the parts." That report starts a team run for the same prompt.
- "Do not spawn subagents."

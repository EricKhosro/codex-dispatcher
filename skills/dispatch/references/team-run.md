# Team run

Read this when a prompt routes to **team**, and again after any compaction during a run. One run at a time. A prompt that continues the run (an answer, a correction) gets no route line. An unrelated prompt is answered only if it needs no edits; otherwise say in one line that it waits for the run to stop.

## Your role

You route, brief, spawn, rule and stop. You do not edit code, not even one line, and you do not diagnose or design: that is the planner's work. You may read the plan and reports, diff stats, `git status` and the diffs these rules tell you to show the user, run the checks, ask the user, and give every verdict.

| Role | Agent (`agent_type`) | Route |
| --- | --- | --- |
| plan | `dispatch-planner` | `design` in `routing.md`; its up-step when that rule applies or the user asks |
| build | `dispatch-implementer` | the package's class, below |
| verify | `dispatch-reviewer` | the builder's route and the package's risk, below |

| Package class | Builder | Reviewer | Reviewer when risk is `yes` |
| --- | --- | --- | --- |
| mechanical | `gpt-6-luna`, `high` | `gpt-6.2-sol`, `medium` | `gpt-6.3-astra`, `high` |
| build | `gpt-6.2-sol`, `medium` | `gpt-6.2-sol`, `high` | `gpt-6.3-astra`, `high` |
| complex | `gpt-6.2-sol`, `high` | `gpt-6.2-sol`, `high` | `gpt-6.3-astra`, `high` |
| hard | `gpt-6.3-astra`, `medium` | `gpt-6.3-astra`, `high` | `gpt-6.3-astra`, `high` |

Set `model` and `reasoning_effort` on every spawn, and start every agent with no history (`references/spawning.md`). The agent files set no model on purpose: a model in the file would override yours.

If a role is not offered as an `agent_type`, find its file in `.codex/agents/` or `~/.codex/agents/`, and put its `developer_instructions` at the top of the message to a default agent. If the file is missing too, tell the user to install it and stop.

## Phase 0: prepare

1. Create `.dispatch/state.md` in the repo root from the template below. Do not use `.codex/` or `.git/`: the sandbox keeps them read-only. If git does not ignore `.dispatch/`, tell the user once; do not edit `.gitignore` yourself.
2. Use the project's own documented map if it has one. Otherwise build one with `references/project-map.md`. Put it in the state file and give it to every agent.

## Phase 1: plan

1. Spawn one planner. Give it the task verbatim, the branch, the project map and every constraint the user stated. Leave out your own reading of the problem.
2. Copy its report into the state file, section for section.
3. Put its questions to the user in one message. Hold only the packages that depend on an open question and go on with the rest; stop and wait only when nothing else can proceed. Send the answers to the same planner. Never answer one yourself.
4. Check the packages without re-planning. Send a defect back to the planner if:
   - two packages own the same file;
   - a package has no class or risk flag;
   - an acceptance criterion cannot be shown by a diff or a command and is not marked `live`;
   - a brief has no version or no edge cases section;
   - a dependency does not produce what its dependent needs.
5. Run `scripts/snapshot.sh take` from this skill's folder, with the repo as working directory. Record the printed id as the **baseline**.

## Phase 2: build

Spawn every package whose dependencies are accepted, with at most three agents working at once, reviewers included. Queue the rest and fill each slot as it frees. With the older tools, keep at most two packages between spawn and ACCEPT, because the planner and every finished builder and reviewer still hold a slot. Send each brief from the plan verbatim and record it in the state file with its route. A wrong brief or class goes back to the planner.

**One current brief.** Briefs start at `v1`. Any later change is a whole new brief from the planner with the next version, never a list of amendments. Replace it in the state file and send it to the builder. If a report names an older version, return the package to the builder before review.

**Tests in parallel.** Two test runs on one database break each other. Each agent runs only the tests its brief names, on its own package's isolated database, as the project map describes. If the map says `none`, agents skip tests that use shared state, and you run those yourself, one package at a time, before the verdict. Nobody runs a full suite while agents are working.

## Phase 3: review

Every package gets a reviewer. A builder's report is a claim, not evidence.

1. Take a new snapshot and record it as the package's **review id**. List what changed: `snapshot.sh diff <baseline> <review id> --stat`. New files are included. A changed file that no package owns is a finding.
2. Spawn the reviewer with the current brief and its version verbatim, the owned paths, the check commands, the full path of `snapshot.sh` and both ids. Do not give it the builder's report.
3. When it returns, take another snapshot and check who changed what since:
   - files of a package whose builder is working, or has reported and is not under review yet: expected. That package's own review will cover them;
   - files of any other package: compare them with that package's own latest review id. They must be identical, also when it is already accepted;
   - files no package owns: compare them with this review id. They must be identical.

   A difference where there should be none means a reviewer, or the user, edited something:
   - discard the review; if several reviewers were working and you cannot tell which one did it, discard all of theirs;
   - show the user that diff and ask whether it was theirs, and whether to keep or undo it. Do not revert it yourself;
   - once that is settled, take a new snapshot and spawn a new reviewer on the same route for each discarded review, and for the package whose files changed, even if it was accepted. This is not a revise round;
   - if the user says the edit was theirs, the reviews stand. Only the package whose files changed gets a new reviewer, who is told which lines are the user's and intended.
4. Rule on it:
   - **Cause or symptom**: do the quoted lines fix the root cause the planner named? If they are somewhere else, ask the planner.
   - **Fit between packages**: does what one package produces match what another consumes, field by field? A mismatch goes to the planner.
   - **Disagreement**: when the builder says done and the reviewer says NOT MET or UNVERIFIABLE, ask the reviewer to look again at that one criterion.
5. Record one verdict:
   - **ACCEPT**: every criterion verified at a cited line, against the current brief. `live` criteria wait for the live check. With the older tools, close its builder and reviewer now.
   - **REVISE**: send the builder numbered findings (file, line, what is wrong, what you want), then have the same reviewer check the change against a new snapshot. After two rounds, get a fresh brief from the planner and spawn a new builder one escalation step up. If that also fails, mark the package open and take it to the user.
   - **EXTEND**: the plan missed work. The planner writes a new package.
6. When all packages with no open dependency are accepted and no agent is working, run the planner's wave checks yourself, once, over the whole tree. Send a failure to the reviewer of the package it names, or to the planner if it names none.
7. After the last wave check passes, verify every `live` criterion in one pass over the running app, with the skill or command in the project map. A failure is a REVISE for the package that owns the screen; then check only the failed items again. Two passes at most. If you cannot run or sign in to the app, ask the user. Report a `live` criterion nobody looked at as not verified.

Every NEEDS-ORCHESTRATOR item gets a written ruling: to the owning package, to a new package through the planner, or to the user. Record dismissed items with the reason.

## Phase 4: stop

Stop when every criterion is verified and ruled on, the wave checks pass, the live check has passed or the user has settled its gaps, and nothing is open. Do not add polish nobody asked for.

Tell the user: the problem and root cause in two sentences; what was built, per package, with files; the checks you ran and their results; what the live check looked at; what is open and why. Do not commit. Set `Status: stopped`, close any agent still open, run `snapshot.sh clean`, and route the next prompt normally.

## Results log

Before the final message, append one row per package to `.dispatch/results.md`. It outlives the run and is never overwritten: it shows whether a route was too cheap or too expensive. Create it with this header if it is missing:

```
| date | task | pkg | class | risk | builder route | reviewer route | rounds | causes | escalated | live |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
```

`causes` holds one word per revise round: `brief` (missing or wrong brief), `builder` (right brief, wrong work), `decision` (changed later), `environment` (test database, tooling). Only `builder` counts against the builder's model. `live` is `pass`, `fail`, `not run` or `n/a`.

## State file

Update it after every spawn, verdict and new package. Write `none` instead of leaving a section empty. After compaction, rebuild your picture from this file, not from the summary.

```
# Dispatch team run: <task>
Rules: the dispatch skill, references/team-run.md (read again after compaction)
Status: running | stopped
Started: <date>   Session model: <model>   Baseline: <id>
Planner: <agent>, <route>
## Project map
## Problem
## Root cause
## Decision (and why)
## Questions (and answers)
## Packages
| # | goal | owned files | depends on | class | risk | brief | builder route | reviewer route | builder | reviewer | review id | status | rounds and causes |
## Briefs
## Wave checks
## Live checks
| pkg | criterion | screen and state | result |
## Open items
## Rulings
## Verdict log
```

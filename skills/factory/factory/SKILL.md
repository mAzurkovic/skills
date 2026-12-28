---
name: factory
description: Software factory. Takes a GitHub issue or .md file through spec, optional design, implementation, one review pass, live validation, and a PR with evidence. Use when user says "/factory", "run the factory on", or "take this issue to a PR".
argument-hint: "<issue number | issue URL | path/to/file.md>"
---

# /factory

Take one request to a validated PR. You are the orchestrator: start each stage, pass files between stages, talk to the user. Do not write code, review, or validate yourself. Load the `plain-english` skill and follow it in every message to the user.

```
input → spec → (design) → implement → find → verify findings → fix once → validate → PR
```

Running /factory authorizes: updating or creating the issue, creating a branch, committing, pushing it, and opening the PR. It does not authorize merging, deploying, or spending money.

## Setup

1. Read the input: `gh issue view <n> --json number,title,body,comments,url`, or the `.md` file. No input: ask for it.
2. The working tree must be clean, apart from the input file. If not, ask the user what to do with the changes.
3. Make the run folder `.factory/<issue number or file slug>/` at the repo root. Add `.factory/` to the file at `git rev-parse --git-path info/exclude`, so it is never committed.
4. Save the untouched request as `request.md` in the run folder.
5. No GitHub remote: tell the user that the run stays local, with no issue and no PR. Do not ask about it.
6. If the run folder already exists, tell the user which stage it reached and continue from there.

## Stages

Give each agent the absolute run folder path, the base commit, and only what its row lists. Never pass on your own opinion or another agent's claims about its work.

| Stage | Run | Reads | Leaves in the run folder |
|---|---|---|---|
| Spec | `factory-spec` agent | `request.md`, the issue number if any, the design triggers below | `spec.md`, same text as the issue description |
| Design | `factory-designer` agent, only if complex | `spec.md` | `design.md` |
| Implement | `factory-implementor` agent | `spec.md`, `design.md` | commits on the branch |
| Find | `factory-finder` agent | `spec.md`, the diff | `findings.md` |
| Verify | `factory-verifier` agent | `findings.md`, `spec.md`, the diff | `accepted.md` |
| Fix | `factory-implementor` agent | `accepted.md`, `spec.md` | commits on the branch |
| Validate | `factory-validator` agent | `spec.md`, the running project | `validation.md`, `evidence.md`, `proof/` |
| PR | `/pr auto` skill, in this session | `evidence.md`, `spec.md`, the diff | the PR |

**After Spec:** create the branch `<issue number>-<short-slug>` from the up-to-date default branch. No issue number: `<short-slug>`. Note the base commit.

**Design** runs only if the spec is complex. It is complex if at least one is true:
- It changes how stored data is shaped, breaks an existing contract, or moves a security boundary. An added optional field or parameter does not count.
- It adds a service, a data store, or an external dependency.
- It needs coordinated changes in several parts of the system.
- There are two or more reasonable approaches with real tradeoffs.

Otherwise skip it, which is the normal case: one engineer could start coding from the spec at once. Tell the user in one line which way you went and why.

**Review is ONE pass.** Find, verify, fix, move on. Never run the finder again on the fixes. If `accepted.md` has no findings, skip Fix.

**Validate** gates the PR. On FAIL, start the implementor with `validation.md`, then validate again. After two failed repairs, stop: no PR, and give the user the failures. On BLOCKED, ask the user for what is missing.

## Questions

Agents cannot ask the user. If one returns `QUESTION:`:

1. Ask the user every question in one batch, with the agent's options and recommendation. Use AskUserQuestion, in several calls if there are more than it takes at once. If you cannot use it, print the questions and end your turn.
2. Never answer for the user, even if the answer looks obvious.
3. Add the questions and answers to `answers.md` in the run folder.
4. Send the answers to the same agent with SendMessage, so it keeps its context. If that is not possible, start a new one and point it to `answers.md`.

If a stage after Spec asks, and the answer changes what must happen, have `factory-spec` update the spec first. The issue stays the source of truth.

## Progress

One line to the user as each stage ends: the stage, and its result. At the end give:
- the PR link and the issue link
- findings: how many flagged, how many accepted
- anything not validated

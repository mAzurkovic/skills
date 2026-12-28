---
name: spec
description: Refine a feature, bug, or change request into clear requirements and a spec, ask batched questions until nothing is ambiguous, and post it as the GitHub issue description. Use when user says "/spec", "spec this issue", or /factory starts a run.
argument-hint: "<issue number | issue URL | path/to/file.md>"
---

# /spec

Turn a request into a spec that two different engineers would build to the same end result. The issue description is the source of truth. Load the `plain-english` skill, unless it is already loaded, and follow it for the spec and the questions.

## The one rule: WHAT, never HOW

Describe the end state that a user or caller can observe. Do not say how to get there.

- Leave out: files, functions, classes, libraries, tables, algorithms, patterns, tasks, steps.
- Allowed: JSON request and response shapes for an API change, UI mocks for a UI change. They are the end state.
- Test each line: could an engineer satisfy it in a completely different way? If not, it says HOW. Rewrite it.

| HOW (wrong) | WHAT (right) |
|---|---|
| Add a Redis cache to the search endpoint | A repeated search returns in under 200 ms |
| Add an `isArchived` column and filter on it | Archived projects do not show in the project list |

If the requester demands a technology, it is a constraint: ask whether it is a real one before you include it.

## Flow

1. **Read** the request, its comments, and linked issues. Read enough of the project to know how it behaves today and to answer your own questions. For a bug, find the current behavior and the expected behavior.
2. **List the gaps**: who it is for, exact behavior, limits, empty and error cases, permissions, existing data, what is out of scope.
3. **Ask in batches.** Put all open questions in one round, with concrete options and your recommendation first. Use AskUserQuestion, in several calls if there are more than it takes at once. Do not ask what the project or the request already answers.
4. **Repeat** until there is zero ambiguity. New answers can open new gaps. Never fill a gap with a silent guess. No gaps: ask nothing.
5. **Write** the spec in the format below. Check every line against the one rule.
6. **Post** it, then show the user the spec and the link.
   - Issue input: `gh issue edit <n> --body-file <file>`. This replaces the description. GitHub keeps the old text in the edit history.
   - `.md` input: `gh issue create --title <title> --body-file <file>`.
   - No GitHub remote: write it to the run folder if there is one, else over the `.md` file, and say that no issue exists.

   If a run folder was given, also save it there as `spec.md`.

## Format

Use these headings and no others.

```markdown
# <Title>

<1-2 sentences: the PURPOSE of this, and why it is needed.>

## Requirements

* [R1] <one clear, testable outcome>
* [R2] <one clear, testable outcome>

## Spec

<The end state in detail: behavior, limits, empty and error cases. JSON shapes or UI mocks where they help.>

## Out of Scope

* <what this does not cover>
```

- One outcome per requirement. If it has an "and", it is probably two.
- Someone who runs the product must be able to say yes or no to each requirement. No "fast", "easy", "properly".
- The Spec section adds detail to the requirements. It does not repeat them, and adds no new ones.
- The IDs (`R1`) live in the issue only. They never go into code, tests, docs, commits, or PRs.
- As short as it can be with nothing ambiguous.

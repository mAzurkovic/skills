---
name: pr
description: Open a pull request for the current branch with a short, clear description (Purpose, What Changed, Testing, Evidence) that proves the change works. Use when user says "/pr", "make a PR", "open a PR", or wants to merge a piece of code.
argument-hint: "[auto]"
---

# /pr

Open a PR for the current branch. Short, simple, and with proof that it works. Load the `plain-english` skill and follow it for the title, the body, and any commit message.

## Flow

1. **Check state.** `git status`, current branch, default branch (`gh repo view --json defaultBranchRef`). On the default branch: stop and ask for a branch name. Uncommitted changes: ask whether to commit them or leave them.
2. **Read the diff.** `git log <base>..HEAD` and `git diff <base>...HEAD`. Never guess what the code does.
3. **Run the tests and the build.** Use real results only.
4. **Get the evidence.** If a validation run gives you evidence, use it, but only if its commit is still HEAD. Otherwise make it now. See Evidence.
5. **Draft** the title (imperative, max 60 characters) and the body from the template.
6. **Show the draft** and wait for approval.
7. **Push and create.** `git push -u origin <branch>`, upload the images, then `gh pr create --title ... --body-file <temp file>`. Return the URL.

**`auto`** (from another skill): do not ask about uncommitted changes and do not wait for approval. Leave uncommitted changes out, and say so. Still stop on the default branch or a failed push.

**No GitHub remote:** do not create a PR. Save the body as `pr.md` in the run folder if there is one, else print it. Say that no PR exists.

## Template

```markdown
# Purpose

<1-2 sentences. Simple and clear: why this change is needed.>

Closes #<issue>

# What Changed

- <2-3 bullets>

# Testing

- <`command`: result>
- <build: result>

# Evidence

<proof that the change works>
```

- **Purpose**: the reason, not the code. Leave out the `Closes` line if there is no issue.
- **What Changed**: leave out the whole section if Purpose already makes it obvious.
- **Testing**: short bullets with real numbers, such as "`npm test`: 142 passed". Say what was not tested.
- No other sections. Short sentences, plain words, no filler.
- No requirement IDs such as `R1` anywhere. Describe the behavior.
- End with the attribution line from the system reminder, if there is one.

## Evidence

Every change has proof. No proof, no PR: stop and tell the user what is missing.

**UI change**: screenshots of the same screen, data, and window size, taken headless.

| Before | After |
|---|---|
| ![Before](<url>) | ![After](<url>) |

One row per changed state. For a new screen with no before, write "Did not exist". For BEFORE, run the base commit from a temporary `git worktree`.

`gh` cannot upload images. Run `${CLAUDE_SKILL_DIR}/scripts/upload-assets.sh <branch> <image>...`. It puts them on a separate `pr-assets` branch and prints the URLs. Never commit them to the PR branch.

**API or contract change**: the JSON input and the JSON output, from a real call. Show the old output too if it changed.

**Anything else**: the command and its real output, before and after where that shows the change. For a bug, show it failing, then fixed. For docs or config with no runtime effect, show the rendered or parsed result.

- Run the real code on the final commit. Copy the output. Never write or edit it by hand. Mark cuts with `[...]`.
- Remove tokens, keys, and private data.
- 1 to 3 examples that show the behavior this PR changes. A test count is not evidence.
- Ask before any paid or third-party call. In `auto`, do not make one.

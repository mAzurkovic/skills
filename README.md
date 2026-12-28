# skills

Personal [Claude Code](https://claude.com/claude-code) skills.

## Layout

```
skills/
  <group>/
    <skill-name>/
      SKILL.md      # frontmatter (name, description) + instructions
      ...           # optional scripts, references, assets, examples
agents/
  <name>.md       # subagents that skills start
install.sh          # symlinks skills and agents into ~/.claude
```

Groups are for organizing only. Claude Code sees a flat list: folder name = skill name = slash command, so names must be unique across groups.

## Install

```bash
git clone https://github.com/mAzurkovic/skills.git
cd skills && ./install.sh
```

Skills and agents are symlinked, so editing them here updates Claude Code immediately. Existing non-symlink folders with the same name are backed up as `<name>.bak.<timestamp>`. Re-run after adding a new skill or agent.

## Skills

### factory

One request in, one validated PR out: `/factory <issue | file.md>`.

```
input → spec → (design) → implement → find → verify findings → fix once → validate → PR
```

| Stage | Runs as | Does |
|---|---|---|
| Spec | `factory-spec`, using `/spec` | asks batched questions until nothing is ambiguous, posts requirements + spec as the issue description |
| Design | `factory-designer` | short technical design, only for a complex spec |
| Implement | `factory-implementor` | smallest complete change, tests, no comments |
| Review | `factory-finder` → `factory-verifier` | one pass: flag issues, then accept only the legitimate ones for the implementor to fix |
| Validate | `factory-validator` | runs the real project against each requirement and keeps proof |
| PR | `/pr` | opens the PR with the evidence |

Working files go in `.factory/<issue>/` in the target repo and are never committed. `/spec` and `/pr` also work on their own. Every stage writes by the rules in `plain-english`.

### dev

Spec-driven feature workflow. Each step writes to `./specs/<feature>/`.

Large projects: `/to-brd` → `/to-design` → `/to-milestones` splits the design into milestones in build order in `./specs/<project>/milestones.md`. Then per milestone, in order: `/to-design M<n>` (only if the milestone is complex enough) → `/to-tasks M<n>` → `/implement-feature`. Each milestone's files go in `./specs/<project>/m<n>-<name>/`.

| Skill | Input | Output |
|---|---|---|
| `/to-brd` | idea, blurb, rough doc | `requirements.md` |
| `/to-design` | `requirements.md` | `design.md` |
| `/to-milestones` | large `design.md` | `milestones.md` |
| `/to-tasks` | `design.md` | `tasks.md` |
| `/implement-feature` | `tasks.md` | code + tests, 100% coverage on changes |
| `/pr` | branch diff vs default branch | GitHub PR: Purpose, What Changed, Testing, Evidence |
| `/verify` | spec + running system | pass or fail per case, from a real deploy and call |
| `/expert-review` | uncommitted changes, branch, or PR | numbered findings: bugs, risks, idiom, lean |

### hardware

KiCad board workflow. Pairs with the `kicad-happy` plugin skills.

| Skill | Input | Output |
|---|---|---|
| `/to-schematic` | `design-electronics.md` | `hw/<board>.kicad_sch`, ERC clean, datasheet check table |
| `/to-layout` | approved schematic | `hw/<board>.kicad_pcb`, DRC clean, fab files on request |

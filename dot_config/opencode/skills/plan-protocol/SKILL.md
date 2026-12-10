---
name: plan-protocol
description: Guidelines for creating and managing implementation plans with citations
---

# Plan Protocol

> **Load this skill** when creating or updating implementation plans.

## TL;DR Checklist

When creating or updating a plan, ensure:

- [ ] Plan is a Markdown file created with native `write` or updated with `edit`
- [ ] YAML frontmatter with `status`, `phase`, `updated`
- [ ] `## Goal` section (one sentence)
- [ ] `## Context & Decisions` table with citations (`ref:subagent:<sessionID>`, `ref:<path>`, or `ref:<url>`)
- [ ] Phases with status markers: `[COMPLETE]`, `[IN PROGRESS]`, `[PENDING]`
- [ ] Tasks with hierarchical numbering (1.1, 1.2, 2.1)
- [ ] Only ONE task marked `← CURRENT`
- [ ] `## Verification` section with exact commands and observed results
- [ ] Citations for all research-based decisions

---

## Storage

- Write the plan to `~/.opencode/plan/<slug>.md` by default. The built-in `plan` agent is allowed to write OpenCode plan files there.
- If the user or project specifies a plan path, use it instead.
- Create a new plan with `write`; update an existing plan with targeted `edit` calls. Read the file first so updates preserve existing content.
- The plan file is the source of truth. Native `todowrite` can track short-lived in-session steps when todos are enabled (`experimental.todo`), but it does not replace the plan.

## When to Use

1. Starting a multi-step implementation
2. After receiving a complex user request
3. When tracking progress across phases
4. After research that informs architectural decisions

## When NOT to Use

1. Simple one-off tasks → track steps inline or use native todos when enabled
2. Pure research/exploration → use subagents only
3. Quick fixes that don't need tracking
4. Single-file changes with no dependencies

---

## Plan Format

Use this exact markdown format:

```markdown
---
status: STATUS
phase: PHASE_NUMBER
updated: YYYY-MM-DD
---

# Implementation Plan

## Goal
ONE_SENTENCE_DESCRIBING_OUTCOME

## Context & Decisions
| Decision | Rationale | Source |
|----------|-----------|--------|
| CHOICE | WHY | `ref:SOURCE` |

## Phase 1: NAME [STATUS_MARKER]
- [x] 1.1 Completed task
- [x] 1.2 Another completed task → `ref:SOURCE`

## Phase 2: NAME [IN PROGRESS]
- [x] 2.1 Completed task
- [ ] **2.2 Current task** ← CURRENT
- [ ] 2.3 Pending task

## Phase 3: NAME [PENDING]
- [ ] 3.1 Future task
- [ ] 3.2 Another future task

## Verification
- `EXACT COMMAND` — observed result
- `EXACT COMMAND` — observed result

## Notes
- YYYY-MM-DD: Observation or decision `ref:SOURCE`
```

### Frontmatter Fields

| Field | Values | Description |
|-------|--------|-------------|
| `status` | `not-started`, `in-progress`, `complete`, `blocked` | Overall plan status |
| `phase` | Number (1, 2, 3...) | Current phase number |
| `updated` | `YYYY-MM-DD` | Last update date |

### Phase Status Markers

| Marker | Meaning |
|--------|---------|
| `[PENDING]` | Not yet started |
| `[IN PROGRESS]` | Currently being worked on |
| `[COMPLETE]` | Finished successfully |
| `[BLOCKED]` | Waiting on dependencies |

---

## State Machine

### Plan Lifecycle
```
not-started → in-progress → complete
                         ↘ blocked
```

### Phase Lifecycle
```
[PENDING] → [IN PROGRESS] → [COMPLETE]
                         ↘ [BLOCKED]
```

### Task Lifecycle
```
[ ] unchecked → [x] checked
```

### Critical Rules

1. **Only ONE phase** may be `[IN PROGRESS]` at any time
2. **Only ONE task** may have `← CURRENT` marker at any time
3. **Move `← CURRENT`** immediately when starting a new task
4. **Mark tasks `[x]`** immediately after completing them
5. **Record verification** after running commands, not before

---

## Citations & Research

### Research Flow

1. Use the native `subagent` tool with `code-researcher`, `external-researcher`, or the built-in `explore` agent.
2. The subagent call returns a `sessionID`.
3. Cite the research in the plan using that ID.

### Citation Formats

| Source | Citation |
|--------|----------|
| Subagent findings | `ref:subagent:<sessionID>` |
| Local file | `ref:path/to/file:line` |
| External documentation | `ref:https://example.com/docs` |

### When to Cite

| Situation | Action |
|-----------|--------|
| Architectural decision based on research | Add to Context & Decisions table |
| Task informed by research | Append `→ ref:source` to task line |
| Implementation detail from research | Inline citation in Notes |

### How to Verify Citations

- Read the cited file with `read` before relying on it.
- Re-check the cited URL with `webfetch` when external behavior matters.
- Use the subagent report returned for that `sessionID`; do not cite a session you did not use.

### ❌ NEVER

- Make up subagent session IDs, file paths, or URLs
- Cite research you did not actually receive
- Skip citations for research-based decisions

---

## Examples

### ✅ CORRECT: Well-formed plan

```markdown
---
status: in-progress
phase: 2
updated: 2026-01-02
---

# Implementation Plan

## Goal
Add JWT authentication with refresh token support

## Context & Decisions
| Decision | Rationale | Source |
|----------|-----------|--------|
| Use bcrypt (12 rounds) | Industry standard, balance of security/speed | `ref:subagent:ses_abc123` |
| JWT with refresh tokens | Stateless auth, mobile-friendly | `ref:https://example.com/jwt-guide` |

## Phase 1: Research [COMPLETE]
- [x] 1.1 Research auth patterns → `ref:subagent:ses_abc123`
- [x] 1.2 Evaluate token strategies → `ref:https://example.com/jwt-guide`

## Phase 2: Implementation [IN PROGRESS]
- [x] 2.1 Set up project structure
- [ ] **2.2 Add password hashing** ← CURRENT
- [ ] 2.3 Implement JWT generation

## Phase 3: Testing [PENDING]
- [ ] 3.1 Write unit tests
- [ ] 3.2 Integration tests

## Verification
- `bun test src/auth` — not run yet

## Notes
- 2026-01-02: Chose bcrypt over argon2 for broader library support `ref:subagent:ses_abc123`
```

### ❌ WRONG: Missing frontmatter

```markdown
# Implementation Plan

## Goal
Add authentication
```

**Error:** Plan must have YAML frontmatter with status, phase, updated.

### ❌ WRONG: Multiple CURRENT markers

```markdown
## Phase 2: Implementation [IN PROGRESS]
- [ ] **2.1 Task one** ← CURRENT
- [ ] **2.2 Task two** ← CURRENT
```

**Error:** Only one task may be marked CURRENT.

### ❌ WRONG: Decision without citation

```markdown
## Context & Decisions
| Decision | Rationale | Source |
|----------|-----------|--------|
| Use Redis | It's fast | - |
```

**Error:** Decisions must cite research with a `ref:` source.

### ❌ WRONG: Verification claimed without a command

```markdown
## Verification
- Tests pass
```

**Error:** Record the exact command and the observed result.

### ❌ WRONG: Invalid phase status

```markdown
## Phase 1: Research [DONE]
```

**Error:** Use `[COMPLETE]`, not `[DONE]`. Valid markers: `[PENDING]`, `[IN PROGRESS]`, `[COMPLETE]`, `[BLOCKED]`.

---

## Troubleshooting

| Error | Fix |
|-------|-----|
| Missing frontmatter | Add `---\nstatus: in-progress\nphase: 1\nupdated: 2026-01-02\n---` with `edit` |
| Multiple CURRENT markers | Remove `← CURRENT` from all but the active task |
| Invalid citation format | Use `ref:subagent:<sessionID>`, `ref:<path>`, or `ref:<url>` |
| Missing goal | Add `## Goal` with a one-sentence description |
| Empty phase | Add at least one task to each phase |
| Invalid phase status | Use `[PENDING]`, `[IN PROGRESS]`, `[COMPLETE]`, or `[BLOCKED]` |
| Missing verification | Add `## Verification` with exact commands and results |

---

## Before Saving Checklist

Before finishing a plan update, verify:

- [ ] **Frontmatter:** Has status, phase, and updated date?
- [ ] **Goal:** Is there a clear, one-sentence goal?
- [ ] **Citations:** Are all research-based decisions cited with a `ref:` source?
- [ ] **Single CURRENT:** Is exactly one task marked `← CURRENT`?
- [ ] **Valid markers:** Do all phases use valid status markers?
- [ ] **Hierarchical IDs:** Are tasks numbered correctly (1.1, 1.2, 2.1)?
- [ ] **Verification:** Are commands and observed results recorded, with failures stated plainly?

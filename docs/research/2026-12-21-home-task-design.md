# Home as a task list — design (2026-12-21)

GPT-6.3 Astra. This is a design only: no source code, builds or provider calls, and nothing verified in the client. The owner turned AI summaries off.

## Concept

The per-project cards are replaced by **one compact, grouped list of work**. Home should answer three questions: what needs me, what is underway, and what can I start next.

The primary object is a **task**. Its identity is stable and doesn't depend on the conversation that produced it. Projects organize tasks, threads are where the work happens, and PRs are deliverables linked to tasks. A thread can report several tasks, and several threads can contribute to one task.

Navigation stays Home / All / Needs you / Running. Home has four views:

| View | Contents |
|---|---|
| **My queue** (default) | Decisions first, then blocked, in progress, and open |
| Active | In-progress and blocked tasks, plus running threads |
| Backlog | Open next steps |
| Done | Completed tasks, newest first; dismissed tasks behind a filter |

- **Grouping:** by status by default, with grouping by project one click away.
- **Filters:** project, machine, status, source and stale.
- **AI summaries:** hidden when turned off. When on, they sit behind a per-project **Catch up** disclosure.

## Layout

```text
Working   [Home] All  Needs you 3  Running 4    + New thread
[My queue] Active  Backlog  Done           / Filter tasks…
 Group: Status ▾   Project ▾   Filter ▾        1 offline
⌄ Needs you                                      3    Next →
  ◇  Approve merging PR #4            Overview   #4     8m
  !  Log in to Coolify                Sundial          42m
⌄ In progress                                    2
  ◐  Confirm final review fixes       Overview   #3     3m
⌄ Up next                                        4
  ○  Build the task-log reader        Overview          1h
  ○  Review deployment receipts       Sundial     8d stale
› Recently completed                            12
 ↑↓ Select   ↵ Details   x Complete   c New   / Filter
```

- **Rows:** 34–36px, muted metadata, tabular timestamps.
- **Colour:** stronger colour only for attention and failures.
- **Narrow screens:** metadata collapses before the title truncates.
- **Task detail:** reuses the resizable side chat. It shows a task header (title, detail, status, Work on this, Complete), the sources (threads), links, and then the existing chat, tabs and request cards.

## Interactions

| Key | Behaviour |
|---|---|
| `↑/↓`, `j/k` | Move through rows |
| `Enter` / `Shift+Enter` | Open the detail / open the full source thread |
| `n`, `Alt+↓` | Next decision |
| `x` | Complete or reopen a logged task |
| `e`, `s` | Existing settle and snooze on the source thread |
| `c`, `/`, `Esc` | New thread, filter, close |

- **Complete and Dismiss** are reversible local overrides, with Undo. They never approve, reply to or settle a thread.
- **Work on this** opens T3's native draft, prefilled with the task. The owner sends it.
- **Needs you** opens the actual thread asking, including subagents. Live requests keep their native controls.
- **No reports** falls back to today's data, labelled *Inferred*, with no checkbox.
- **Empty states** distinguish no matches, no open tasks, and machines being unavailable.

## Data and folding

All folding happens in a pure `workingTasks.ts` reducer.

- **Task identity.** A task is keyed by the canonical project group plus the entry `id`. Ungrouped projects fall back to environment and project ID. Tasks are never merged by display name.
- **Reading reports.** Reports come from completed runs: `run.output.value` first, then the final assistant `working-log` fence. Parse before excerpts are truncated. Ignore malformed reports, and strip the fences from readable outcomes.
- **Replay order.** Replay by completion time, with a deterministic tie-break. The latest explicit status wins. `supersedes` retires older ids, and silence never closes a task.
- **Local overrides.** Overrides are keyed to the report revision they were made against. A newer report replaces the override, and the row shows *Changed locally*. Unresolved tasks are marked stale after 7 days.
- **Decisions.** Native requests keep their identity. A matching logged decision only annotates the row. A task override never hides a live request.
- **PRs.** Deduplicated by URL: two chips plus "+N".
- **Limitation.** Today's reader only reads each thread's latest completed run. Earlier reports in already-loaded projections can be folded in, kept bounded by a compact local task index, and incomplete coverage is shown. Guaranteed full history, universal reporting and synced overrides would need more infrastructure.

## Code fit

These references are to the patched tree at 6373.

| Component | Role in the new design |
|---|---|
| `WorkingOverviewPage.tsx` | Already owns groups, shells, triage and live slots. Task selection must be kept separate from thread selection. |
| `WorkingHome.tsx` | Keeps its visibility-based reads and PR presentation. Its cards become grouped rows built from T3's `CollapsibleSectionHeader`, `Checkbox`, `Button`, `Menu` and `InputGroup`. |
| `workingOutcomes.ts` | Keep two temporary reads, a 10 s timeout, 300 cached runs and the 6 live slots. |
| `workingOverview.logic.ts` | Reuse requester dedupe, queue order, project grouping and outcome extraction. |
| `WorkingThreadDrawer.tsx` | Gains an optional task header. |
| `WorkingQuickNewThread.tsx` | Gains an initial prompt. |

## Slices

1. **Read-only task Home.** The grouped list, the report parser, the inferred fallback, and the existing drawer.
   - Tests: malformed fences, replay, supersede, multiple tasks per thread, bounded reads, zero AI calls.
2. **Personal workflow.** Views, search, local overrides and stale markers.
   - Tests: reload, undo, newer reports, offline coverage, keyboard.
3. **Unified decisions and execution.** Source switching, the shared decision queue, and Work on this.
   - Tests: subagent targeting, badge parity, failed triage, draft-only launch.

Each slice is verified in T3 desktop on the MacBook only.

## Owner choices (with recommendations)

1. **Default grouping:** status, with project one click away.
2. **Completed work:** a collapsed recent section, plus a Done view.
3. **Manually authored tasks:** defer until the agent-generated list proves useful.

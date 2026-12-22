# Agent-written task log — design (2026-12-21)

GPT-6.3 Astra, read-only design against T3 `12b85feed0`. Status: proposed, not built.

## Recommendation

Agents report what they did and what comes next as **structured run output** using T3's existing `t3_submit_output` tool. A short reporting skill and rule, shipped to every provider, backs this up. Working Overview reads the reports and folds them into a per-project task list. Today's inferred Home data and the opt-in AI summaries cover work that has no report. A separate task MCP server is deferred until real use shows it is needed.

## Why

- **Run output already exists end to end.**
  - `message.dispatch.outputSchema` asks for JSON.
  - The server validates `t3_submit_output`, stores `run.output.value` and publishes `run.output-submitted`.
  - The tool also works in plan mode.
  - The web client can read past output with `orchestration.getThreadProjection({fields:["runs"]})`.
  - Sources: `packages/contracts/src/orchestrationV2.ts:909`, `apps/server/src/orchestration-v2/runOutput.ts:49`, `ThreadManagementService.ts:1071`.
- **Issues** go to the configured forge or tracker, so automatic logging could publish private work. Use them only for shared deliverables.
- **Rejected:**
  - Milestones are in memory only.
  - Workflows and schedules don't capture ordinary turns.
  - Agent feedback can send reports outside the machine.
  - The orchestrator toolkit has no task create, read, update or delete.
- **Repo files** (`TASKS.md`, JSONL) lead to merge conflicts and worktree drift.

## Limits

- **First turns have no schema.** The web bootstrap path omits `outputSchema` (`orchestrationV2.ts:4436`). Only messages on an existing turn can carry it, through a frontend patch to `client-runtime/.../commands.ts:947`. The schema must never be attached to steering or restart messages, which the server queues.
- **Some agents can't report.** External OpenCode may not have T3's MCP tools, so it falls back to a structured final reply.
- **Not every turn is guaranteed to report.** Making that universal needs a T3 server change upstream. Until then:
  - agents are told to report before their final reply;
  - an empty report is allowed;
  - Working flags finished runs that have no valid report and offers a manual "ask for report".
  - There is no automatic extra model turn.

## Distribution

- **What ships:** a `working-log/SKILL.md` skill plus one mandatory rule.
- **How:** through Fleet, after separate approval, to the MacBook and dev-01.

| Provider | Rule file | Skill directory |
|---|---|---|
| Codex | `~/.codex/AGENTS.md` | `~/.agents/skills` |
| Claude | `~/.claude/CLAUDE.md` | `~/.claude/skills` |
| OpenCode | `~/.config/opencode/AGENTS.md` | `~/.config/opencode/skills` |
| Antigravity | `~/.gemini/GEMINI.md` | `~/.gemini/antigravity-cli/skills` |

- Stop hooks (Claude, Codex, Antigravity) and OpenCode plugins are optional later hardening. They cost extra installation, and a continuation turn may be billed.

## Schema

```json
{ "version": 1, "entries": [{ "id": "deploy-nightly", "kind": "decision-needed",
  "title": "Log in to Coolify", "detail": "Nightly deployment needs authentication",
  "status": "open", "links": [], "supersedes": [] }] }
```

- `kind`: `done | next | blocked | decision-needed`
- `status`: `open | in-progress | completed | dismissed`
- The environment, project, thread, run, time, provider and model come from T3, not from the agent.
- **Combining entries:** entries with the same project and id are merged, keeping where each came from. Agents close items explicitly by id. A user's check-off is a reversible local override.
- **No silent closing:** an item is never treated as complete just because nothing has mentioned it. Unresolved items are flagged as stale after 7 days.

## Slices

1. **Reader and skill.** Tests cover malformed reports, duplicates, closing and reopening items, identity across machines, and replaying history.
2. **Native output pilot.** Tests cover all four providers, normal replies, the first-turn fallback, steering, cancellation and missing reports.
3. **Home integration.** Tests cover:
   - queue and count parity;
   - reversible check-offs;
   - stale and offline states;
   - bounded reads;
   - no AI summary calls for projects that already have reports.

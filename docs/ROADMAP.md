# Working Overview roadmap

Decided 2026-12-21. Sources: the GPT-6.3 Astra audit ([research/2026-12-21-audit.md](./research/2026-12-21-audit.md)) and the Glasshouse research ([research/2026-12-21-glasshouse.md](./research/2026-12-21-glasshouse.md)).

Principles that apply to every item:

- Keep per-thread toolbars minimal. Never add per-thread copies of T3's global settings (Tab autofill, composer, notifications, providers follow T3).
- Reuse T3's own components, APIs and launch paths before writing new ones.
- Actions that change state wait for the server before the page moves on, and failures stay visible and actionable.
- Keep live subscriptions bounded. Mount expensive panels only when visible.

## Batch 1 — Reliability (A) and removals (D)

Status: done 2026-12-21 (five GPT-6.3 Astra review rounds). Not yet checked in the real client.

Notes:
- "Needs you" counts only decisions: approval, question, guest request, failed, plan ready. Unseen completions stay in the inbox but aren't "Needs you".
- Quick Start opens T3's native draft page with the prompt filled in (T3's send path only works inside its composer); press Enter there to send.
- The side chat moves on only after the server confirms the action and the thread shows the new state; it holds while offline, disconnected or pending.

### A. Reliability

1. **One decision queue.** Next, `Alt+↓`, auto-advance, the "Needs you" filter and its badge all read one ordered, visible queue.
   - Next cycles through every entry (no A → B → A while C waits) and respects filters and skipped rows.
   - Next opens the thread that is actually asking: the parent if it has its own request, otherwise the child that needs input.
   - The filter and badge count the same decisions, including guest requests, and count a parent and its mirrored child request once.
2. **Settle, reopen and wake wait for the server.** Same model as snooze: no advance on failure, an error toast, no duplicate submissions. Keyboard, buttons and title menu share one path.
3. **Opening a failed thread keeps it in the inbox** until you navigate away or its state really changes. Visiting it no longer counts as triage.
4. **Quick Start launches through T3's own path,** honouring the project's worktree defaults and bootstrap, or opens T3's full draft when that isn't possible. The target project is captured when the launcher opens and doesn't change while you type.
5. **Smaller fixes**
   - "Past 24h" usage is a rolling 24 hours (T3's UsagePage window), not today.
   - Older settled threads load on paginated servers (reuse `olderSettledShelf`).
   - `build.sh` restores the previous build if it is interrupted mid-install.

### D. Removals

- Remove the duplicate **Back to parent** button when the parent breadcrumb is visible (keep it only as the narrow-layout fallback).
- Remove the undocumented `d` (skip) shortcut.
- Remove Quick Start's independent launch path (see A4).

## Batch 2 — Quick wins (B)

Status: done 2026-12-21 (GPT-6.3 Astra review, Sonnet 5.6 re-review approved 9/10). Not yet checked in the real client.

Notes:
- Item 9 uses T3's own "Settled/Snoozed · Undo" notice (it also restores pins and order) instead of a second receipt. It shows in the sidebar footer, so it isn't visible while the sidebar is collapsed; Mod+Z still works.

6. **Decisions get live preview slots first.** The six live-detail subscriptions go to the selected thread and pending decisions before running work. Collision monitoring keeps its own coverage.
7. **PR blockers** on the pull requests panel: failed checks, requested changes, conflicts, with sync age and unknown states.
8. **Woke and unread markers** (reuse `isThreadWokeUnseen`, `hasUnseenCompletion`), and a **disconnected machine** warning instead of a misleading "All caught up". Distinguish projects with the same name by environment.
9. **Quiet receipts after triage**, e.g. "Settled X · Reopen". Only on confirmed success; never imply an approval decision can be undone.

## Batch 3 — Glasshouse-style features (C)

10. **Answer simple questions without opening the chat,** on the selected row only. Provider-supplied single-choice answers inline; anything complex opens the side chat. Reference: Threadalus `RequestCard.tsx` (MIT).
11. **Project catch-up.** Click a project to focus the page on it, with a deterministic summary of decisions, active threads, PRs and recent completions. No model call.
12. **Simulator ownership.** Show which thread is using which device (T3 `device` state).
13. **Expandable sections** for extra subagents (actionable first) and collision details.

## Home — task list

**Slice 1 (built 2026-12-21)** made Home one list built from agent reports. In real use most of it was the agents' own log, so **Home now lists only what the owner has to do** (built 2026-12-21, not yet checked in the real client). Design: [research/2026-12-21-home-task-design.md](./research/2026-12-21-home-task-design.md).

- **Needs you now** is the existing decision queue. A to-do from the same thread annotates its row instead of repeating it.
- **Your to-dos** are open `decision-needed` and `blocked` entries, one per task. Those no report has touched for seven days fold under **Older**; one whose newest source thread is archived is hidden.
- **Check-off and Dismiss** are local, undoable overrides kept in this browser per machine and project. A newer report for the same task supersedes them.
- **Work on this** (`w`, or the to-do's menu; built 2026-12-21, not yet checked in the real client) opens T3's draft in the to-do's project, prefilled with its title, detail, pull requests, sole source thread and `working-log` id. The new thread's report reuses the id, so it updates or closes the same task. The owner sends it.
- **Ready to review** is up to five open pull requests (not draft, no failing or pending checks, conflicts or requested changes) and up to five unseen completions, without repeating what a request or to-do already shows.
- **Agent activity** (`next`, `in-progress`, `done` and inferred rows) keeps the grouped list from slice 1, collapsed at the bottom.
- Tasks are folded from [working-log v1 reports](./research/2026-12-21-agent-task-log.md): `run.output` first, else the last `working-log` fence of the final message. A task is its project group plus its id. The latest explicit status wins, `supersedes` retires ids, and silence closes nothing for other threads: a thread's owner reports are those naming a decision or blocker in any status, and a decision or blocker stays in Your to-dos only while some source thread's latest owner report still has it open, otherwise showing in Agent activity as handled; other reports drop nothing. All its pull requests merged or closed after it was first reported completes it; all its source threads settled, snoozed or archived hides it; to-dos from different threads sharing a pull request in a project are one row. A check-off lasts until a report changes the to-do's status, title or detail.
- Limits: reports are read from the completed runs in the loaded history of the 50 most recently run threads, two at a time with a ten-second timeout, so a task reported only further back can reopen or disappear after a reload; Home says when history may be missing. Agents still log some notes to each other as `decision-needed`; Dismiss is the remedy until the reporting skill is tightened.

**Next:** views, search and project grouping (rest of slice 2); source switching and the task header (rest of slice 3).

**Optional AI working summaries.** One summary per project, built from that project's threads on every connected machine and generated on the machine you refresh from: the local T3 environment (the primary one, else the connection to the service on this computer). The helper thread lives in that environment's copy of the project, or in its scratch project when it has none. Working asks once. Choose a provider, model, traits and timing in **Settings → Working**. Only an explicit **Enable summaries** authorizes a destination; consent given per environment by the earlier version does not carry over. Changing models requires fresh consent. The 5-minute cooldown is per project and the 12-per-hour cap per generating machine. Turning summaries off cancels pending work and clears local results. Home shows each project's summary under a closed **Catch up** disclosure, links each AI item to a source thread, and shows one line saying why when there is no summary.

While Working is open, the default groups completions for 30 seconds. Interval and manual refreshes share the same limits of one turn at a time, five minutes per project and twelve attempts per hour per environment. Each project sends up to eight threads and 6,000 characters, with at most 600 characters from each final reply. Redaction is best effort. The provider can charge for agent turns.

A fresh helper avoids inheriting a side chat parent's history. The add-on filters its marked ID and title from shell lists and deletes the helper after reading, with a retry for locally recorded leftovers on the next visit. Cleanup stops only the add-on's own run, then reads the thread again and deletes it only if it still holds nothing else. A helper that cannot be read is left alone and retried; one that someone used is renamed and kept. T3 has no conditional delete, so a message another client sends between that last read and the delete is lost. Generation and cleanup need Web Locks (HTTPS or localhost). Other clients may see it, and server or provider history may persist. Plan mode and required approvals cannot guarantee tool isolation. Real-client verification remains outstanding.

## Next: "Needs you" action items

The user's highest-value idea. Today the inbox shows threads. The goal is to show **only the action needed**, stated in one line, with the control to do it.

Examples:

- "**Sundial** needs you to log in to Coolify to update an env var on the nightly build." → **Open Coolify**. The thread keeps working once you're done.
- "**Ecomama** needs a password for the acceptance test." → a secure field, right there. The value goes straight to T3's secret store; the thread only learns it was saved.
- "**API refactor** asks: keep the old endpoint?" → **Yes / No / Reply…**
- "**Deploy** wants to run `rm -rf dist && vp build`." → T3's approval choices.
- Anything else → "**Thread** is waiting on you" → opens the side chat to reply.

What T3 already provides:

- Native pending requests: approvals, user-input questions with choices, and **secret requests** (`packages/contracts/src/secretRequest.ts`, `components/chat/SecretRequestCard.tsx`). Secret requests carry a label, a reason, optional named fields and an optional sign-in page URL (`secretRequestPageUrl`), which covers the "log in to X" and "enter a password" cases without a new backend.
- Submission paths with permission and duplicate checks (`usePendingThreadRequests.ts`, `SecretRequestCard`).

Open questions to think through before building:

1. **Free-text asks.** Many blockers are only in the agent's last message ("can you log into Render?"). Options: (a) a deterministic extractor for common patterns (URL plus "log in / sign in / authorize"), (b) a small, cheap model summary of the last assistant message, opt-in, or (c) nudge agents to use `request_secret` with a `url` so the ask is structured. (c) is free and reliable; (a) is a fallback; (b) needs a privacy and cost decision.
2. **"Done" signal.** After you log in somewhere, how does the thread learn to continue? A **Done, continue** button that sends a short reply ("Logged in, continue") is the simplest.
3. **Where it lives.** A compact action list at the top of the inbox, each row one sentence plus one control, reusing T3's secret card inside the row for secure input. Opening the row still opens the side chat.
4. **Identity and dedupe.** Key each action by environment, thread and request ID (Threadalus `requestKey()` is a reference) so parent and child mirrors count once.
5. **Security.** Secret values never render, log or leave T3's secret path. Sign-in links open only http(s) URLs, as T3 already enforces.

## Not doing

- Replacing T3's sidebar or default page.
- Full interactive cards for every thread.
- Analytics, wallets, physical-device feeds, gateway monitoring.
- Per-thread appearance or composer settings.
- External favicon lookups.
- Importing another fork's whole dashboard.

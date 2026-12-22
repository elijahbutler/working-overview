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

## Home — project catch-up

**Phase 1** is the default tab inside Working. It groups loaded threads by sidebar project and orders projects by their latest activity. Each card reads **Working on now**, **Needs you**, **Recently finished** and **Up next**, and leaves out empty sections. Recently finished covers the past seven days, including settled work, and lists five rows before **Show more**. When Customize allows, a PR shows as a chip on its thread's row (two, then a count); only a PR with no listed thread gets its own row. Merged PRs leave after seven days; open ones stay. Running rows name tool calls in plain words and never quote commands. A decision or running thread keeps its project visible even after seven days. A PR sync alone doesn't make an old project recent. Open All to browse older threads.

Home uses the existing decision queue, drawer, live previews and machine warnings. The server sends `latestVisibleMessage: null` in both shell builders. Visible cards share **two temporary detail reads** in addition to the existing **six live slots** for decisions, collision evidence and running work. Each read ends on a completed projection for the matching run, card exit or a ten-second timeout. Home caches a short outcome, up to three explicit next steps and a redacted final excerpt per run in memory (successful reads only, kept across tab switches, capped at 300 runs; a timed-out read retries on the next visit). It uses the PR title or completion status when the final assistant text is missing. Steps come from English list headings and link back to the source thread. They may already have been handled. No model or forge calls.

**Phase 2 — optional AI working summaries.** One summary per project card, built from that project's threads on every connected machine and generated on the machine you refresh from: the local T3 environment (the primary one, else the connection to the service on this computer). The helper thread lives in that environment's copy of the project, or in its scratch project when it has none. Working asks once. Choose a provider, model, traits and timing in **Settings → Working**. Only an explicit **Enable summaries** authorizes a destination; consent given per environment by the earlier version does not carry over. Changing models requires fresh consent. The 5-minute cooldown is per project and the 12-per-hour cap per generating machine. Turning summaries off cancels pending work and clears local results. Home keeps its ordinary rows, links each AI item to a source thread, and shows one line saying why when there is no summary.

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

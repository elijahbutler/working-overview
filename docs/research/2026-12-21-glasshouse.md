# Glasshouse research — 2026-12-21

GPT-6.3 Astra (high effort). Read-only: public pages, repos and APIs, screenshots and sampled video frames. No downloaded code was run; no authenticated X or Discord access.

## Where it lives

Glasshouse is a T3 Code custom frontend by Harssha ([X post](https://x.com/Harsshavardan3/status/2131105628605296745), a long-form article from 2026-12-10). **The original source appears to be private.**

- [Full write-up](https://www.harssha.com/blog/glasshouse) — best resource: diagrams, screenshots, videos, architecture, lessons. [Markdown version](https://www.harssha.com/blog/glasshouse.md).
- [harssha6 on GitHub](https://github.com/harssha6); [harssha6/t3code](https://github.com/harssha6/t3code) is a plain MIT fork (upstream + font settings), no Glasshouse.
- [awesome-t3code-frontends](https://github.com/0xVirlx/awesome-t3code-frontends/blob/c183ffa4527ed76d184fa0f5640a6c5f01529073/README.md#L137) also lists it as source-unavailable.

### Public MIT reconstructions (borrowable with notice)

| Repo | What's there |
|---|---|
| [threadalus/t3code](https://github.com/threadalus/t3code/tree/b60d54c18777ae7668312b03789da862f420d6a4/apps/web/src/workspaceDashboard) | Most complete; built against [106 checked requirements](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/scripts/glasshouse/README.md) from the article; documents [10 it can't meet](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/scripts/glasshouse/IMPOSSIBLE.md). |
| [micahbank2/project-x](https://github.com/micahbank2/project-x/tree/27b0f17171b1f2b347bddf19427afa5eac59b477/apps/web/src/glasshouse) | Home, Spaces, sidebar, decision cards; [PR #2](https://github.com/micahbank2/project-x/pull/2) targets nightly `.6120` (close to our `.6133`). |
| [augustocollerone/t3code](https://github.com/augustocollerone/t3code/tree/186fc268767ad2fe7b1435d028a3965c39d490f6/apps/web/src/components/home) | Inline answers, receipts, keyboard nav, active projects. |

`jwryan9/t3code-glasshouse` is misleadingly named: plain upstream, no Glasshouse.

**Licence:** MIT code from the three reconstructions can be borrowed with copyright and permission notices kept. Harssha's code, screenshots and theme have no licence we could establish: reimplement ideas only.

## What Glasshouse does

- **Home, decisions first.** Narrow nav, summary column, wide column of actionable cards. Approval cards show command, explanation and real choices; question cards show answer chips and custom answer. After answering, the action row becomes a timestamped receipt linking to the conversation. Floating composer.
- **Decision queue (T3Q).** Native pending requests plus inferred decisions from a separate queue; dismissal reasons (handled, outdated, irrelevant, wrong context) feed ranking. Depends on companion infrastructure.
- **Spaces.** A project as a persistent workspace: catch-up, decisions, active chats, PRs; tabs for chats, PRs, files, meetings, automations; survives lead-agent handoff.
- **Pulse.** Devices (which simulator is occupied by which thread), analytics sparklines, wallets; secondary info behind disclosure rows.
- **Chat styling** (Messages-like bubbles) comes from a separate T3 theme, not Glasshouse.

Architecture: a fork of a matching T3 release built as a custom web frontend under `apps/web`, with a six-line root-layout integration and a 19-line optimistic archive/delete change.

## Implementation references (MIT)

| Feature | Where |
|---|---|
| Request identity | Threadalus [`model.ts`](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/apps/web/src/workspaceDashboard/model.ts#L112-L142): `nominee()`, `requestKey()` (scoped thread + request ID) |
| Inline answers | [`RequestCard.tsx`](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/apps/web/src/workspaceDashboard/RequestCard.tsx#L85-L210): `environmentThreadDetails.pendingRequestsAtom(ref)`, `respondToApproval` / `respondToUserInput`, rechecks permissions |
| Approval presentation | [`RequestApproval.tsx`](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/apps/web/src/workspaceDashboard/RequestApproval.tsx#L13-L50): provider options, T3 `ApprovalText` |
| Duplicate sends, receipts | [`requestOutcomes.ts`](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/apps/web/src/workspaceDashboard/requestOutcomes.ts#L228-L302) `sendOnce()`; [`RequestQueue.tsx`](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/apps/web/src/workspaceDashboard/RequestQueue.tsx#L21-L76) |
| Light receipts | Augusto [`homeReceipts.ts`](https://github.com/augustocollerone/t3code/blob/186fc268767ad2fe7b1435d028a3965c39d490f6/apps/web/src/components/home/homeReceipts.ts) |
| Project grouping | Threadalus [`deriveWorkspace()`](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/apps/web/src/workspaceDashboard/model.ts#L179-L367) |
| Device ownership | [`PulsePage.tsx`](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/apps/web/src/workspaceDashboard/PulsePage.tsx#L154-L266): `useDeviceState`, `SessionLink` |
| Smaller cards | Micah [`NeedsYouCard.tsx`](https://github.com/micahbank2/project-x/blob/27b0f17171b1f2b347bddf19427afa5eac59b477/apps/web/src/glasshouse/NeedsYouCard.tsx#L54-L108) |
| Disclosure | Threadalus [`PulseDisclosure.tsx`](https://github.com/threadalus/t3code/blob/b60d54c18777ae7668312b03789da862f420d6a4/apps/web/src/workspaceDashboard/PulseDisclosure.tsx) |

## Ideas to borrow (ranked)

1. **Next opens the actual requester** (child, not parent) — S, existing T3 child-input atom (`packages/client-runtime/src/state/threadShell.ts:721`).
2. **Decisions get live preview slots first** — S.
3. **Answer simple questions inline** on the selected row — M; reuse `usePendingThreadRequests.ts:280`, `ApprovalText`.
4. **Quiet receipts after triage** — S–M.
5. **Compact project catch-up** — M, deterministic.
6. **Simulator ownership** — M, `state/device.ts:38`, `DeviceSession`.
7. **Progressive disclosure for busy rows** — S.
8. **Learned decision queue** — L, needs a backend and a privacy/cost decision. Deferred.

## Not copying

Replacing the sidebar and default route; the decision list in three places; full cards for every thread; persistent approval shortcuts; per-thread appearance settings; hover-only navigation; analytics, wallets, physical-device feeds, gateway monitoring; external favicon lookups; importing another fork's dashboard.

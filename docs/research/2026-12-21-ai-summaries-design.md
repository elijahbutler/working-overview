# Opt-in AI working summaries — design (2026-12-21)

GPT-6.3 Astra, read-only design. **Decision (owner, 2026-12-21): frontend-only.** A dedicated server RPC would be cleaner but a custom frontend can't ship server changes.

## Constraints found

- No client RPC accepts a free-text prompt for T3's text generators (`apps/web/src/textGenerators.ts:200` only lists models / runs a fixed test). Server text generation also auto-substitutes providers on exhaustion (`apps/server/src/textGeneration/TextGeneration.ts:118`) and Codex can substitute models (`CodexTextGeneration.ts:309`), which would break consent to one provider/model.
- A headless agent turn is possible from the web client: `apps/web/src/components/DevReplayHost.tsx:38–88` uses `useOrchestrationCommand(threadEnvironment.startTurn)` with `bootstrap.createThread`, `modelSelection`, message and IDs outside ChatView.
- Listing: `isListedThreadLineage` (`packages/contracts/src/orchestrationV2.ts:253`) excludes subagents, side chats and workflow steps. No ordinary hidden/ephemeral flag. `forkSideChat` inherits parent context. Archive/delete need cleanup with crash windows.
- Tool isolation: narrowest is `approval-required` + `plan`; neither guarantees zero tools. `ThreadToolOverrides` (`packages/contracts/src/agentTools.ts:153`) only toggles named MCP servers/skills.

## Frontend-only mechanism

Run each summary as an agent turn on the user's chosen provider/model, kept out of thread lists (preferably a side chat under one "Working summaries" parent thread, or archive/delete after reading), in plan mode with approvals required and any approval request auto-declined. Read the final assistant message, parse, cache, clean up. Must be verified in a real client.

## Consent and settings

- Section **AI working summaries** in `WorkingSettingsPanel.tsx`; same form in a one-time first-visit `ui/dialog` (pattern: `components/settings/ChatGptWelcomeCoordinator.tsx:18`). **Enable summaries** / **Not now**; off unless accepted.
- Consent text: "This will use your selected provider and model to provide working summaries of recent and upcoming work for each thread." Plus subscription use/possible charges, what excerpts are included, frequency, retention, and a redacted sample.
- Picker: reuse `ProviderModelPicker` + `TraitsPicker` as in `ProjectDefaultsSettings.tsx:171–210`, with `useEnvironmentProviders`, readiness via `getOnboardingProviderState`. Own `ModelSelection` (`pickModelSelection`, `createModelSelection`). Never change T3 defaults.
- Persist versioned consent locally (next to `workingOverviewPreferences.ts`), per environment; reconfirm when the destination changes.

## Timing and budget

- Off by default. **On completion**, **Every 5/15/30 minutes**, or **Manual only**.
- Detect `latestRun.status` → `completed` from quiet shells; dedupe by environment/thread/run; baseline initial snapshots without sending.
- Coalesce per project 30 s; one request at a time; ≥ 5 min per project; ≤ 12 attempts/hour/environment incl. refresh; coordinate tabs (Web Locks). Skip unchanged input hash. Pause on disconnect, auth failure, exhausted usage window (`packages/shared/src/usageLimits.ts:27`) or rate limit. No provider substitution. Runs only while the app is open.

## Evidence and output

- Per project: ≤ 8 recent/changed threads (title, status, decision kind, PR states, ≤ 600-char final-answer excerpt), ≤ 6,000 chars total. Reuse Home's outcome reader/cache. Exclude tools, attachments, env assignments, secret-looking strings (redact before hashing). Excerpts are untrusted data.
- Output JSON `{"now":[],"recent":[],"next":[]}`, ≤ 3 `{ref,text}` per section, 160 chars each; validate schema and refs; Next needs evidence. Render plain text with source links.
- Home shows **AI summary · 3m ago · model ↻** above the deterministic card; failure falls back to deterministic Home. Turning off cancels queued work and clears results.

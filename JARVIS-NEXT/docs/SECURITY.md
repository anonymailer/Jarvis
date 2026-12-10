# SECURITY.md

Status: design. Nothing here is implemented. Tags: [V] verified in a source this session, [R] recommendation, [A] assumption.

## 1. Threat model (personal, single user, single Mac)

Assets: your files, mail and messages, calendar, browser sessions, microphone audio, the memory database, API keys.

Realistic threats, in priority order:

1. **Prompt injection through content** the assistant reads (web pages, emails, documents, window text) causing an action you never asked for.
2. **Model mistakes**: wrong tool, wrong argument, hallucinated success.
3. **Accidental destructive actions** (delete, overwrite, send, buy).
4. **Data leaving the Mac** via cloud escalation, logs, or crash reports.
5. **Over-broad macOS permissions** (Accessibility, Screen Recording, Automation, Full Disk Access) that make any bug dangerous.
6. **Always-listening microphone** misuse or accidental retention of audio.
7. Third-party model / package supply chain.

Out of scope: multi-user, remote attackers on the network (the app opens no inbound ports), nation-state adversaries.

## 2. Action risk tiers

Every tool declares a tier in its registry entry. The **Safety and Permission Manager classifies the concrete action** (what it is and what it touches), never the on-screen text or the model's own description of it. This follows the approach described by MacWork [V, S3].

| Tier | Meaning | Examples | Policy |
|---|---|---|---|
| T0 Observe | Read-only, local | list running apps, read a window title, read a calendar | Auto-run, logged |
| T1 Reversible | Local, easily undone, no third party | open an app, create a reminder, set volume, move a file within an approved folder to a new name | Auto-run after first-use approval per tool; logged; can be set to "always ask" |
| T2 Consequential | Hard to undo, or visible to others, or costs something | send email/message, delete or overwrite files, close unsaved documents, install software, run a shell command, change system settings, submit a web form, any cloud request containing personal data | **Explicit confirmation every time**, showing the exact action. Confirmation is spent on use and never carries to the next action |
| T3 Prohibited | Never automated | typing passwords, operating macOS permission prompts, solving captchas, payments, disabling security features, changing JARVIS's own permission or safety settings | Refuse and explain |

Additional rules:

- Deleting, sending, and paying can never receive a standing "always allow" grant [V pattern from MacWork].
- Only the human can create a standing grant, through the Settings UI. The model and tools cannot.
- When the screen content looks risky (login page, payment page), every action requires confirmation.
- Locked screen: UI-driving tools are disabled.
- Raw AppleScript execution is **off by default**; named, parameterised scripts only. Generic `do shell script` is T2 at minimum and never auto-generated from untrusted text.

## 3. Prompt-injection defence

1. External content (web, mail, files, UI text) is wrapped and labelled as untrusted data in the prompt. Instructions inside it never create tool calls on their own.
2. Tool calls produced after reading untrusted content are re-tiered one level higher (T1 becomes T2).
3. The planner may not add tools to a plan that were not justified by the **user's** request text.
4. The risk classifier sees the structured action, not prose.
5. Activity Log records which untrusted source preceded each tool call, for forensics.

## 4. Verification as a safety control

The Action Verifier rule (ARCHITECTURE.md section 5): a tool call is not a result. Reports use three states: **Verified** (independent evidence), **Unverified** (action issued, no evidence available), **Failed**. The assistant must say "I asked Mail to send it but I can't confirm it was sent" rather than "Sent".

## 5. Permissions and entitlements

| Permission | Needed for | Phase | Notes |
|---|---|---|---|
| Microphone | voice | 6 | Prompt on first use. Visible indicator whenever audio is captured |
| Speech Recognition | SpeechAnalyzer assets | 6 | Likely needs the speech-recognition-assets entitlement [V in S1: needed by SpeechAnalyzer in that project] |
| Accessibility | computer control | 5 | Granted per **code signature**, not path; rebuilds with ad-hoc signing can lose the grant [V in S3 and S5]. Plan for a stable local signing identity |
| Automation (Apple Events) | AppleScript to Safari, Mail, Calendar, Messages | 5, 8 | Per target app prompts. Add `NSAppleEventsUsageDescription` |
| Calendars / Reminders | EventKit | 8 | Request only when feature is first used |
| Screen Recording | screen observation fallback | 5 (late) | **Off until needed.** Prefer AX |
| Full Disk Access | none planned | | Do not request. Use user-chosen folders via open panels / security-scoped bookmarks |
| Network (client) | Ollama on localhost, optional cloud | 2, 4 | App Sandbox with client network only [R]. See open question on sandbox vs AX |

**Open question [A]:** an App-Sandboxed app has limited ability to control other apps; the likely path is a non-sandboxed, Hardened-Runtime, notarised-for-personal-use app. This must be decided in Phase 1 with the real toolchain. Avoid JIT and unsigned-executable-memory entitlements (the reason the WebView HUD in KofTwentyTwo/Jarvis needs `allow-jit` is one reason we do not adopt it [V S1]).

## 6. Privacy and cloud rules

- Cloud is **disabled by default**; enabling is per provider, in Settings, with a plain-language statement of what leaves the Mac.
- No silent requests: every cloud call shows provider + model, and is logged with token counts.
- Free tiers may use your prompts to improve provider products in some regions [V secondary, S Gemini/third-party lists]. Therefore **PrivacyGuard** treats all free-tier cloud as "untrusted for personal data".
- PrivacyGuard pipeline: classify content (secrets, credentials, contacts, mail/message bodies, file paths, health/finance terms) → redact or pseudonymise where possible (approach modelled on MacWork's on-device tagging [V]) → if sensitive data remains, **block and ask**, listing exactly what would be sent → fall back to local on refusal or error. If redaction/tagging fails, text is withheld, not sent [V pattern].
- Never send: file contents from outside the current request, passwords/API keys/tokens, full mail or message threads unless you explicitly approve that single request.
- Hard daily and monthly local counters; stop before provider limits. Providers' limits are read from responses, not hard-coded.
- Apple Private Cloud Compute (if ever used through Foundation Models) is treated as a cloud provider.

## 7. Secrets

- API keys only in Keychain. Never in config files, logs, memory DB, prompts, or Git.
- `.gitignore` from day one covers `*.env`, `*.key`, model folders, logs, DB files.

## 8. Voice and audio privacy

- No audio is written to disk by default. Optional debug capture is off and auto-expires.
- Wake-word detection runs on-device; transcripts are kept only if the conversation log is enabled.
- A hardware-style "mute" toggle that closes the audio engine entirely; the HUD shows the state [V design inspiration: another project closes the mic fully while muted, S: devkewalramani/Jarvis-local].
- Echo/self-trigger: JARVIS answering itself through speakers is a known failure in similar projects [V, a release note]; barge-in must be tested with speaker output (Phase 6 acceptance).

## 9. Data at rest

- SQLite files in `~/Library/Application Support/JARVISNext/` with user-only permissions [R].
- Encryption at rest: rely on FileVault [A user to confirm it is on]. App-level encryption is not planned (adds key management and little protection against local malware).
- Memory and conversation export/delete in Settings. "Delete everything" must work and be tested.
- Retention: activity logs 90 days by default [R, user-configurable]; memories until deleted.

## 10. Supply chain and assets

- Every model/asset recorded with source URL, licence, size, SHA-256, approver, date.
- Downloads happen only after your explicit approval; large models never auto-download.
- Pin Swift package versions; no `branch:` dependencies.
- Asset licence caveats: openWakeWord pretrained models are CC BY-NC-SA 4.0 (non-commercial, share-alike) [V]. Personal use only; never redistribute JARVIS NEXT with them unreviewed.

## 11. Development safety (for the coding agent)

- The existing JARVIS project is read-only and never modified.
- No `sudo`, no global installs, no `rm -rf` outside the repo; no writing to `~/Library` outside the app's own directory in tests.
- Tests that touch real apps (Hardware tests) run only on demand and use a throwaway test app/documents.
- Do not claim "compiled" or "tested" unless the command ran and passed; paste the command and result.

## 12. Known risks (summary)

| Risk | Likelihood | Impact | Mitigation | Owner phase |
|---|---|---|---|---|
| Small local models mis-select tools | High | Medium | schema validation, abstain-on-doubt, T-tiers, verifier | 3 |
| Prompt injection via web/mail | Medium | High | section 3 | 3, 8 |
| AX permission lost after rebuild | High | Low | stable signing identity | 1, 5 |
| 8 GB memory pressure causes swap and slow responses | High | Medium | one resident model, short keep_alive, benchmarks | 2 |
| Echo triggers false barge-in | High | Medium | voice-processing I/O, push-to-talk fallback | 6 |
| Wake-word licence blocks sharing | Certain if shared | Low (personal use) | document; consider alternatives | 6 |
| Free-tier data use | Medium | Medium | PrivacyGuard, default off | 4 |
| Over-reach by autonomous "proactive" features | Medium | Medium | proactive suggestions are notifications, never T2 actions | 10 |

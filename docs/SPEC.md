# Screen Sessions — Product & Technical Plan (V1)

iPad parental-control app. This document is the authoritative product spec for V1.

## Preamble — a user story

Maya is nine. On a Saturday afternoon she opens YouTube "for one video." Ninety minutes later she is still there — not because she chose to be, but because the feed never gave her a moment to choose anything. When her dad finally takes the iPad, there are tears, negotiation, and a bad end to a good day. Nobody in that scene did anything wrong. The apps are engineered to remove stopping points, and the tools parents have — a daily minutes budget that silently drains in the background — don't create any either.

With Screen Sessions, Saturday looks different. Maya's iPad shows three dots: three 45-minute sessions, hers to spend whenever she wants. After lunch she looks at the dots and thinks, *"If I use one now, I'll have two left for when Priya comes over."* She waits. At 3 PM she presses START, plays Roblox with her friend, and when the timer ends the games simply close — calmly, automatically, the same way for everyone. No parent hovering, no "five more minutes," no confiscated iPad. Maya spent her time **on purpose**. That decision — *is this worth one of my sessions?* — is the product.

## The pitch — why this, why now

**Where current tools fall short.** Every mainstream screen-time tool — including the ones built into the platforms — manages an *aggregate quantity*: "2 hours per day," ticking down invisibly while the child watches. That model has three failures. It never asks the child to decide anything, so it teaches nothing. It ends sessions mid-activity with a surprise cutoff, which turns every limit into a fight. And it makes the parent the enforcement mechanism — the nagger, the negotiator, the confiscator — which is exactly the relationship damage families are trying to avoid.

**The mental-health case.** Short-form video, algorithmic feeds, and live-service games are built around variable-reward loops that deliver dopamine on the app's schedule, not the child's. For a developing brain, the concern isn't screen exposure per se — it's that hours of externally-driven reward can crowd out the slower, self-directed cycles a child's reward system and curiosity develop through: getting bored, wanting something, choosing it, doing it, and *finishing* it. A child who slides into a fourth hour of Shorts never practices any of those steps.

Screen Sessions restores that loop instead of just shrinking it:

- **A decision at the door.** Scarcity at the level of choices, not minutes. Starting a session is a deliberate act the child owns — the beginning of impulse control, not a rule imposed over it.
- **A real ending.** Every session has a hard, predictable stop the child knew about when they started. Endings stop being ambushes; anticipating an ending is a skill.
- **Space in between.** Between sessions, entertainment apps are simply unavailable — no willpower contest against an infinite feed. Boredom, and the curiosity that follows it, get room to happen.
- **The parent out of the loop.** The boundary is enforced quietly by the device, so the parent goes back to being a parent instead of a timer.

This is not surveillance software and not punishment software. It doesn't watch what a child does, and it doesn't frame technology as bad. It gives kids a structure inside which they can enjoy their games and videos *and* develop normally — because the boundary is fixed, but every choice inside it is theirs.

**The parent establishes the boundary. The child controls the choice inside the boundary.**

## 1. Product concept

Screen Sessions changes screen-time management from *"You have 2 hours and 15 minutes today"* to *"You have three 45-minute sessions today. You decide when to use them."*

The child has autonomy over **when** to use a session, but once a session starts:

- The session runs continuously.
- It cannot be paused.
- It ends automatically after 45 minutes.
- Restricted apps are immediately blocked at the end.
- One session is permanently consumed.
- After three sessions, no additional sessions can be started until the next daily reset.

The goal is not simply to reduce screen time. The product teaches **intentional consumption of technology**.

## 2. Initial use case

Default rule: **3 sessions/day × 45 minutes** (135 min/day potential), reset at midnight local time.

The parent determines which applications are controlled. Examples — controlled: YouTube, Roblox, Fortnite, TikTok, Instagram, Safari, games, streaming. Always available: Messages, FaceTime, Kindle, Calculator, school apps, Music, Maps, emergency/communication apps. The parent configures these lists.

## 3. Child experience

The child should not experience the product as punishment. The primary screen is extremely simple.

- **Before session**: "3 Sessions Remaining · 45 minutes each · START SESSION" with small text "Once started, this session cannot be paused."
- **During session**: "Session Active · 36:42 remaining · ● ● ○ · 2 sessions remaining after this one." Optional notifications at 15 / 5 / 1 minutes remaining.
- **Session ending**: "SESSION COMPLETE" — controlled applications become shielded; child returns to "2 Sessions Remaining · START NEXT SESSION."
- **After third session**: "ALL DONE FOR TODAY · Your sessions reset tomorrow." No additional session can be started without a parent override.

## 4. Fundamental session rule

A session represents **wall-clock time**, not accumulated app usage. A session started at 4:00 PM expires at 4:45 PM regardless of what the child does (plays continuously, switches apps, puts the iPad down, locks it). There is intentionally **no pause button** — starting a session should be a decision.

## 5. Core Apple technology

Native Swift + SwiftUI, using four Apple frameworks:

- **FamilyControls** — authorization (`com.apple.developer.family-controls` entitlement), privacy-preserving app/category picker. Parental-control authorization for a child requires approval from a parent/guardian in the same Family Sharing group. Anti-circumvention: an authorized child cannot delete the parental-control app, and cannot sign out of iCloud while one exists.
- **ManagedSettings** — `ManagedSettingsStore` shields selected apps/categories/web domains when no session is active; shields removed while a session runs; reapplied at expiry.
- **DeviceActivity** — per-session non-repeating schedule; the `DeviceActivityMonitor` extension reapplies shields at interval end **without the main app running**. Callbacks are tied to device use, so the stored `sessionEndDate` is authoritative and every entry point reconciles.
- **ManagedSettingsUI** — `ShieldConfigurationDataSource` / `ShieldActionDelegate` for the custom shield screen.

## 6–9. Selection, enforcement, scheduling, targets

- `FamilyActivityPicker` selects apps/categories/websites as privacy-preserving tokens; persisted in shared storage.
- Shields: locked → `shield.applications = selected`; session active → cleared; session expired → reapplied.
- Four targets: **ScreenSessions** (main app: onboarding, parent config, child dashboard, session engine), **ScreenSessionsMonitor** (DeviceActivityMonitor extension), **ScreenSessionsShield** (shield configuration — calm, not punitive: "Screen Time Finished · You've used this session · N sessions remain today"), **ScreenSessionsShieldAction** (V1: close only, no bypass; "Ask Parent" possible later).

## 10. Shared application state

App Group `group.com.kidkontrol.screensessions` shared by all targets. Stores: current day / reset date, sessions allowed & consumed, session duration, active session (ID, start, end, state), selected `FamilyActivitySelection`, parent configuration, override state. App Group `UserDefaults` + Codable JSON. Never rely on in-memory state only.

## 11. Session state machine

Explicit states: locked / sessionActive / sessionExpired / dailyLimitReached / parentOverride. Deterministic transitions.

**Start** (from locked, if `sessionsConsumed < sessionsAllowed`): generate session ID → save start date → compute end date → **increment usage immediately** → start DeviceActivity monitoring → remove shields → sessionActive.

**Active**: display `sessionEndDate − currentTime`. The countdown is never a decrementing stored integer — always derived from the absolute end timestamp (survives termination, backgrounding, timer suspension).

**Expiration** (`currentTime >= sessionEndDate`): reapply shields → stop monitoring → clear active session → record completion → locked or dailyLimitReached.

## 12. Daily reset

Based on a **stored calendar date**, not a background process at midnight. Every meaningful entry point runs `reconcileDailyState()`: if `storedUsageDate != startOfDay(today)` → reset session count, clear expired session, restore blocked state, update usage date. Resilient to overnight power-off.

## 13. Parent mode

Separate parent interface behind a **parent PIN** (4–6 digits, Keychain). Not device biometrics — the enrolled biometric identity on a child's iPad may be the child. Settings: sessions/day, duration, reset time, app selection (FamilyActivityPicker), rules (no pausing, consumed-at-start, warning notifications on/off, no rollover). Overrides (all PIN-gated): add session, add 15 minutes, end current session, lock now, unlock until tomorrow, reset today's sessions.

## 14. Starting a session consumes it

Consumed **immediately at START**, not after 45 minutes — otherwise force-quit/restart edge conditions could be exploited. The timer determines when access ends, not whether the session counts.

## 15–17. Reboot, force quit, clock changes

- **Reboot** mid-session: session still ends at its original end time; reboot after end time: shields restored immediately on next use. A reboot must never create additional time.
- **Force quit** of the main app has no effect on enforcement — extensions + ManagedSettings enforce independently.
- **Clock changes**: test timezone changes, DST, manual clock moves, travel, midnight during a session. Never grant additional sessions because a date appears to move backward; maintain `lastKnownUsageDate` with conservative reconciliation.

## 18. Notifications

Optional convenience alerts (15 / 5 / 1 min remaining, session complete). They are not enforcement; ManagedSettings is.

## 19–20. Entitlements

Required: `com.apple.developer.family-controls` (app + extensions), App Groups, notification permission. Do **NOT** request `com.apple.developer.family-controls.app-and-website-usage` in V1 — we don't need websites visited, raw app identities, browsing history, or activity reports; only privacy-preserving tokens and enforcement.

## 21. App Store entitlement approval

Family Controls works in development via the paid Apple Developer Program; **distribution** requires requesting permission from Apple. Request early; explain: parental-control product, parents set rules, children get discrete sessions, ManagedSettings shields, DeviceActivity enforces expiration, selections stay privacy-preserving.

## 22. Family Sharing requirement

Recommended setup: Parent Apple ID → Family Sharing → Child Apple ID → child's iPad. Onboarding requests `.child` authorization; parent/guardian approves; app verifies approved status. The child path provides the stronger anti-circumvention behavior.

## 23. Onboarding (< 5 minutes)

1. Concept intro → 2. Connect parent controls (Apple authorization UI) → 3. Choose controlled apps (FamilyActivityPicker) → 4. Create daily rule (sessions −/+, length 15/30/45/60; default 3×45) → 5. Parent PIN (4–6 digits) → 6. Ready → "Turn On Screen Sessions" immediately shields selected apps.

## 24–25. Privacy & no accounts

**Control without surveillance.** The app never knows what the child does inside apps — only the parent's token selection, session availability, start, and end. V1: no ads, no data selling, no web history, no message monitoring, no location, no content inspection, no profiling, no third-party analytics. **No backend, no accounts** — everything local.

## 26–27. MVP scope

Seven things done well: (1) parent authorizes Screen Time controls; (2) parent selects controlled apps; (3) parent configures sessions/day; (4) parent configures session length; (5) child starts one session at a time; (6) apps automatically shield at expiry; (7) daily allocation resets automatically.

Explicitly excluded: Android, web dashboard, remote parent control, chores, allowance, rewards, multiple children, location, content monitoring, AI, school schedules, analytics, subscriptions, social, communities, gamification. First prove: does the session model improve how a family manages technology?

## 28–29. Later phases

Phase 2: parent companion app (live status + remote overrides), scheduled availability windows, earned sessions. Phase 3: family technology operating system (morning/school/dinner/bedtime modes). None of this may contaminate V1's simplicity.

## 30. Positioning

"Screen time in sessions, not hours." Scarcity at the level of intentional decisions: the child asks *"Is this worth using one of my sessions?"* — that is the behavior we're trying to create.

## 31. Key technical risks to validate immediately

On a real child iPad: (1) apps reliably shielded; (2) START removes shields immediately; (3) non-repeating 45-min DeviceActivity schedule reliably restores restrictions at/after expiration; (4) enforcement survives force quit; (5) survives lock/unlock; (6) survives reboot; (7) child cannot delete the app after authorization; (8) child cannot bypass via Settings; (9) timezone/date changes; (10) session crossing midnight.

## 32. Technical spike first

First milestone is the **enforcement engine**, not the app: one test screen, short durations, verify START → unlock → elapse → auto-shield → counter decrements → repeat → no start after last session — through backgrounding, reboot, and normal child behavior.

## 33–34. Structure & data model

Targets as in §9 plus a Shared layer (SessionState, AppGroupStorage, FamilyActivitySelection, ManagedSettings controller). Data: `DailyPolicy` (sessionsAllowed, sessionDurationSeconds, resetHour, selectedActivities), `DailyUsage` (date, sessionsConsumed), `ActiveSession` (id, startDate, endDate, status), `ParentSettings` (notifications, warnings [15,5,1], parent PIN credential).

## 35. Definition of done for V1

A parent configures 3×45 on a child's iPad and hands it back. The child independently decides when to use each session. Every START yields 45 minutes; at the end the selected apps stop working; after three they stay unavailable until tomorrow. The child cannot reasonably circumvent controls without the parent. No parent negotiates another five minutes, remembers when a session began, or confiscates the iPad — the technology quietly enforces the rule.

## 36. Product principle

**The parent establishes the boundary. The child controls the choice inside the boundary.**

---

*Known validation risk (accepted before development): DeviceActivity callbacks are not a generic background timer — interval callbacks occur in connection with device use. The architecture treats the stored `sessionEndDate` as authoritative and reconciles at every entry point; the first engineering effort proves "START → 45 wall-clock minutes → reliable hard shield" across locked, backgrounded, and rebooted states.*

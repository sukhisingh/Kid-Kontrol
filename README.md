# Screen Sessions

An iPad parental-control app that replaces *"you have 2 hours and 15 minutes today"* with *"you have three 45-minute sessions today — you decide when to use them."*

Instead of an aggregate minutes budget that drains invisibly (and ends in a surprise cutoff and a fight), the child gets a small number of **intentional sessions**. Starting one is a real decision with a known, automatic ending; between sessions the controlled apps are simply unavailable. The parent sets the boundary once; the device enforces it quietly. No surveillance, no accounts, no backend — everything stays on the iPad. Full product rationale, user story, and spec: [`docs/SPEC.md`](docs/SPEC.md).

Built natively on Apple's Screen Time stack: **FamilyControls** (authorization + privacy-preserving app picker), **ManagedSettings** (shield enforcement), **DeviceActivity** (session expiry without the app running), **ManagedSettingsUI** (custom shield screen).

## Requirements

- **macOS with Xcode 15 or newer.**
- **A paid Apple Developer Program membership ($99/year).** The `com.apple.developer.family-controls` entitlement is **not available to free personal teams** — the project will not run on a device without it. Enroll at https://developer.apple.com/programs/ before building.
- **A physical iPad (or iPhone) on iOS/iPadOS 17+.** FamilyControls and ManagedSettings do not function in the Simulator.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`). The `.xcodeproj` is generated, not committed.
- For the real product configuration: a **child Apple ID in your Family Sharing group**, testing on the child's device with `.child` authorization. For solo developer testing, DEBUG builds offer an `.individual` authorization fallback on your own device.

## Building

```bash
brew install xcodegen
# 1. Put your 10-character Team ID into DEVELOPMENT_TEAM in project.yml
# 2. Generate and open the project:
xcodegen generate
open ScreenSessions.xcodeproj
# 3. Select the ScreenSessions scheme + your device, then Run.
```

Automatic signing registers the App Group and the Family Controls (Development) capability for all four targets. If Apple rejects the bundle IDs as taken, change the `com.kidkontrol` prefix **consistently** in three places: `project.yml` (all four `PRODUCT_BUNDLE_IDENTIFIER`s), the app-group string in all four `Config/*.entitlements` files, and `AppConstants.appGroupID` in `Sources/Shared/AppGroupConstants.swift`.

> Authored without a compiler in the loop: if Xcode reports build errors (most likely spots: `DeviceActivitySchedule(warningTime:)`, the `ShieldConfiguration` initializer, or the `familyActivityPicker` modifier), please report them back — they'll be small signature fixes.

## Targets

| Target | Kind | Role |
|---|---|---|
| `ScreenSessions` | App | Onboarding, child dashboard, parent mode, session engine UI |
| `ScreenSessionsMonitor` | DeviceActivityMonitor extension | Reapplies shields at session expiry, even with the app dead |
| `ScreenSessionsShield` | Shield configuration extension | The calm "Screen Time Finished" screen on blocked apps |
| `ScreenSessionsShieldAction` | Shield action extension | Shield buttons (V1: close only — no bypass) |

All four share `Sources/Shared/` (compiled into each target) and the App Group `group.com.kidkontrol.screensessions`. The core is `SessionEngine.reconcile()` — an idempotent state machine over persisted absolute timestamps, run at every entry point of every process, so late DeviceActivity callbacks, force quits, and reboots can never create extra screen time.

## App Store distribution

Development and personal device installs work with the paid membership alone. **Distributing** (App Store or TestFlight external) additionally requires Apple's approval of the Family Controls distribution entitlement — request it early via the [Family Controls entitlement request form](https://developer.apple.com/contact/request/family-controls-distribution) (explain: parental-control product; parents set session rules; ManagedSettings shields selected apps; DeviceActivity enforces expiry; selections stay privacy-preserving tokens). V1 deliberately does **not** request `com.apple.developer.family-controls.app-and-website-usage`.

## Validation matrix (run before building more product)

The spec's ten critical tests. Setup: complete onboarding on a real device, then in Parent Settings → Developer (DEBUG build) enable short durations and set sessions to 3 × 2 minutes.

| # | Test | Steps | Expected |
|---|---|---|---|
| 1 | Shielding works | Finish onboarding with YouTube/games selected | Selected apps immediately show the shield |
| 2 | START unshields | Press START SESSION, open a controlled app | App opens normally, right away |
| 3 | Expiry reshields | Let the session end with Screen Sessions closed | Controlled apps shielded again at/shortly after the end time |
| 4 | Force quit | Start a session, force-quit Screen Sessions | Session continues; expiry still reshields on time |
| 5 | Lock/unlock | Start a session, lock the iPad, unlock later | Countdown correct (wall-clock); expiry unaffected |
| 6 | Reboot | Start a session, reboot mid-session | After reboot the session is still active with correct remaining time; expires on schedule. Reboot after expiry → shields already up on next use |
| 7 | App deletion | As the child, try deleting Screen Sessions | Blocked under `.child` authorization. Also enable Screen Time → Content & Privacy → **Don't Allow Deleting Apps** on the device as belt-and-suspenders |
| 8 | Settings bypass | As the child, poke Settings → Screen Time | Child account can't remove the parental-control authorization |
| 9 | Clock tricks | Set date back a day; also change timezone | Sessions do **not** refill (conservative `max(day)` rule). Moving the date forward resets normally |
| 10 | Midnight crossover | Start a session at 23:59 (or with a duration crossing midnight) | Session finishes its full wall-clock time; afterwards a fresh day's allotment is available |

Known V1 limitation: sessions shorter than 15 minutes ride on a padded DeviceActivity schedule (Apple's minimum interval); on a completely untouched device the reshield can arrive up to a minute late. Real 15–60-minute sessions are unaffected.

## Repository layout

```
project.yml          XcodeGen project definition (source of truth)
Config/              Entitlements per target (+ gitignored generated Info.plists)
Sources/Shared/      Models, App Group storage, shield/schedule controllers, SessionEngine
Sources/App/         SwiftUI app: onboarding, child dashboard, parent mode, PIN, notifications
Sources/Monitor/     DeviceActivityMonitor extension
Sources/Shield/      Shield configuration extension
Sources/ShieldAction/ Shield action extension
docs/SPEC.md         Product & technical plan (V1)
```

# Changelog

## 0.1.1 — 2026-12-16

- Adopt MIT for the project, retaining the original installer license notice.

- Move server initialization and helper provisioning to a server-only `WaveGoreCleanupRuntime` and expose it through `GetLocalString()` for Safe Mut Loader, following Trader Anywhere's entry-point pattern. Local build and startup through SML verified on 2026-12-16; Workshop was updated to v0.1.1 on 2026-12-16.
- Local v0.1.1 log confirmed runtime initialization, one player helper and two cleanup calls. Dedicated-server startup with UKFP and Trader Anywhere v0.1.1 confirmed SML loaded the runtime and reported Ranked after automatic map travel; manual WebAdmin travel from Spillway to BioticsLab also reloaded the runtime through SML and retained its reported Ranked status. Single-client dedicated-server gameplay confirmed two cleanup calls. Actual perk XP and two-client cleanup remain unverified.
- Update existing Workshop item via SteamCMD with explicit `publishedfileid`; maintainer confirmed success and post-update checks. Add a preparation-only script with fixed IDs, isolated staging and required approved SHA256. Preparation script ran successfully on Windows; no second upload was performed.
- Adapt Windows installer and ZIP packaging from Trader Anywhere; preserve original MIT notice in `LICENSE-Installer.txt`. Windows mock-directory tests passed for initial install, repeated identical install, launcher reuse, backup and replacement, with the approved SHA256 confirmed. Release ZIP creation passed archive-content and binary SHA256 checks on Windows. Add the approved Workshop icon to the repository.

- Restrict helper creation to `KFPlayerController`, excluding WebAdmin's `TeamChatProxy` by class hierarchy.
- Synchronize sources into the user `KFGame/Src` directory instead of the SDK development tree; stale user sources caused the old unsupported-property warning.
- Back up the previous compiled package before each build and verify exit code, output freshness, and a fresh compiler log with zero errors and warnings.
- Add optional `-Brew` distribution build with fresh output and SHA256 verification; first local brew and distribution file confirmed on 2026-11-25.
- Add Workshop staging and guarded first-publication script plus description; fix preview path initialization and verify local staging against the brewed package hash.
- First Steam Workshop publication succeeded on 2026-11-25 (item `3845518084`). Disable repeated first publication; the first Workshop download was hash-verified.
- Fresh SDK compilation confirmed on 2026-11-25; multiplayer runtime validation of the filter remains pending.

## 0.1.0 — experimental source prototype

- Created stand-alone `WaveGoreCleanup` package with server-side client-helper provisioning.
- Implemented per-client, wave-start detection through replicated `KFGameReplicationInfo` properties.
- Calls local gore-manager operations to remove corpses and clear blood; destroys cosmetic giblets.
- Added safe Windows SDK preparation/build script and test plan.
- Local SDK compilation succeeded. Standalone KF-Spillway gameplay test on 2026-11-10 confirmed visible gore cleanup at wave start; `Launch.log` recorded two local cleanup events (58.88 s and 122.49 s).
- First dedicated-server test passed on W4 #2 (single localhost-connected client): server log confirmed both mutators, player connection and client-helper creation; blood and corpses visibly disappeared at the beginning of wave 2.
- Remaining validation: second network client and package distribution, join-in-progress, dropped weapon persistence, ranked/XP behavior.
- Known minor issue: the helper is also created for WebAdmin `TeamChatProxy_0` (planned filter).

- Renamed package, UnrealScript classes and source distribution from W4 Wave Cleanup to Wave Gore Cleanup; behavior unchanged.

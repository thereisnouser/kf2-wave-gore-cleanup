# KF2 Wave Gore Cleanup

**Automatically clear accumulated blood and corpses at the beginning of each wave in Killing Floor 2.** Wave Gore Cleanup removes old gore effects on each connected client's machine while allowing new effects to appear during combat.

## ✨ Features

- **Automatic wave-start cleanup** — no commands or extra keybinds.
- **Corpse removal** — clears the local dead-body pool and cosmetic giblets.
- **Blood removal** — clears persistent splats and temporary blood decal pools.
- **Normal combat effects** — new blood and corpses can appear again during the wave.
- **Non-invasive cleanup** — does not intentionally target dropped weapons, ammo or cash; pickup persistence still needs an in-game test.
- **No cheats required** — uses the game's gore-manager APIs rather than cheat console commands.

## 🎮 How to use

Join a server running the mutator and play normally. At the start of a new wave, the mod automatically clears accumulated gore. There is nothing to activate manually.

## 📦 Installation

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3845518084) (item ID: `3845518084`). Subscribing downloads the Workshop content but does not enable the mutator on a dedicated server. The first published package (v0.1.0) was downloaded and hash-verified. The existing item was updated to v0.1.1 via SteamCMD on 2026-12-16; the maintainer confirmed the post-update checks. Remote client delivery without a preinstalled package remains unverified.

> **Experimental build.** A public release ZIP is not available yet. The Windows installer and packaging script are in development and await local validation. Workshop distribution and multiplayer compatibility are still being tested. Use a separate modded/Unranked test server, not a live Ranked server.

### 1. Find your server folder

If your Windows dedicated server is currently running:

1. Press **Ctrl + Shift + Esc** to open Task Manager.
2. Open the **Details** tab, find `KFServer.exe`, right-click it and choose **Open file location**.
3. Go up two folders from `Binaries\Win64` to find the server root.

If it is stopped, use the installation folder specified in SteamCMD's `force_install_dir` or your hosting panel.

### 2. Prepare the mod for testing

Build the package using the Development instructions below. The resulting file is `dist/BrewedPC/Script/WaveGoreCleanup.u`.

For a Windows test server, stop all instances sharing its installation and copy the package to `KFGame\BrewedPC\WaveGoreCleanup.u`. This layout was verified for dedicated-server startup of v0.1.1 on 2026-12-16. Keep a backup of any existing copy. Connecting clients must also have access to the matching package.

### 3. Start the server with the mod enabled

Back up your existing server launcher, then add the mutator to the map URL. Keep all existing server options, ports and other mods.

**Example — no other mutators:**

```text
KF-Spillway?Game=KFGameContent.KFGameInfo_Survival?Mutator=WaveGoreCleanup.WaveGoreCleanupMutator
```

**Example — another mutator is already enabled:**

```text
KF-Spillway?Mutator=ExampleMod.ExampleMutator,WaveGoreCleanup.WaveGoreCleanupMutator
```

Do not add a second `?Mutator=` option. `ExampleMod.ExampleMutator` represents your existing mod. If you use a hosting panel, edit its mutator list or startup arguments instead.

### 4. Check that it works

Join your test server, finish a wave and watch the beginning of the next wave. Old blood and corpses should disappear, while new gore should continue to appear during combat.

Look for these messages in the server log:

```text
[Wave Gore Cleanup] Runtime initialized (v0.1.1)
[Wave Gore Cleanup] Client helper created for
```

The cleanup confirmation is written to the **client** log:

```text
[Wave Gore Cleanup] Local gore cleanup completed
```

### Uninstall

Stop the test server, remove only `WaveGoreCleanup.WaveGoreCleanupMutator` from the launcher (or the whole `?Mutator=` option if it is the only mod), then restart. Delete the unused package only once no server uses it.

## ⚠️ Compatibility

- Intended for modded/Unranked Survival servers. Not officially whitelisted by Tripwire; Ranked progression is not guaranteed.
- Standalone and single-client dedicated-server cleanup were visually verified with the original prototype.
- v0.1.1 initialized locally and completed two cleanup calls. On 2026-12-16, Safe Mut Loader loaded v0.1.1 alongside Unofficial KF2 Patch and Trader Anywhere after automatic map travel and reported the server as Ranked. A subsequent manual map change from Spillway to BioticsLab also reloaded the runtime through SML and retained its reported Ranked status. Single-client dedicated-server gameplay then confirmed two local cleanup calls. Actual perk XP and two-client cleanup remain unverified.
- Remote multiplayer, join-in-progress, automatic client package delivery, pickup persistence and actual perk XP remain unverified.

## 🛠️ Development

### Requirements

- Killing Floor 2 and Killing Floor 2 SDK, launched at least once.
- Windows PowerShell.

### Building

From the repository root, with the game and SDK closed:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\setup-and-build.ps1 `
  -SdkDir '<Killing Floor 2 SDK directory>' -Build -Brew
```

The script synchronizes the UnrealScript sources into the user `KFGame\Src` directory, registers the package, backs up the previous compiled file and requires a fresh compilation with zero errors and warnings. It then brews and hash-checks `dist/BrewedPC/Script/WaveGoreCleanup.u`.

Omit `-Brew` to compile only, or omit both switches to prepare the SDK sources and configuration only. No dedicated server files are modified.

### Release packaging (maintainers)

The Windows installer is adapted from Trader Anywhere. It validates the server folder, checks for running instances before replacing a package, backs up an existing package, verifies the installed hash, and creates a separate basic launcher without overwriting existing scripts. This launcher does not configure SML and may be Unranked. Existing custom launchers remain unchanged.

`package.ps1` creates `dist/WaveGoreCleanup-0.1.1.zip` from the approved build, installer and license files, verifies archive contents and the archived package hash. Packaging awaits the project license and Windows validation. The original installer license is retained in `LICENSE-Installer.txt`.

### Steam Workshop (maintainers)

Place the approved preview in `icon.png` at the repository root (or pass `-PreviewPath` to a PNG smaller than 1 MB). Prepare an isolated staging directory without uploading:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\publish-workshop.ps1 `
  -SdkDir '<Killing Floor 2 SDK directory>'
```

First publication succeeded on 2026-11-25: [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3845518084) (ID `3845518084`). The `-Upload` option is now disabled to prevent duplicate items. Preparation-only mode remains available for the historical uploader. For updates, use the separate SteamCMD preparation script below.

On 2026-12-16, SteamCMD successfully updated item `3845518084` using an explicit `publishedfileid`. To stage an update from a tested brewed binary, supply its approved SHA256 and an ASCII change note:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\prepare-workshop-update.ps1 `
  -ExpectedSha256 '<64-character approved SHA256>' -ChangeNote 'Release notes'
```

The script creates an isolated content directory and VDF with fixed app/item IDs. It verifies the binary and does not upload or request credentials. Open SteamCMD, sign in interactively as the item owner, and run the `workshop_build_item` command printed by the script. Check `Committing update...Success.`, then verify the downloaded package hash and existing item metadata. The VDF deliberately omits title, description and preview so this is a content-only update. Do not use the first-publication uploader for updates.

### Local testing

Launch KF2 with `-useunpublished -log` and run the following in the game console:

```text
open KF-Spillway?Game=KFGameContent.KFGameInfo_Survival?Difficulty=0?GameLength=0?Mutator=WaveGoreCleanup.WaveGoreCleanupMutator
```

Finish a wave, observe the cleanup, then confirm that new gore appears during combat. Also verify that dropped items remain available and that multiple clients see the cleanup.

### Implementation

The entry-point `WaveGoreCleanupMutator` supports conventional loading and advertises `WaveGoreCleanupRuntime` to Safe Mut Loader. The server-only runtime creates a replicated, owner-relevant helper for each `KFPlayerController`. Local initialization and dedicated-server loading through SML are verified for the v0.1.1 test build. The client-side `WaveGoreCleanupClient` checks replicated wave state every 250 ms and uses `KFGoreManager` and the local decal pools to remove old gore. It does not use cheat commands.

See [development notes](docs/development-notes.md) for build history, SDK troubleshooting, reference APIs and the remaining validation plan.

## 🔗 Links

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3845518084) · [Report an issue](https://github.com/thereisnouser/kf2-wave-gore-cleanup/issues) · [Changelog](CHANGELOG.md) · [Development notes](docs/development-notes.md)

---

*Made by thereisnouser*

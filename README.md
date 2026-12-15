<h1 align="center">Working Overview</h1>

<p align="center">Clear your inbox while your agents keep working. An unofficial custom frontend add-on for T3 Code.</p>

<p align="center">
  <a href="#install"><strong>Install</strong></a> ·
  <a href="./patches/working-overview.patch">Inspect patch</a> ·
  <a href="#keyboard-shortcuts">Shortcuts</a> ·
  <a href="#switch-back-or-uninstall">Switch back</a>
</p>

<p align="center">
  <img src="./.github/readme/hero.png" width="100%" alt="Working Overview with two inbox threads, three active threads, and a conversation open alongside them" />
</p>

> **Unofficial add-on.** Working Overview is an independent, open-source patch set for the MIT-licensed [T3 Code](https://github.com/pingdotgg/t3code) web frontend. It is not affiliated with, endorsed by, or maintained by T3 Tools, Inc. This repository ships only source patches and a local build script — no T3 Code binaries or brand assets.

Open a thread beside your inbox. Reply, approve, settle, or snooze it, and the next thread opens automatically. Running threads stay in view below. It changes only the frontend.

## What you get

- **Inbox and Working.** Threads that need you stay in the inbox. Replied and running threads move to Working.
- **Auto-advance.** Reply, approve, settle, or snooze, and the next inbox thread opens. The side chat closes when the inbox is empty.
- **Subagents.** Running and completed subagents appear under their parent thread. Open one, then return with **Back to parent thread**.
- **Collision warnings.** Get a warning when two active agents edit the same checkout or file.
- **Customize.** Show or hide pull requests, usage, limits, and keyboard hints from **Customize** or **Settings → Working**.

## Install

Built for **T3 Code Nightly `0.1.17-nightly.20261212.6133`** (upstream tag `v0.1.17-nightly.20261212.6133`). Check **About T3 Code** for your version. Other versions may fail to load; if that happens, choose **View → Restore Bundled Frontend**.

> **Only use code you trust.** A custom frontend can read your conversations, access connected environments, and run commands. Save unsent work before switching, and inspect [patches/working-overview.patch](./patches/working-overview.patch) before building.

Requires `git` and [Vite+](https://viteplus.dev) (`vp`, see the upstream [development guide](https://github.com/pingdotgg/t3code/blob/main/docs/operations/00_development.md#prerequisites)).

### macOS and Linux

Clone this repo and run the local builder. It clones official `pingdotgg/t3code` at the pinned tag, verifies the commit hash, applies the patches, and builds the frontend into `~/.t3/custom-frontends/working-overview` (never touching `~/.t3/userdata`):

```bash
git clone https://github.com/elijahbutler/working-overview.git
cd working-overview
./build.sh
```

Then in T3 Code desktop:

1. Open **View → Use Custom Frontend…** (on Linux, tap **Alt** to show the menu).
2. Paste `~/.t3/custom-frontends/working-overview`, or choose **Browse…** and select that folder.
3. Choose **Trust and Use**.
4. Open **Working overview** in the sidebar.

### Windows (or manual build)

```powershell
git clone https://github.com/elijahbutler/working-overview.git
git clone --depth 1 --branch v0.1.17-nightly.20261212.6133 https://github.com/pingdotgg/t3code.git t3code-working
cd t3code-working
git apply ..\working-overview\patches\working-overview.patch ..\working-overview\patches\working-overview-i18n.patch
vp i
cd apps\web
vp build
```

Then in T3 Code desktop:

1. Tap **Alt** to show the menu and open **View → Use Custom Frontend…**.
2. Choose **Browse…** and select `t3code-working\apps\web\dist` (the folder containing `index.html`).
3. Choose **Trust and Use**.
4. Open **Working overview** in the sidebar.

## Keyboard shortcuts

| Key | Action |
| --- | --- |
| `↑` / `↓` | Select a thread |
| `↵` | Open selected thread in side chat |
| `Alt+↓` (`Option+↓` on macOS) | Jump to next thread needing you |
| `e` | Settle thread |
| `s` | Snooze thread for 1 hour |
| `c` | Start a new thread |
| `/` | Filter threads |

## When T3 Code updates

Nightly builds update frequently. When T3 Code updates to a newer version:

1. Pull the latest patches in this repo (`git pull`) once updated for your Nightly tag.
2. Re-run `./build.sh`. T3 Code watches the build folder and reloads the window automatically when the new build lands.

If a newer desktop build breaks compatibility before an update is ready, choose **View → Restore Bundled Frontend**.

## Switch back or uninstall

1. Choose **View → Restore Bundled Frontend** in T3 Code desktop. Your servers, running agents, connections, and preferences stay intact.
2. Delete `~/.t3/custom-frontends/working-overview` and `~/.t3/custom-frontends/.working-overview-src` (or your `t3code-working` folder on Windows).

## Issues

Report problems in [elijahbutler/working-overview issues](https://github.com/elijahbutler/working-overview/issues), not to T3 Code.

## License and trademarks

Licensed under the [MIT License](./LICENSE).

The MIT license covers source code only. See T3 Code's [Trademark and Branding Policy](https://github.com/pingdotgg/t3code/blob/main/TRADEMARK.md). This project is unofficial and is not affiliated with or endorsed by T3 Tools, Inc.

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

> **Unofficial add-on.** Working Overview is an independent, open-source patch set for the MIT-licensed [T3 Code](https://github.com/pingdotgg/t3code) web frontend. It is not affiliated with, endorsed by, or maintained by T3 Tools, Inc. This repository holds source patches. Its releases are built from them in public, with T3's logos and icons replaced by a neutral mark.

Open a thread beside your inbox. Reply, approve, settle, or snooze it, and the next thread opens automatically. Running threads stay in view below. It changes only the frontend.

## What you get

- **Inbox and Working.** Threads that need you stay in the inbox. Replied and running threads move to Working.
- **Auto-advance.** Reply, approve, settle, or snooze, and the next inbox thread opens. The side chat closes when the inbox is empty.
- **Subagents.** Running and completed subagents appear under their parent thread. Open one, then return with **Back to parent thread**.
- **Collision warnings.** Get a warning when two active agents edit the same checkout or file.
- **Customize.** Show or hide pull requests, usage, limits, and keyboard hints from **Customize** or **Settings → Working**.

## Install

1. Download **[working-overview.zip](https://github.com/elijahbutler/working-overview/releases/latest/download/working-overview.zip)** and unzip it.
2. In T3 Code desktop, open **View → Use Custom Frontend…** (on Windows and Linux, tap **Alt** to show the menu), choose **Browse…**, and select the unzipped `working-overview` folder.
3. Choose **Trust and Use**, then open **Working overview** in the sidebar.

Each [release](https://github.com/elijahbutler/working-overview/releases) names the T3 Code version it's built for. Check yours in **About T3 Code**. Another version may fail to load; if it does, choose **View → Restore Bundled Frontend**.

> **Only use code you trust.** A custom frontend can read your conversations, access connected environments, and run commands. Every release is built in public by [this workflow](./.github/workflows/release.yml) from the [patches](./patches) in this repo. To check that your download came from that build, run `gh attestation verify working-overview.zip --repo elijahbutler/working-overview`.

### Build it yourself

Requires `git` and [Vite+](https://viteplus.dev). Replace the version with the one in **About T3 Code**:

```sh
git clone https://github.com/elijahbutler/working-overview.git
git clone --depth 1 --branch v0.1.17-nightly.20261217.6373 https://github.com/pingdotgg/t3code.git t3code-working
cd t3code-working
git apply ../working-overview/patches/working-overview.patch ../working-overview/patches/working-overview-i18n.patch
vp i
cd apps/web
vp build
```

In step 2 above, select `t3code-working/apps/web/dist` instead.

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

Download and unzip the release for your new version, choose its folder in **View → Use Custom Frontend…**, and delete the old folder. If there's no release for your version yet, choose **View → Restore Bundled Frontend** until there is.

## Switch back or uninstall

1. Choose **View → Restore Bundled Frontend** in T3 Code desktop. Your servers, running agents, connections, and preferences stay intact.
2. Delete the `working-overview` folder.

## Publishing a release

In this repo's **Actions** tab, open **Release**, choose **Run workflow**, and enter the T3 Code version. If the patches no longer apply to that version, the run fails before publishing anything.

## Issues

Report problems in [elijahbutler/working-overview issues](https://github.com/elijahbutler/working-overview/issues), not to T3 Code.

## License and trademarks

Licensed under the [MIT License](./LICENSE).

The MIT license covers source code only. See T3 Code's [Trademark and Branding Policy](https://github.com/pingdotgg/t3code/blob/main/TRADEMARK.md). This project is unofficial and is not affiliated with or endorsed by T3 Tools, Inc.

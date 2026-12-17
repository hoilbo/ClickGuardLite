# ClickGuardLite

[中文说明](README.md) · [Download source](https://github.com/hoilbo/ClickGuardLite/archive/refs/heads/main.zip)

## About

ClickGuardLite was developed with assistance from Codex and tried on a MacBook Pro with an M2 Pro chip.

ClickGuardLite helps when a Magic Trackpad sits below a keyboard in a laptop-style tray. Typing temporarily suppresses new left and right clicks across **all mice and trackpads** in your Mac session. Pointer movement, scrolling and existing drags remain available. It cannot distinguish a palm from an intentional click.

## Install and test

1. Quit older versions. Download and extract the source. Review [Install.command](Install.command), then run `bash Install.command` from the extracted directory. Install Apple Command Line Tools if prompted and rerun. No sudo is needed.
2. The installer tests, compiles, signs locally and opens `~/Applications/ClickGuardLite.app`. This is a source preview without a notarized binary. The interface is in Chinese. The complete macOS and hardware compatibility matrix remains unverified.
3. Allow Accessibility for this app in Privacy & Security. Check Input Monitoring if macOS requests it. Reopen if prompted. A checked shield means both event taps are active. A warning triangle opens permission and retry options.
4. Type at the end of a note while tapping an earlier line. The insertion point should stay put. Stop typing for more than half a second and try again. From shortest to longest the menu offers 150, 200, 300, 400, 500 (default) and 1000 milliseconds.
5. Optionally paste [Toggle.sh](Toggle.sh) into a **Run Shell Script** action in Shortcuts. Choose zsh and leave administrator access off.

Key down, repeat and release reset the timer. Modifier-only input and secure text fields may behave differently. If a key does not repeat, the timer can expire while it is held. To stop the app from Terminal run `pkill -TERM -U "$(id -u)" -x HBGuardLite`.

## Where to find the app

To keep installation privileges to a minimum, the installer uses `~/Applications`, the Applications folder inside your home directory. The Applications shortcut in the Finder sidebar usually opens the shared folder `/Applications`. Installing the app requires no `sudo`. Accessibility permission is a separate requirement for filtering clicks.

**Finder**

1. Open Finder and press **Command + Shift + G** to open Go to Folder.
2. Enter `~/Applications`, including the leading tilde, and press Return.
3. Double-click **ClickGuardLite.app** to launch it. Finder may hide the .app extension.

**Terminal**

Run this command to reveal and select the app in Finder.

```sh
open -R "$HOME/Applications/ClickGuardLite.app"
```

If you move the app, update its launch path in [Toggle.sh](Toggle.sh) and in your Shortcuts action.

## Privacy and removal

The app observes keyboard event types and timing. It does not extract key codes or text. Counters stay in memory. Only delay and permission-prompt preferences persist. No network requests, analytics or startup service. Review [the source](ClickGuardLite.m) before granting sensitive permissions.

To upgrade, quit and move the existing app aside before installing. An existing copy is opened rather than replaced. To uninstall, quit, trash the app, revoke permissions and remove your shortcut. Optionally run `defaults delete io.github.hoilbo.ClickGuardLite`.

[Report issues](https://github.com/hoilbo/ClickGuardLite/issues) with macOS version, device, timing and reproduction steps. Omit personal information. See [credits and licensing](README.md#致谢与许可). No open-source license has been selected.

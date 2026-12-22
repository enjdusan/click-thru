# ClickThru

ClickThru is a menu bar app for macOS 13 or later. It helps the first click reach a visible control in an inactive window.

## Download

**[Download the latest release (ZIP)](https://github.com/enjdusan/click-thru/releases/latest/download/ClickThru.zip)** · Apple Silicon and Intel

Unzip the download, move ClickThru to Applications and open it there. ClickThru has no Apple Developer ID signature or notarization. If macOS blocks the first launch and you trust this download, go to **System Settings → Privacy & Security → Open Anyway**.

## Build from source

Install Apple's command-line tools. Run this command from the project directory.

```sh
make app
```

Open `.build/ClickThru.app` to try it. To keep using it, copy it to Applications first. Use that copy when granting Accessibility access or turning on **Start at Login**.

## First launch

Look for the pointer icon in the menu bar. Choose **Open Accessibility Settings** to add or turn on ClickThru in System Settings. ClickThru starts enabled when it has access. Choose **Enable ClickThru** to pause or resume it. A slash or pause symbol shows when the app is off or blocked. Choose **Quit ClickThru** to close the app.

To keep normal macOS clicks in an app, switch to that app. Open the ClickThru menu and choose **Excluded Apps** → **Exclude [app name]**. The exclusion applies to all of the app's windows and stays in effect after you relaunch ClickThru. Choose **Remove [app name]** in the same menu to remove it.

## Publish a release

Push a tag such as `v0.1.0` on a commit that includes the release workflow. GitHub Actions runs the tests, builds one app for both processors and publishes `ClickThru.zip` on GitHub Releases. The tag sets the app version. The download link works after the first successful release.

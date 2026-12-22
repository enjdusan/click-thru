# ClickThru

ClickThru is a menu bar app for macOS 13 or later. It helps the first click reach a visible control in an inactive window.

## Build and open

Install Apple's command-line tools. Run this command from the project directory.

```sh
make app
```

Open `.build/ClickThru.app` to try it. To keep using it, copy it to Applications first. Use that copy when granting Accessibility access or turning on **Start at Login**.

Look for the pointer icon in the menu bar. Choose **Open Accessibility Settings** to add or turn on ClickThru in System Settings. ClickThru starts enabled when it has access. Choose **Enable ClickThru** to pause or resume it. A slash or pause symbol shows when the app is off or blocked. Choose **Quit ClickThru** to close the app.

To keep normal macOS clicks in an app, switch to that app. Open the ClickThru menu and choose **Excluded Apps** → **Exclude [app name]**. The exclusion applies to all of the app's windows and stays in effect after you relaunch ClickThru. Choose **Remove [app name]** in the same menu to remove it.

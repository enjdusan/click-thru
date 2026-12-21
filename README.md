# ClickThru

ClickThru is a menu bar app for macOS 13 or later. It helps the first click reach a visible control in an inactive window.

## Build and open

Install Apple's command-line tools. Run this command from the project directory.

```sh
make app
```

Open `.build/ClickThru.app` to try it. To keep using it, copy it to Applications first. Use that copy when granting Accessibility access or turning on **Start at Login**.

Look for the pointer icon in the menu bar. Choose **Open Accessibility Settings** to add or turn on ClickThru in System Settings. ClickThru starts enabled when it has access. Choose **Enable ClickThru** to pause or resume it. A slash on the icon shows when the app is off or blocked. Choose **Quit ClickThru** to close the app.

To keep normal macOS clicks in an app, switch to that app. Open the ClickThru menu and choose **Excluded Apps** → **Exclude [app name]**. The exclusion applies to all of the app's windows and stays in effect after you relaunch ClickThru. Choose **Remove [app name]** in the same menu to remove it.

## Test

Run `make test` to check the window choice, menu and saved preferences.

1. Open [the counter page](Tests/Manual/browser-counter.html) in a browser. Put the browser and Codex side by side on one display.
2. Pause ClickThru and focus Codex. Click **Add one** once. Check that the browser gains focus and the count stays unchanged. Use a browser where the first click only focuses the window.
3. Enable ClickThru and focus Codex. Move the pointer over the button. Check that Codex keeps focus. Click **Add one** once. Check that the browser gains focus and the count increases by one.
4. Repeat with the link, text field and toggle. Check that double-clicks, drags and shortcut clicks keep their normal behavior. Dismiss an open menu by clicking over the button. Check that the count stays unchanged.
5. Pause ClickThru and relaunch it. Check that the slash is still on the icon. Repeat step 2.
6. Enable ClickThru. Focus the browser and exclude it from the ClickThru menu. Repeat step 2 with ClickThru enabled.
7. With the browser in focus, click a control in another supported app. Check that it responds to the first click.
8. Quit and reopen ClickThru. Check that the browser is still under **Excluded Apps**. Remove the browser and repeat step 3.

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

### Check two windows of the same app

1. Reopen the counter page in a second window of the same browser. Arrange the windows so that both **Add one** buttons are visible.
2. Enable ClickThru. Focus one browser window, then focus Codex. Click **Add one** in the other browser window once. Check that this window gains focus and only its count increases by one.
3. Keep the browser active. Click **Add one** in the other window once. Check that focus moves to this window and only its count increases by one.
4. Overlap the two windows. Check that clicking **Add one** in the upper window changes only its count. Click **Add one** in an exposed part of the lower window. Check that the lower window gains focus and only its count increases by one.
5. Pause ClickThru. Focus Codex. Repeat the click in each browser window and compare it with the browser's usual behavior from step 2 above.

### Check exclusions

1. Enable ClickThru. Focus the browser and exclude it from the ClickThru menu.
2. Focus Codex. Click **Add one** once. Check that the browser gains focus and the count stays unchanged.
3. With the browser in focus, click a control in another supported app. Check that it responds to the first click.
4. Quit and reopen ClickThru. Check that the browser is still under **Excluded Apps**.
5. Remove the browser from the list. Repeat the ClickThru counter check in step 3 under **Test**.

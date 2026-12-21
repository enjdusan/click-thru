# ClickThru

ClickThru is a menu bar app for macOS 13 or later. This build shows Accessibility access and helps you find the permission in System Settings. Click-through is off in this build.

## Build and open

Install Apple's command-line tools. Run these commands from the project directory.

```sh
make app
open .build/ClickThru.app
```

Look for the pointer icon in the menu bar. Choose **Open Accessibility Settings** to add or turn on ClickThru in System Settings. Return to the icon to see the current permission. Choose **Quit ClickThru** to close the app.

Run `make test` to check the menu states.

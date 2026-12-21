SWIFT_FLAGS ?=
APP_NAME := ClickThru
APP_BUNDLE := .build/$(APP_NAME).app
APP_CONTENTS := $(APP_BUNDLE)/Contents

.PHONY: app test

app:
	swift build $(SWIFT_FLAGS) --configuration release
	mkdir -p "$(APP_CONTENTS)/MacOS"
	cp "$$(swift build $(SWIFT_FLAGS) --configuration release --show-bin-path)/$(APP_NAME)" "$(APP_CONTENTS)/MacOS/$(APP_NAME)"
	cp App/Info.plist "$(APP_CONTENTS)/Info.plist"
	codesign --force --sign - "$(APP_BUNDLE)"

test:
	swift test $(SWIFT_FLAGS)

PROJECT := calendar.xcodeproj
NIGHTLY_SCHEME := nightly
NIGHTLY_CONFIGURATION := Nightly
NIGHTLY_BUNDLE_ID := dev.frami.callisto.nightly
NIGHTLY_DERIVED_DATA := .build/xcode
NIGHTLY_PRODUCT := $(NIGHTLY_DERIVED_DATA)/Build/Products/Nightly/Callisto.app
NIGHTLY_INSTALL_DIR := $(HOME)/Applications
NIGHTLY_INSTALLED_APP := $(NIGHTLY_INSTALL_DIR)/Callisto Nightly.app

.PHONY: build install run restart open clean

build:
	xcodebuild -project "$(PROJECT)" \
		-scheme "$(NIGHTLY_SCHEME)" \
		-configuration "$(NIGHTLY_CONFIGURATION)" \
		-destination "platform=macOS" \
		-derivedDataPath "$(NIGHTLY_DERIVED_DATA)" \
		build

install: build
	mkdir -p "$(NIGHTLY_INSTALL_DIR)"
	ditto "$(NIGHTLY_PRODUCT)" "$(NIGHTLY_INSTALLED_APP)"

run: install
	open "$(NIGHTLY_INSTALLED_APP)"

# Builds, closes the app if it is open, and opens the new one. If the build fails, the app that is open stays as it is.
restart: build
	scripts/quit-app.sh "$(NIGHTLY_BUNDLE_ID)"
	rm -rf "$(NIGHTLY_INSTALLED_APP)"
	mkdir -p "$(NIGHTLY_INSTALL_DIR)"
	ditto "$(NIGHTLY_PRODUCT)" "$(NIGHTLY_INSTALLED_APP)"
	open "$(NIGHTLY_INSTALLED_APP)"

# Reveals the build output directory in Finder.
open:
	open "$(dir $(NIGHTLY_PRODUCT))"

clean:
	rm -rf "$(NIGHTLY_DERIVED_DATA)"
	rm -rf "$(NIGHTLY_INSTALLED_APP)"

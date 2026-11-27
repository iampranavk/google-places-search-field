## 3.3.0

### Fixed

- Selecting a suggestion on web and desktop now returns the coordinates. Clicking the list no longer closes it before the tap is handled.
- The suggestions list now scrolls when there are more results than fit on screen, and stays within the space below the field.
- The list follows window resizes on web and desktop.
- The hover highlight now fills the full width of each row.
- In dark themes, the field and list now stand out from the page instead of blending into the background.

### Added

- `suggestionsStyle`: customise the list's background, elevation, corners, padding, row padding, max height, gap, scrollbar, text styles and hover color with `SuggestionsStyle`.
- `suggestionBuilder`: draw each suggestion row yourself. Taps are still handled for you.
- `loadingBuilder` and `noResultsBuilder`: replace the loading spinner and the "No results found" message.
- Desktop support (macOS and Windows).

### Changed

- The list is no longer shown while the field is empty.
- The example app now has light and dark mode and custom style and row demos.
- Rewrote the README with a preview image, setup guide, filtering and customisation examples, and a parameters table.
- Added `CONTRIBUTING.md`.

## 3.2.0

- Dark mode: in a dark theme the field and its suggestions list now use
  the app's `ColorScheme` (surface and onSurface) instead of a white box
  with black text. Light themes look the same as before.
- Added `includedRegionCodes` to limit suggestions to certain countries.
- Added `languageCode` to choose the language of the suggestions.

## 3.1.0

- Added support for **Places API (New)**. Pass
  `apiVersion: PlacesApiVersion.v1` to use it. New Google Cloud projects
  cannot enable the legacy Places API and must use this.
- Added `includedPrimaryTypes` to filter suggestions by place type
  (Places API (New) only).
- The default is still the legacy API, so existing apps are unaffected.

## 3.0.0

**Breaking:** the widget now uses the standalone `material_ui` package
instead of `package:flutter/material.dart`.

- Requires Flutter 3.47 or newer.
- `inputDecoration` now takes an `InputDecoration` from
  `package:material_ui/material_ui.dart`. Apps that still import
  `package:flutter/material.dart` should stay on 2.x until they migrate
  (`dart fix --apply --code=migrate_design_widgets`).
- Fixes "No Material widget found" when used in an app that has migrated
  to `material_ui`.

Other changes:

- Added `requestHeaders` for API keys restricted to an Android or iOS app.
- Fixed a `setState() called after dispose()` error when the field is
  removed while a search is in flight.
- Request URLs are now fully encoded.
- A failed request now logs Google's status (for example `REQUEST_DENIED`)
  instead of only showing "No results found".
- Removed the debug print of the full place details response.

## 2.0.0

- **BREAKING CHANGE:** Removed the `google_maps_flutter` dependency to make the package map-agnostic. The `onLatLngSelected` callback now returns a custom `PlaceLatLng` object instead of a `maps.LatLng` object.
- **BREAKING CHANGE:** Removed the `flutter_google_places_sdk` native dependency. The package is now a 100% pure Dart implementation using direct REST API calls.
- **Feature:** Added UUID v4 Session Token management to drastically reduce Google Places API billing by grouping keystrokes into single sessions.
- **Feature:** Added full cross-platform support. The package now officially supports Web, macOS, Windows, and Linux natively.
- **Feature:** Added an optional `httpClient` parameter to the constructor to support Dependency Injection, making it easy to write automated widget tests with mock network responses.

## 1.0.2

- Fixed typo in README.md
- Added screenshot preview in `README.md`.
- No functional or API-level changes.

## 1.0.1

- Improved documentation.
- Updated `google_maps_flutter` to latest version.
- Minor code cleanup and formatting.
- Declared that the package does not support Flutter Web.
- Added platform support section in README.

## 1.0.0

- Initial stable release.
- Provides a customizable `GooglePlacesSearchField` widget.
- Integrates with `flutter_google_places_sdk` for autocomplete suggestions.
- Returns `LatLng` on place selection.
- Supports input decoration and style customization.
- Includes debounce logic and overlay suggestion list.

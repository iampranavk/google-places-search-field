# google_places_search_field

A ready-to-use Google Places search field for Flutter. Type a place, pick a suggestion, and get its latitude and longitude back in one callback. No map, extra screens or boilerplate needed.

**Works on:** Android · iOS · Web · macOS · Windows

## Features

- **Autocomplete as you type**: suggestions from Google Places, debounced to keep API calls low
- **Coordinates on select**: `onLatLngSelected` returns the place's latitude and longitude
- **Places API (New) and legacy**: choose with `apiVersion`
- **Filters**: limit results by country, place type and language
- **Fully customisable list**: colors, corners, padding, height and text styles, or build your own rows
- **Light and dark themes**: follows your app's `ColorScheme` out of the box
- **Billing-friendly**: uses session tokens, so a search and its selection are billed as one session
- **Works with `material_ui`** on Flutter 3.50+

## Installation

```bash
flutter pub add google_places_search_field
```

## Quick start

```dart
import 'package:google_places_search_field/google_places_search_field.dart';
import 'package:google_places_search_field/models/place_latlng.dart';

GooglePlacesSearchField(
  apiKey: 'YOUR_API_KEY',
  apiVersion: PlacesApiVersion.v1,
  hintText: 'Search places',
  onLatLngSelected: (PlaceLatLng coords) {
    print('${coords.latitude}, ${coords.longitude}');
  },
)
```

## Preview

![google_places_search_field preview](assets/showcase.png)

## Google API key setup

1. In the [Google Cloud Console](https://console.cloud.google.com/), enable **Places API (New)**.
   New projects can't enable the legacy Places API. If your project already has it, you can keep using `PlacesApiVersion.legacy`.
2. Create an API key and restrict it to the Places API.
3. Add an application restriction that matches your platform:
   - **Web:** HTTP referrers (your domains, plus `localhost` while testing)
   - **Android / iOS:** app restrictions, and pass the matching headers (see below)
4. Never commit your key. Load it from a config file that's in `.gitignore`, or from `--dart-define`.

### Keys restricted to an Android or iOS app

Google only accepts an app-restricted key over HTTP when the request identifies the app. Pass the headers with `requestHeaders`:

```dart
GooglePlacesSearchField(
  apiKey: 'YOUR_API_KEY',
  apiVersion: PlacesApiVersion.v1,
  onLatLngSelected: (coords) {},
  requestHeaders: Platform.isAndroid
      ? {
          'X-Android-Package': 'com.example.app',
          'X-Android-Cert': 'YOUR_SHA1_WITHOUT_COLONS',
        }
      : {'X-Ios-Bundle-Identifier': 'com.example.app'},
)
```

## Filtering results

```dart
GooglePlacesSearchField(
  apiKey: 'YOUR_API_KEY',
  apiVersion: PlacesApiVersion.v1,
  onLatLngSelected: (coords) {},
  includedRegionCodes: ['ae', 'om'],    // only these countries
  includedPrimaryTypes: ['locality'],   // only cities (v1 only)
  languageCode: 'en',                   // language of the suggestions
)
```

## Customising the suggestions list

Tweak the look with `SuggestionsStyle`. Every value is optional:

```dart
GooglePlacesSearchField(
  apiKey: 'YOUR_API_KEY',
  apiVersion: PlacesApiVersion.v1,
  onLatLngSelected: (coords) {},
  suggestionsStyle: SuggestionsStyle(
    backgroundColor: Colors.white,
    elevation: 8,
    borderRadius: BorderRadius.circular(20),
    padding: const EdgeInsets.symmetric(vertical: 8),
    itemPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    maxHeight: 280,
    gap: 8,
    hoverColor: Colors.grey.shade100,
  ),
)
```

### Build your own rows

`suggestionBuilder` lets you draw each row. Taps are still handled for you, so `onLatLngSelected` keeps working:

```dart
GooglePlacesSearchField(
  apiKey: 'YOUR_API_KEY',
  apiVersion: PlacesApiVersion.v1,
  onLatLngSelected: (coords) {},
  suggestionBuilder: (context, prediction) => ListTile(
    leading: const Icon(Icons.place_outlined),
    title: Text(prediction.primaryText),
    subtitle: Text(prediction.secondaryText),
  ),
  loadingBuilder: (context) => const LinearProgressIndicator(),
  noResultsBuilder: (context) => const SizedBox.shrink(), // hide when empty
)
```

## Parameters

| Parameter              | Type                    | Default             | Description                                         |
| ---------------------- | ----------------------- | ------------------- | --------------------------------------------------- |
| `apiKey`               | `String`                | required            | Your Google Places API key                          |
| `onLatLngSelected`     | `Function(PlaceLatLng)` | required            | Called with the coordinates of the selected place   |
| `apiVersion`           | `PlacesApiVersion`      | `legacy`            | `v1` for Places API (New), `legacy` for the old API |
| `hintText`             | `String`                | `'Search location'` | Placeholder text in the field                       |
| `inputDecoration`      | `InputDecoration?`      | `null`              | Replaces the field's default decoration             |
| `textStyle`            | `TextStyle?`            | `null`              | Style of the typed text                             |
| `includedRegionCodes`  | `List<String>?`         | `null`              | Limit results to these countries, e.g. `['ae']`     |
| `includedPrimaryTypes` | `List<String>?`         | `null`              | Limit results to these place types (v1 only)        |
| `languageCode`         | `String?`               | `null`              | Language of the suggestions, e.g. `'ar'`            |
| `requestHeaders`       | `Map<String, String>?`  | `null`              | Extra headers, e.g. for app-restricted keys         |
| `suggestionsStyle`     | `SuggestionsStyle?`     | `null`              | Look of the suggestions list                        |
| `suggestionBuilder`    | `SuggestionBuilder?`    | `null`              | Draw each suggestion row yourself                   |
| `loadingBuilder`       | `WidgetBuilder?`        | `null`              | Shown while suggestions load                        |
| `noResultsBuilder`     | `WidgetBuilder?`        | `null`              | Shown when a search returns nothing                 |
| `httpClient`           | `http.Client?`          | `null`              | Custom HTTP client, mainly for tests                |

## Example

A complete example with light and dark mode, a custom style and custom rows is in the [`example`](https://github.com/iampranavk/google-places-search-field/tree/main/example) folder.

## Contributing

Bug reports and pull requests are welcome. Please read [CONTRIBUTING.md](https://github.com/iampranavk/google-places-search-field/blob/main/CONTRIBUTING.md) first, and never include your API key in issues.

## License

BSD-3-Clause. See [LICENSE](https://github.com/iampranavk/google-places-search-field/blob/main/LICENSE).

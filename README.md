# Google Places Search Field

A Flutter search field for Google Places Autocomplete. The user types, picks a suggestion, and your app gets its latitude and longitude.

![Screenshot](assets/screenshot-1.png)

## Features

- **Session tokens built in.** Keystrokes and the final pick are grouped into one Google billing session.
- **Pure Dart.** No native SDKs or platform channels. It talks to Google over HTTP.
- **Simple result.** Returns a `PlaceLatLng` with `latitude` and `longitude`.
- **Customizable.** Pass your own input decoration, text style and hint text.
- **Light and dark.** Follows your app's theme brightness out of the box.
- **Testable.** Pass a mock `http.Client` to test without calling Google.

## Which version do I need?

| Your app imports                                               | Use      |
| -------------------------------------------------------------- | -------- |
| `package:material_ui/material_ui.dart` (Flutter 3.47 or newer) | `^3.0.0` |
| `package:flutter/material.dart`                                | `^2.0.0` |

Version 3 moved to the standalone `material_ui` package. If your app has migrated and you stay on 2.x, you will see a "No Material widget found" error. To migrate your app, run `dart fix --apply --code=migrate_design_widgets`.

## Setup

1. Enable **Places API (New)** in the Google Cloud Console.
2. Create an API key.
3. Add the package:

```yaml
dependencies:
  google_places_search_field: ^3.2.0
```

Older projects that already have the legacy **Places API** enabled can keep using it. See [Legacy or new API](#legacy-or-new-api).

## Usage

```dart
import 'package:google_places_search_field/google_places_search_field.dart';
import 'package:google_places_search_field/models/place_latlng.dart';
import 'package:material_ui/material_ui.dart';

GooglePlacesSearchField(
  apiKey: 'YOUR_GOOGLE_API_KEY',
  apiVersion: PlacesApiVersion.v1, // Places API (New)
  hintText: 'Search for a place',
  onLatLngSelected: (PlaceLatLng coords) {
    print('Selected: ${coords.latitude}, ${coords.longitude}');

    // With google_maps_flutter:
    // final point = LatLng(coords.latitude, coords.longitude);
  },
);
```

## Legacy or new API

Google has two Places web services. Pick the one your Cloud project has enabled with `apiVersion`.

| `apiVersion`                        | Google service      | Suggestions                                                |
| ----------------------------------- | ------------------- | ---------------------------------------------------------- |
| `PlacesApiVersion.v1`               | Places API (New)    | Every kind of place, or filter with `includedPrimaryTypes` |
| `PlacesApiVersion.legacy` (default) | Places API (legacy) | Regions only (cities, districts and similar areas)         |

New Google Cloud projects can only enable Places API (New). If the debug console shows `REQUEST_DENIED ... You're calling a legacy API`, set `apiVersion: PlacesApiVersion.v1`.

The default stays `legacy` so apps that upgrade keep working without changes.

### Options

| Parameter              | What it does                                                                       |
| ---------------------- | ---------------------------------------------------------------------------------- |
| `apiKey`               | Your Google API key. Required.                                                     |
| `onLatLngSelected`     | Called with the picked place's coordinates. Required.                              |
| `apiVersion`           | Which Places service to call. Defaults to `PlacesApiVersion.legacy`.               |
| `includedPrimaryTypes` | Limits suggestions to these place types, for example `['locality']`. New API only. |
| `includedRegionCodes`  | Limits suggestions to these countries, for example `['ae']`.                       |
| `languageCode`         | Language of the suggestions, for example `'en'`.                                   |
| `hintText`             | Placeholder text. Defaults to `Search location`.                                   |
| `inputDecoration`      | Replaces the default field decoration.                                             |
| `textStyle`            | Style of the typed text.                                                           |
| `httpClient`           | Custom or mock HTTP client.                                                        |
| `requestHeaders`       | Extra headers sent with every request. See below.                                  |

## API keys

The key is sent from the app, so restrict it in the Google Cloud Console.

- **Simplest:** restrict the key to the Places API you use, and set a daily quota.
- **Keys restricted to an Android or iOS app:** Google rejects these over plain HTTP unless the request identifies the app. Pass the identity headers with `requestHeaders`:

```dart
GooglePlacesSearchField(
  apiKey: 'YOUR_APP_RESTRICTED_KEY',
  requestHeaders: {
    // Android
    'X-Android-Package': 'com.example.app',
    'X-Android-Cert': 'YOUR_SHA1_FINGERPRINT',
    // iOS
    // 'X-Ios-Bundle-Identifier': 'com.example.app',
  },
  onLatLngSelected: (coords) {},
)
```

If search shows "No results found" for everything, check the debug console. A rejected key is logged as `REQUEST_DENIED`.

## Displaying results on a map

Google's terms restrict showing Places results on a non-Google map. Check the [Google Maps Platform terms](https://cloud.google.com/maps-platform/terms) before pairing this widget with another map provider.

## Testing

```dart
import 'package:http/testing.dart';

final mockClient = MockClient((request) async {
  // Return your fake Google JSON responses here
});

GooglePlacesSearchField(
  apiKey: 'TEST_KEY',
  httpClient: mockClient,
  onLatLngSelected: (coords) {},
)
```

## Contributing

Issues and pull requests are welcome on the [GitHub repository](https://github.com/iampranavk/google-places-search-field).

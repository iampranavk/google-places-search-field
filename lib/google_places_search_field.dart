import 'dart:async';
import 'dart:convert';
import 'package:google_places_search_field/models/place_latlng.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Which Google Places web service the field talks to.
enum PlacesApiVersion {
  /// The original Places API (`maps.googleapis.com/maps/api/place/...`).
  ///
  /// Google no longer lets new Cloud projects enable it. Use this only if
  /// your project already has "Places API" (legacy) enabled.
  legacy,

  /// Places API (New) (`places.googleapis.com/v1/...`).
  ///
  /// Required for new Google Cloud projects. Enable "Places API (New)" in
  /// the Cloud Console.
  v1,
}

/// Lightweight model to replace the heavy SDK prediction object
class PlacePrediction {
  final String placeId;
  final String primaryText;
  final String secondaryText;

  PlacePrediction({
    required this.placeId,
    required this.primaryText,
    required this.secondaryText,
  });

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    final structuredFormatting = json['structured_formatting'];
    return PlacePrediction(
      placeId: json['place_id'],
      primaryText: structuredFormatting['main_text'] ?? '',
      secondaryText: structuredFormatting['secondary_text'] ?? '',
    );
  }

  /// Parses a `placePrediction` object from Places API (New).
  factory PlacePrediction.fromV1Json(Map<String, dynamic> json) {
    final structured = json['structuredFormat'] as Map<String, dynamic>?;
    return PlacePrediction(
      placeId: json['placeId'] as String,
      primaryText:
          structured?['mainText']?['text'] ?? json['text']?['text'] ?? '',
      secondaryText: structured?['secondaryText']?['text'] ?? '',
    );
  }
}

class GooglePlacesSearchField extends StatefulWidget {
  /// The Google Cloud Places API key.
  ///
  /// Ensure that the Places API is enabled for this key in your
  /// Google Cloud Console.
  final String apiKey;

  /// Callback triggered when a location is selected from the dropdown menu.
  ///
  /// Returns a [PlaceLatLng] object containing the latitude and longitude
  /// coordinates of the chosen destination.
  final Function(PlaceLatLng) onLatLngSelected;

  /// Optional decoration configuration for the underlying [TextFormField].
  ///
  /// Allows you to customize the input fields visual appearance (borders,
  /// icons, labels) to match your application's design theme.
  final InputDecoration? inputDecoration;

  /// Optional typography style applied to the text entered into the search field.
  final TextStyle? textStyle;

  /// The placeholder hint text displayed inside the field when it is empty.
  ///
  /// Defaults to 'Search location'.
  final String hintText;

  /// An optional HTTP client used to execute the underlying network requests.
  ///
  /// For standard app development, leave this null. It is primarily used
  /// to inject a mock HTTP client during unit and widget testing, or to
  /// supply custom proxy client configurations.
  final http.Client? httpClient;

  /// Optional extra HTTP headers sent with every Places request.
  ///
  /// Needed when [apiKey] is restricted to an Android or iOS app in the
  /// Google Cloud Console. Google only accepts such a key over HTTP when the
  /// request identifies the app:
  ///
  /// * Android: `X-Android-Package` and `X-Android-Cert` (SHA-1 fingerprint)
  /// * iOS: `X-Ios-Bundle-Identifier`
  ///
  /// Leave null for keys restricted by API only.
  final Map<String, String>? requestHeaders;

  /// Which Places web service to call. Defaults to
  /// [PlacesApiVersion.legacy] so existing apps keep working.
  ///
  /// New Google Cloud projects cannot enable the legacy API and must use
  /// [PlacesApiVersion.v1]. A `REQUEST_DENIED` "You're calling a legacy API"
  /// error in the debug console means you need to switch.
  final PlacesApiVersion apiVersion;

  /// Limits suggestions to these place types, for example `['locality']`.
  ///
  /// Only used with [PlacesApiVersion.v1], where the default (null) returns
  /// every kind of place. The legacy API always searches regions only.
  final List<String>? includedPrimaryTypes;

  /// Limits suggestions to these countries, as two-letter region codes,
  /// for example `['ae']` or `['ae', 'om']`.
  ///
  /// Works with both API versions (the legacy API accepts up to 5).
  /// Null means worldwide.
  final List<String>? includedRegionCodes;

  /// Language of the suggestions, for example `'en'` or `'ar'`.
  ///
  /// Works with both API versions. Null lets Google decide.
  final String? languageCode;

  const GooglePlacesSearchField({
    super.key,
    required this.apiKey,
    required this.onLatLngSelected,
    this.hintText = 'Search location',
    this.inputDecoration,
    this.textStyle,
    this.httpClient,
    this.requestHeaders,
    this.apiVersion = PlacesApiVersion.legacy,
    this.includedPrimaryTypes,
    this.includedRegionCodes,
    this.languageCode,
  });

  @override
  State<GooglePlacesSearchField> createState() =>
      _GooglePlacesSearchFieldState();
}

class _GooglePlacesSearchFieldState extends State<GooglePlacesSearchField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();

  // Session Token Management
  final Uuid _uuid = const Uuid();
  String? _sessionToken;

  OverlayEntry? _overlayEntry;
  List<PlacePrediction> _suggestions = [];
  bool _isLoading = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _generateSessionToken();
        _showOverlay();
      } else {
        _removeOverlay();
      }
    });
  }

  bool get _isV1 => widget.apiVersion == PlacesApiVersion.v1;

  Future<http.Response> _get(Uri url, {Map<String, String>? headers}) {
    final all = {...?headers, ...?widget.requestHeaders};
    return widget.httpClient?.get(url, headers: all) ??
        http.get(url, headers: all);
  }

  Future<http.Response> _post(
    Uri url, {
    required Map<String, String> headers,
    required String body,
  }) {
    final all = {...headers, ...?widget.requestHeaders};
    return widget.httpClient?.post(url, headers: all, body: body) ??
        http.post(url, headers: all, body: body);
  }

  /// Reads Google's error text from a Places API (New) error response.
  String _v1Error(http.Response response) {
    try {
      final error = json.decode(response.body)['error'];
      return '${error['status']} ${error['message']}';
    } catch (_) {
      return 'HTTP ${response.statusCode}';
    }
  }

  /// Fetches autocomplete suggestions for [input].
  Future<List<PlacePrediction>> _fetchPredictions(String input) async {
    if (_isV1) {
      final response = await _post(
        Uri.https('places.googleapis.com', '/v1/places:autocomplete'),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': widget.apiKey,
        },
        body: json.encode({
          'input': input,
          if (_sessionToken != null) 'sessionToken': _sessionToken,
          if (widget.includedPrimaryTypes != null)
            'includedPrimaryTypes': widget.includedPrimaryTypes,
          if (widget.includedRegionCodes != null)
            'includedRegionCodes': widget.includedRegionCodes,
          if (widget.languageCode != null) 'languageCode': widget.languageCode,
        }),
      );
      if (response.statusCode != 200) {
        debugPrint('Places autocomplete failed: ${_v1Error(response)}');
        return [];
      }
      final suggestions =
          json.decode(response.body)['suggestions'] as List? ?? [];
      return [
        for (final s in suggestions)
          if (s['placePrediction'] != null)
            PlacePrediction.fromV1Json(
              s['placePrediction'] as Map<String, dynamic>,
            ),
      ];
    }

    final url =
        Uri.https('maps.googleapis.com', '/maps/api/place/autocomplete/json', {
          'input': input,
          'types': '(regions)',
          'key': widget.apiKey,
          if (_sessionToken != null) 'sessiontoken': _sessionToken!,
          if (widget.includedRegionCodes?.isNotEmpty ?? false)
            'components': widget.includedRegionCodes!
                .map((code) => 'country:$code')
                .join('|'),
          if (widget.languageCode != null) 'language': widget.languageCode!,
        });
    final response = await _get(url);
    if (response.statusCode != 200) return [];

    final data = json.decode(response.body);
    if (data['status'] == 'OK') {
      return (data['predictions'] as List)
          .map((p) => PlacePrediction.fromJson(p))
          .toList();
    }
    if (data['status'] != 'ZERO_RESULTS') {
      // e.g. REQUEST_DENIED when the key's restrictions reject the call
      debugPrint(
        'Places autocomplete failed: ${data['status']} '
        '${data['error_message'] ?? ''}',
      );
    }
    return [];
  }

  /// Fetches the coordinates of [placeId]. Returns null on failure.
  Future<PlaceLatLng?> _fetchLatLng(String placeId) async {
    if (_isV1) {
      final response = await _get(
        Uri.https('places.googleapis.com', '/v1/places/$placeId', {
          if (_sessionToken != null) 'sessionToken': _sessionToken!,
        }),
        headers: {
          'X-Goog-Api-Key': widget.apiKey,
          'X-Goog-FieldMask': 'location',
        },
      );
      if (response.statusCode != 200) {
        debugPrint('Place details failed: ${_v1Error(response)}');
        return null;
      }
      final location = json.decode(response.body)['location'];
      return PlaceLatLng(
        latitude: (location['latitude'] as num).toDouble(),
        longitude: (location['longitude'] as num).toDouble(),
      );
    }

    final url =
        Uri.https('maps.googleapis.com', '/maps/api/place/details/json', {
          'place_id': placeId,
          'fields': 'geometry',
          'key': widget.apiKey,
          if (_sessionToken != null) 'sessiontoken': _sessionToken!,
        });
    final response = await _get(url);
    if (response.statusCode != 200) return null;

    final data = json.decode(response.body);
    if (data['status'] != 'OK') {
      debugPrint('Place details failed: ${data['status']}');
      return null;
    }
    final location = data['result']['geometry']['location'];
    return PlaceLatLng(
      latitude: (location['lat'] as num).toDouble(),
      longitude: (location['lng'] as num).toDouble(),
    );
  }

  /// Initializes a new session token if one doesn't exist.
  void _generateSessionToken() {
    _sessionToken ??= _uuid.v4();
  }

  Future<void> _handlePlaceSelection(PlacePrediction prediction) async {
    _controller.text = prediction.primaryText;
    _removeOverlay();
    FocusScope.of(context).unfocus();

    // The SAME session token goes to the details request, which closes the
    // billing session.
    try {
      final coords = await _fetchLatLng(prediction.placeId);
      // The field may have been removed while the request was running.
      if (coords != null && mounted) widget.onLatLngSelected(coords);
    } catch (e) {
      debugPrint('Error fetching place details: $e');
    } finally {
      // CLEAR the token so the next search starts a fresh billing session
      _sessionToken = null;
    }
  }

  void _showOverlay() {
    if (_overlayEntry == null) {
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry!);
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _onTextChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () async {
      if (!mounted) return;

      if (value.isEmpty) {
        setState(() {
          _suggestions = [];
          _isLoading = false;
          _overlayEntry?.markNeedsBuild();
        });
        return;
      }

      setState(() => _isLoading = true);
      _generateSessionToken();

      try {
        _suggestions = await _fetchPredictions(value);
      } catch (e) {
        debugPrint('Error fetching predictions: $e');
        _suggestions = [];
      } finally {
        // The field may have been disposed while the request was running.
        if (mounted) {
          setState(() {
            _isLoading = false;
            _overlayEntry?.markNeedsBuild();
          });
        }
      }
    });
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    Size size = renderBox.size;

    return OverlayEntry(
      builder: (context) {
        final colors = _FieldColors.of(context);
        return Positioned(
          width: size.width,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: Offset(0.0, size.height + 5),
            child: Material(
              color: colors.background,
              elevation: 4.0,
              borderRadius: BorderRadius.circular(10),
              child: _isLoading
                  ? Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Center(
                        child: CircularProgressIndicator(color: colors.text),
                      ),
                    )
                  : _suggestions.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Text(
                        "No results found",
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.secondaryText,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shrinkWrap: true,
                      itemCount: _suggestions.length,
                      itemBuilder: (context, index) {
                        final prediction = _suggestions[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.all(0),
                          title: Text(
                            prediction.primaryText,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: colors.text,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          subtitle: Text(
                            prediction.secondaryText,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: colors.secondaryText,
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                          onTap: () => _handlePlaceSelection(prediction),
                        );
                      },
                    ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _removeOverlay();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _FieldColors.of(context);

    return CompositedTransformTarget(
      link: _layerLink,
      child: TextFormField(
        controller: _controller,
        focusNode: _focusNode,
        onChanged: _onTextChanged,
        style:
            widget.textStyle ??
            Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.text,
              fontWeight: FontWeight.w500,
            ),
        decoration:
            widget.inputDecoration ??
            InputDecoration(
              fillColor: colors.background,
              filled: true,
              hintText: widget.hintText,
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.hint,
                fontWeight: FontWeight.w500,
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
      ),
    );
  }
}

/// Default colors of the field and its suggestions list.
///
/// Light themes keep the original white field with black text. Dark themes
/// follow the app's [ColorScheme] so the field no longer shows up as a
/// white box.
class _FieldColors {
  const _FieldColors({
    required this.background,
    required this.text,
    required this.secondaryText,
    required this.hint,
  });

  final Color background;
  final Color text;
  final Color secondaryText;
  final Color hint;

  factory _FieldColors.of(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.brightness == Brightness.dark) {
      final cs = theme.colorScheme;
      return _FieldColors(
        background: cs.surface,
        text: cs.onSurface,
        secondaryText: cs.onSurfaceVariant,
        hint: cs.onSurfaceVariant,
      );
    }
    return const _FieldColors(
      background: Colors.white,
      text: Colors.black,
      secondaryText: Color(0XFF8A8486),
      hint: Color(0XFF605F65),
    );
  }
}

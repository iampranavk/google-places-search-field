import 'package:material_ui/material_ui.dart';
import 'package:google_places_search_field/google_places_search_field.dart';
import 'package:google_places_search_field/models/place_latlng.dart';

void main() {
  runApp(const MyApp());
}

/// The three looks the example can show.
enum DemoStyle { standard, custom, rows }

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness brightness) => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF00838F),
        brightness: brightness,
      ),
    );

    return MaterialApp(
      title: 'Google Places Search Example',
      debugShowCheckedModeBanner: false, // clean screenshots
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: _themeMode,
      home: GooglePlacesSearchExampleScreen(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: () => setState(() {
          _themeMode = _themeMode == ThemeMode.dark
              ? ThemeMode.light
              : ThemeMode.dark;
        }),
      ),
    );
  }
}

class GooglePlacesSearchExampleScreen extends StatefulWidget {
  const GooglePlacesSearchExampleScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<GooglePlacesSearchExampleScreen> createState() =>
      _GooglePlacesSearchExampleScreenState();
}

class _GooglePlacesSearchExampleScreenState
    extends State<GooglePlacesSearchExampleScreen> {
  PlaceLatLng? _selectedLocation;
  DemoStyle _style = DemoStyle.standard;

  // Replace with your Google API key.
  final String _googleApiKey = 'GOOGLE_API_KEY';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: cs.primaryContainer,
        foregroundColor: cs.onPrimaryContainer,
        title: const Text('Search Field'),
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'Light mode' : 'Dark mode',
            icon: Icon(
              widget.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<DemoStyle>(
                segments: const [
                  ButtonSegment(
                    value: DemoStyle.standard,
                    label: Text('Default'),
                  ),
                  ButtonSegment(value: DemoStyle.custom, label: Text('Style')),
                  ButtonSegment(value: DemoStyle.rows, label: Text('Rows')),
                ],
                selected: {_style},
                onSelectionChanged: (s) => setState(() => _style = s.first),
              ),
              const SizedBox(height: 24),
              GooglePlacesSearchField(
                // A new key per style resets the field when switching.
                key: ValueKey(_style),
                apiKey: _googleApiKey,
                apiVersion: PlacesApiVersion.v1,
                hintText: 'Search places',
                onLatLngSelected: (PlaceLatLng coords) {
                  setState(() => _selectedLocation = coords);
                },
                suggestionsStyle: switch (_style) {
                  DemoStyle.standard => null,
                  // Colors come from the theme, so the custom look works in
                  // light and dark mode.
                  DemoStyle.custom || DemoStyle.rows => SuggestionsStyle(
                    backgroundColor: cs.primaryContainer,
                    hoverColor: cs.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    elevation: 8,
                    gap: 8,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    titleStyle: text.bodyLarge?.copyWith(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                    subtitleStyle: text.bodySmall?.copyWith(
                      color: cs.onPrimaryContainer.withValues(alpha: 0.7),
                    ),
                  ),
                },
                suggestionBuilder: _style == DemoStyle.rows
                    ? (context, prediction) => ListTile(
                        leading: CircleAvatar(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          child: const Icon(Icons.place_outlined, size: 20),
                        ),
                        title: Text(
                          prediction.primaryText,
                          style: text.bodyLarge?.copyWith(
                            color: cs.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          prediction.secondaryText,
                          style: text.bodySmall?.copyWith(
                            color: cs.onPrimaryContainer.withValues(alpha: 0.7),
                          ),
                        ),
                      )
                    : null,
                loadingBuilder: _style == DemoStyle.standard
                    ? null
                    : (context) => const LinearProgressIndicator(),
                noResultsBuilder: _style == DemoStyle.standard
                    ? null
                    : (context) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Nothing found',
                          style: text.bodyMedium?.copyWith(
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 32),
              if (_selectedLocation != null)
                Card(
                  // Theme colors, so the card is readable in dark mode too.
                  color: cs.surfaceContainerHigh,
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selected coordinates',
                          style: text.titleSmall?.copyWith(
                            color: cs.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Latitude: ${_selectedLocation!.latitude.toStringAsFixed(6)}',
                          style: text.bodyMedium?.copyWith(color: cs.onSurface),
                        ),
                        Text(
                          'Longitude: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                          style: text.bodyMedium?.copyWith(color: cs.onSurface),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

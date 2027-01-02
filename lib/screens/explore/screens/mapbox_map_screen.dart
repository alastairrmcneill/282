import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/helpers/helpers.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/explore/screens/map_shimmer_loader.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/explore/widgets/widgets.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class MapboxMapScreen extends StatefulWidget {
  final FocusNode searchFocusNode;
  const MapboxMapScreen({super.key, required this.searchFocusNode});

  @override
  State<MapboxMapScreen> createState() => _MapboxMapScreenState();
}

class _MapboxMapScreenState extends State<MapboxMapScreen> {
  static const String _lightStyleUri = "mapbox://styles/alastairm94/cmrery5gw002e01sc228mf3ca";
  static const String _darkStyleUri = "mapbox://styles/alastairm94/cmresimnz003h01qwddir1nnh";

  bool loading = true;
  bool _mapInitialized = false;
  late MapboxMap _mapboxMap;
  Brightness? _lastBrightness;
  Map<int, PointAnnotation?> allAnnotations = {};
  PointAnnotation? selectedAnnotation;
  late PointAnnotationManager _annotationManager;
  List<int> _lastFilteredIds = [];
  bool _isHandlingTap = false;
  final CameraBoundsOptions cameraBounds = CameraBoundsOptions(
    bounds: CoordinateBounds(
      southwest: Point(
        coordinates: Position(-10, 53),
      ),
      northeast: Point(
        coordinates: Position(0, 62),
      ),
      infiniteBounds: false,
    ),
    minZoom: 4,
    maxZoom: 14,
  );
  bool showTerrain = false;
  String? _lastMapStyle;

  CameraViewportState startingCamera = CameraViewportState(
    center: Point(coordinates: Position(-4.559, 57.334)),
    zoom: 6.15,
  );

  MunroMarkerIcons? markerIcons;

  String _activeStyleUri(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? _darkStyleUri : _lightStyleUri;
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (_lastBrightness != null && _lastBrightness != brightness && _mapInitialized) {
      final uri = brightness == Brightness.dark ? _darkStyleUri : _lightStyleUri;
      _mapboxMap.loadStyleURI(uri);
    }
    _lastBrightness = brightness;
  }

  void loadData() async {
    markerIcons = await MunroMarkerIcons.load();
    if (mounted) setState(() => loading = false);
  }

  void _onMapCreated(MapboxMap mapboxMap, MunroState munroState, MunroCompletionState munroCompletionState) async {
    try {
      final mapStyle = context.read<SettingsState>().mapStyleSetting;
      _mapboxMap = mapboxMap;
      mapboxMap.addInteraction(
        TapInteraction.onMap((mapContext) {
          widget.searchFocusNode.unfocus();
          handleMapTap(
            mapContext.touchPosition,
            munroState,
            munroCompletionState,
          );
        }),
      );
      await mapboxMap.compass.updateSettings(CompassSettings(enabled: false));
      await mapboxMap.scaleBar.updateSettings(ScaleBarSettings(enabled: false));
      await mapboxMap.gestures.updateSettings(
        GesturesSettings(rotateEnabled: false, pitchEnabled: false),
      );
      _mapboxMap.setBounds(cameraBounds);
      await _addMunroSymbols(
        munroState: munroState,
        completedMunros: munroCompletionState.munroCompletions,
        mapStyle: mapStyle,
      );
      _lastFilteredIds = munroState.filteredMunroList.map((m) => m.id).toList();
      _lastMapStyle = mapStyle;
      _mapInitialized = true;
    } catch (error, stackTrace) {
      if (mounted) {
        context.read<Logger>().error(
          'Failed to finish setting up the explore map',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  Future<void> _addMunroSymbols({
    required MunroState munroState,
    required List<MunroCompletion> completedMunros,
    required String mapStyle,
  }) async {
    final List<Munro> munros = munroState.filteredMunroList;
    final icons = markerIcons;

    if (icons == null) {
      return;
    }

    _annotationManager = await _mapboxMap.annotations.createPointAnnotationManager();

    List<PointAnnotationOptions> pointAnnotationOptions = [];

    for (var munro in munros) {
      final summited = completedMunros.any((element) => element.munroId == munro.id);
      final selected = munroState.selectedMunroId == munro.id;
      final icon = selected
          ? icons.selectedFor(munro.area, mapStyle)
          : summited
          ? icons.completedFor(munro.area, mapStyle)
          : icons.uncompletedFor(mapStyle);

      pointAnnotationOptions.add(
        PointAnnotationOptions(
          geometry: Point(coordinates: Position(munro.lng, munro.lat)),
          image: icon,
          iconSize: selected ? 0.9 : 0.8,
          iconAnchor: IconAnchor.BOTTOM,
        ),
      );
    }

    var annotations = await _annotationManager.createMulti(pointAnnotationOptions);

    for (var i = 0; i < annotations.length; i++) {
      allAnnotations[munros[i].id] = annotations[i];
    }
    selectedAnnotation = allAnnotations[munroState.selectedMunroId];
  }

  Future<void> _refreshAnnotations(
    MunroState munroState,
    MunroCompletionState munroCompletionState,
    String mapStyle,
  ) async {
    final icons = markerIcons;
    if (icons == null) return;

    await _annotationManager.deleteAll();
    allAnnotations.clear();
    selectedAnnotation = null;
    munroState.setSelectedMunroId = null;

    final munros = munroState.filteredMunroList;
    if (munros.isEmpty) return;

    List<PointAnnotationOptions> options = [];
    for (var munro in munros) {
      final summited = munroCompletionState.munroCompletions.any((e) => e.munroId == munro.id);
      options.add(
        PointAnnotationOptions(
          geometry: Point(coordinates: Position(munro.lng, munro.lat)),
          image: summited ? icons.completedFor(munro.area, mapStyle) : icons.uncompletedFor(mapStyle),
          iconSize: 0.8,
          iconAnchor: IconAnchor.BOTTOM,
        ),
      );
    }

    var annotations = await _annotationManager.createMulti(options);
    for (var i = 0; i < annotations.length; i++) {
      allAnnotations[munros[i].id] = annotations[i];
    }
  }

  void handleMapTap(
    ScreenCoordinate tapScreenPoint,
    MunroState munroState,
    MunroCompletionState munroCompletionState,
  ) async {
    if (_isHandlingTap) return;
    _isHandlingTap = true;
    try {
      final mapStyle = context.read<SettingsState>().mapStyleSetting;
      final haptics = context.read<AppHaptics>();
      const double threshold = 40.0;

      int? closestMunroId;
      PointAnnotation? closestAnnotation;
      double minDist = double.infinity;

      for (final entry in allAnnotations.entries) {
        final int munroId = entry.key;
        final PointAnnotation? annotation = entry.value;

        if (annotation == null) continue;

        final geoCoord = annotation.geometry;

        final screen = await _mapboxMap.pixelForCoordinate(geoCoord);

        final dx = screen.x - tapScreenPoint.x;
        final dy = screen.y - tapScreenPoint.y;
        final dist = sqrt(dx * dx + dy * dy);

        if (dist < threshold && dist < minDist) {
          minDist = dist;
          closestMunroId = munroId;
          closestAnnotation = annotation;
        }
      }

      if (closestAnnotation != null) haptics.selection();
      final previouslySelectedMunroId = munroState.selectedMunroId;
      await deselectAnnotation(munroState, munroCompletionState.munroCompletions, mapStyle);
      // Don't re-select if the user tapped the already-selected munro — just leave it deselected.
      if (closestAnnotation != null && closestMunroId != null && closestMunroId != previouslySelectedMunroId) {
        munroState.setSelectedMunroId = closestMunroId;
        await selectAnnotation(closestMunroId, closestAnnotation);
      }
    } finally {
      _isHandlingTap = false;
    }
  }

  void _onMunroSwiped(int munroId) async {
    final munroState = context.read<MunroState>();
    final munroCompletionState = context.read<MunroCompletionState>();
    final settingsState = context.read<SettingsState>();
    munroState.setSelectedMunroId = munroId;
    context.read<Analytics>().track(
      AnalyticsEvent.munroCarouselSwiped,
      props: {
        AnalyticsProp.munroId: munroId,
      },
    );

    // The loop already running picks up the latest selection
    if (_isHandlingTap || !_mapInitialized) return;
    _isHandlingTap = true;
    try {
      int? shownMunroId;
      while (mounted && munroState.selectedMunroId != null && munroState.selectedMunroId != shownMunroId) {
        final targetId = shownMunroId = munroState.selectedMunroId!;
        await deselectAnnotation(
          munroState,
          munroCompletionState.munroCompletions,
          settingsState.mapStyleSetting,
          clearSelection: false,
        );
        final annotation = allAnnotations[targetId];
        if (annotation != null && mounted) await selectAnnotation(targetId, annotation);
      }
    } finally {
      _isHandlingTap = false;
    }
  }

  Future<void> deselectAnnotation(
    MunroState munroState,
    List<MunroCompletion> munroCompletions,
    String mapStyle, {
    bool clearSelection = true,
  }) async {
    final annotationToDelete = selectedAnnotation;
    final previousMunroId = allAnnotations.entries.where((e) => e.value?.id == annotationToDelete?.id).firstOrNull?.key;

    if (annotationToDelete == null || previousMunroId == null) {
      if (clearSelection) munroState.setSelectedMunroId = null;
      return;
    }

    // Clear state eagerly before any awaits so concurrent operations (e.g. _refreshAnnotations)
    // see clean state and can't leave selectedAnnotation/selectedMunroId inconsistent.
    selectedAnnotation = null;
    if (clearSelection) munroState.setSelectedMunroId = null;

    final icons = markerIcons;
    if (icons == null) return;

    final Munro munro = munroState.munroList.firstWhere(
      (munro) => munro.id == previousMunroId,
      orElse: () => Munro.empty,
    );
    final bool summited = munroCompletions.any((element) => element.munroId == previousMunroId);
    final PointAnnotationOptions oldAnnotationOptions = PointAnnotationOptions(
      geometry: annotationToDelete.geometry,
      image: summited ? icons.completedFor(munro.area, mapStyle) : icons.uncompletedFor(mapStyle),
      iconSize: 0.8,
      iconAnchor: IconAnchor.BOTTOM,
    );

    try {
      await _annotationManager.delete(annotationToDelete);
    } on PlatformException {
      // Annotation may already be gone (e.g. cleared by a concurrent refresh).
    }

    // If a concurrent refresh already cleared and repopulated allAnnotations, skip recreating.
    if (allAnnotations.containsKey(previousMunroId)) {
      try {
        final oldAnnotation = await _annotationManager.create(oldAnnotationOptions);
        allAnnotations[previousMunroId] = oldAnnotation;
      } on PlatformException {
        // Map state changed concurrently.
      }
    }
  }

  Future<void> selectAnnotation(int munroId, PointAnnotation tappedAnnotation) async {
    final icons = markerIcons;
    if (icons == null) return;

    final munroState = context.read<MunroState>();
    final mapStyle = context.read<SettingsState>().mapStyleSetting;
    final Munro munro = munroState.munroList.firstWhere(
      (munro) => munro.id == munroId,
      orElse: () => Munro.empty,
    );
    final PointAnnotationOptions newAnnotationOptions = PointAnnotationOptions(
      geometry: tappedAnnotation.geometry,
      image: icons.selectedFor(munro.area, mapStyle),
      iconSize: 0.9,
      iconAnchor: IconAnchor.BOTTOM,
    );

    // Delete the tapped annotation.
    try {
      await _annotationManager.delete(tappedAnnotation);
    } on PlatformException {
      // Annotation may already be gone (e.g. cleared by a concurrent refresh).
    }

    final currentSlot = allAnnotations[munroId];
    if (currentSlot != null && currentSlot.id != tappedAnnotation.id) {
      try {
        await _annotationManager.delete(currentSlot);
      } on PlatformException {}
    }

    var newAnnotation = await _annotationManager.create(newAnnotationOptions);
    allAnnotations[munroId] = newAnnotation;
    selectedAnnotation = newAnnotation;

    await _mapboxMap.flyTo(
      CameraOptions(center: tappedAnnotation.geometry),
      MapAnimationOptions(duration: 1000),
    );
  }

  @override
  Widget build(BuildContext context) {
    final munroState = context.watch<MunroState>();
    final munroCompletionState = context.read<MunroCompletionState>();
    final mapStyle = context.watch<SettingsState>().mapStyleSetting;

    if (_mapInitialized) {
      final currentIds = munroState.filteredMunroList.map((m) => m.id).toList();
      final mapStyleChanged = _lastMapStyle != null && _lastMapStyle != mapStyle;
      if (!listEquals(currentIds, _lastFilteredIds) || mapStyleChanged) {
        _lastFilteredIds = currentIds;
        _lastMapStyle = mapStyle;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _refreshAnnotations(munroState, munroCompletionState, mapStyle);
        });
      }
    }

    return Scaffold(
      body: loading
          ? MapShimmerLoader()
          : LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth == 0 || constraints.maxHeight == 0) {
                  return const SizedBox.shrink();
                }

                return Stack(
                  children: [
                    HideWhenCovered(
                      child: MapWidget(
                        onMapLoadErrorListener: (data) =>
                            trackMapLoadFailure(context, AnalyticsSurface.exploreMap, data),
                        key: const ValueKey("mapWidget"),
                        onMapCreated: (MapboxMap mapboxMap) => _onMapCreated(
                          mapboxMap,
                          munroState,
                          munroCompletionState,
                        ),
                        styleUri: _activeStyleUri(context),
                        viewport: startingCamera,
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedMunroSummaryTile(
                        munroId: munroState.selectedMunroId,
                        onMunroChanged: _onMunroSwiped,
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

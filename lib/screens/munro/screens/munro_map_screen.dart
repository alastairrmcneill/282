import 'package:material_ui/material_ui.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/helpers/helpers.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class MunroMapScreenArgs {
  final Munro munro;
  MunroMapScreenArgs({required this.munro});
}

class MunroMapScreen extends StatefulWidget {
  final Munro munro;
  const MunroMapScreen({super.key, required this.munro});

  static const String route = '/munro/map';

  @override
  State<MunroMapScreen> createState() => _MunroMapScreenState();
}

class _MunroMapScreenState extends State<MunroMapScreen> {
  static const String _lightStyleUri = "mapbox://styles/alastairm94/cmrery5gw002e01sc228mf3ca";
  static const String _darkStyleUri = "mapbox://styles/alastairm94/cmresimnz003h01qwddir1nnh";

  MapboxMap? _mapboxMap;
  Brightness? _lastBrightness;

  String _activeStyleUri(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? _darkStyleUri : _lightStyleUri;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (_lastBrightness != null && _lastBrightness != brightness) {
      _mapboxMap?.loadStyleURI(brightness == Brightness.dark ? _darkStyleUri : _lightStyleUri);
    }
    _lastBrightness = brightness;
  }

  Future<void> _onMapCreated(MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;

    final mapStyle = context.read<SettingsState>().mapStyleSetting;
    final iconPath = mapStyle == MapStyleOption.classic
        ? 'assets/munro-icons-svg/mono-selected.svg'
        : 'assets/munro-icons-svg/selected-${munroAreaSlug(widget.munro.area)}.svg';
    final icon = await loadSvgMarker(iconPath);
    final annotationManager = await mapboxMap.annotations.createPointAnnotationManager();
    await annotationManager.create(
      PointAnnotationOptions(
        geometry: Point(coordinates: Position(widget.munro.lng, widget.munro.lat)),
        image: icon,
        iconSize: 0.9,
        iconAnchor: IconAnchor.BOTTOM,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 16 + 40,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: SliverAppBarButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(PhosphorIconsRegular.caretLeft),
          ),
        ),
      ),
      body: MapWidget(
        onMapLoadErrorListener: (data) => trackMapLoadFailure(context, AnalyticsSurface.munroFullMap, data),
        key: const ValueKey("munroMapScreen"),
        styleUri: _activeStyleUri(context),
        viewport: CameraViewportState(
          center: Point(coordinates: Position(widget.munro.lng, widget.munro.lat)),
          zoom: 7.5,
        ),
        onMapCreated: _onMapCreated,
      ),
    );
  }
}

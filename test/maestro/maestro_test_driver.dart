import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';
import 'package:two_eight_two/maestro/widgets/widgets.dart';

import 'maestro_screen_node.dart';

/// Runs the Maestro harness inside `flutter test`, so scenarios and flows can be checked without a device.
class MaestroTestDriver {
  MaestroTestDriver(this.tester);

  final WidgetTester tester;

  /// Flutter errors (overflows, exceptions) and logged errors caught since the app was launched.
  final List<String> errors = [];

  MaestroErrorReporter _reporter = MaestroErrorReporter();
  _PreparedScenarioLoader? _loader;
  FlutterExceptionHandler? _previousOnError;
  SemanticsHandle? _semantics;
  bool _appShown = false;

  static Future<void> setUpAll() async {
    await _loadFonts();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform_views, (call) {
      // Never finishing creation keeps the Mapbox view inert, as if still loading.
      if (call.method == 'create') return Completer<Object?>().future;
      return Future.value(null);
    });
  }

  static Future<void> _loadFonts() async {
    Future<void> load(String family, List<Future<ByteData>> fonts) async {
      final loader = FontLoader(family);
      fonts.forEach(loader.addFont);
      await loader.load();
    }

    // The theme asks for Inter, which isn't bundled, so phones render the
    // system font instead: Roboto (from the Flutter SDK's cache) on Android.
    final materialFonts = File(Platform.resolvedExecutable).parent.parent.parent.uri.resolve('material_fonts/');
    Future<ByteData> roboto(String weight) async =>
        ByteData.sublistView(await File.fromUri(materialFonts.resolve('Roboto-$weight.ttf')).readAsBytes());
    final systemFont = ['Light', 'Regular', 'Medium', 'Bold'].map(roboto).toList();

    await load('Inter', systemFont);
    await load('Roboto', systemFont);
    await load('NotoSans', [
      for (final weight in ['Light', 'Regular', 'SemiBold', 'Bold'])
        rootBundle.load('assets/fonts/NotoSans/NotoSans-$weight.ttf'),
    ]);
    await load('Montserrat', [rootBundle.load('assets/fonts/Montserrat-VariableFont_wght.ttf')]);
  }

  /// Opens [scenario] straight away, skipping the picker.
  Future<LoadedScenario> start(MaestroScenario scenario, {Size size = const Size(360, 740)}) async {
    await _resetDevice(size);
    final loaded = await tester.runAsync(() => ScenarioLoader(rootBundle).load(scenario));
    _reporter.reportLoggedErrors = loaded!.setup.reportLoggedErrors;
    await tester.pumpWidget(
      MaestroErrorOverlay(
        reporter: _reporter,
        child: MaestroScenarioApp(loaded: loaded, reporter: _reporter),
      ),
    );
    _appShown = true;
    await wait(const Duration(seconds: 3));
    return loaded;
  }

  /// Starts the app the way Maestro's `launchApp` with `clearState` does: fresh storage, scenario picker first.
  Future<void> launchHarness({Size size = const Size(390, 844)}) async {
    await _resetDevice(size);
    _loader = _PreparedScenarioLoader();
    await tester.pumpWidget(MaestroHarnessApp(reporter: _reporter, loader: _loader));
    _appShown = true;
    await wait(const Duration(milliseconds: 500));
  }

  /// Loading a scenario reads assets on a background isolate, which can't finish under the test's fake
  /// clock, so the picker's choice is loaded for real just before it's tapped.
  Future<void> prepareScenario(String key) async {
    final scenario = MaestroScenario.values.firstWhere(
      (scenario) => scenario.key == key,
      orElse: () => throw ArgumentError('No scenario with key "$key"'),
    );
    _loader!.prepared = await tester.runAsync(() => ScenarioLoader(rootBundle).load(scenario));
  }

  Future<void> _resetDevice(Size size) async {
    await _closeApp();
    errors.clear();
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    PackageInfo.setMockInitialValues(
      appName: '282',
      packageName: 'com.alastairrmcneill.TwoEightTwo.dev',
      version: '2.1.0',
      buildNumber: '100',
      buildSignature: '',
    );
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;

    _reporter = MaestroErrorReporter();
    _reporter.addListener(() {
      for (final error in _reporter.errors) {
        if (!errors.contains(error)) errors.add(error);
      }
    });

    _semantics ??= tester.ensureSemantics();
    _previousOnError ??= FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.library == 'image resource service') return;
      errors.add(details.toString());
    };
  }

  Future<void> _closeApp() async {
    if (!_appShown) return;
    // Let pending fake-backend calls and dialog delays settle before the app goes away.
    await wait(const Duration(seconds: 3));
    await tester.pumpWidget(const SizedBox.shrink());
    await wait(const Duration(seconds: 1));
    _appShown = false;
  }

  Future<void> finish() async {
    await _closeApp();
    if (_previousOnError != null) FlutterError.onError = _previousOnError;
    _semantics?.dispose();
    tester.view.reset();
  }

  Future<void> wait([Duration duration = const Duration(milliseconds: 1500)]) async {
    const step = Duration(milliseconds: 100);
    for (var elapsed = Duration.zero; elapsed < duration; elapsed += step) {
      await tester.pump(step);
    }
  }

  Size get screenSize => tester.view.physicalSize / tester.view.devicePixelRatio;

  /// The accessibility nodes a UI test sees on screen, in hierarchy order.
  List<MaestroScreenNode> screenNodes() {
    final screen = Offset.zero & screenSize;
    final root = tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
    final nodes = <MaestroScreenNode>[];

    void visit(SemanticsNode node, Matrix4 transform, List<int> ancestorIds) {
      final nodeTransform = transform.clone();
      if (node.transform != null) nodeTransform.multiply(node.transform!);
      final rect = MatrixUtils.transformRect(nodeTransform, node.rect);
      final data = node.getSemanticsData();
      if (rect.overlaps(screen) && !node.isMergedIntoParent && !data.flagsCollection.isHidden) {
        nodes.add(
          MaestroScreenNode(
            id: node.id,
            ancestorIds: ancestorIds,
            bounds: rect,
            rect: rect.intersect(screen),
            data: data,
          ),
        );
      }
      final childAncestorIds = [...ancestorIds, node.id];
      node.visitChildren((child) {
        visit(child, nodeTransform, childAncestorIds);
        return true;
      });
    }

    final ratio = tester.view.devicePixelRatio;
    if (root != null) visit(root, Matrix4.diagonal3Values(1 / ratio, 1 / ratio, 1), const []);
    return nodes;
  }

  Finder text(Pattern pattern) {
    if (pattern is String) return find.text(pattern, findRichText: true);
    return find.byWidgetPredicate((widget) {
      if (widget is RichText) return pattern.allMatches(widget.text.toPlainText()).isNotEmpty;
      if (widget is EditableText) return pattern.allMatches(widget.controller.text).isNotEmpty;
      return false;
    });
  }

  Future<void> tap(Finder finder, {Duration settle = const Duration(milliseconds: 1500)}) async {
    final onScreen = finder.hitTestable();
    final target = onScreen.evaluate().isNotEmpty ? onScreen : finder;
    expect(target, findsWidgets, reason: 'Nothing to tap for $finder\nOn screen: ${screenNodes().join(' | ')}');
    if (target == finder) await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(target.first, warnIfMissed: false);
    await wait(settle);
  }

  Future<void> tapText(Pattern pattern, {Duration settle = const Duration(milliseconds: 1500)}) =>
      tap(text(pattern), settle: settle);

  Future<void> enterText(Finder field, String value) async {
    await tester.ensureVisible(field.first);
    await tester.enterText(field.first, value);
    await wait(const Duration(milliseconds: 500));
  }

  Future<void> back() async {
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);
    await navigator.maybePop();
    await wait();
  }

  Future<void> scroll(Finder scrollable, {double dy = -600, int times = 1}) async {
    for (var i = 0; i < times; i++) {
      await tester.drag(scrollable.first, Offset(0, dy), warnIfMissed: false);
      await wait(const Duration(milliseconds: 800));
    }
  }

  void dumpSemantics(String label) {
    // ignore: avoid_print
    print('=== $label: ${screenNodes().join(' | ')}');
  }
}

class _PreparedScenarioLoader implements ScenarioLoader {
  LoadedScenario? prepared;

  @override
  Future<LoadedScenario> load(MaestroScenario scenario) {
    final loaded = prepared;
    if (loaded == null || loaded.scenario != scenario) {
      throw StateError('Scenario "${scenario.key}" was tapped without being prepared');
    }
    return SynchronousFuture(loaded);
  }
}

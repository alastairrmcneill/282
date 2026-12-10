import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yaml/yaml.dart';

import 'maestro_screen_node.dart';
import 'maestro_selector.dart';
import 'maestro_test_driver.dart';

/// Interprets the Maestro commands the flows in `.maestro/` use against the app running in `flutter test`.
///
/// It's a dry run, not a replacement for Maestro: it checks every selector resolves to exactly one element
/// on both platforms and that the flows step through the app without errors, so a broken flow shows up
/// in `flutter test` instead of on a device. Overflows are reported separately as text renders in a test
/// font there, which measures differently to a phone's.
class MaestroFlowRunner {
  MaestroFlowRunner(this.driver);

  final MaestroTestDriver driver;

  /// RenderFlex overflows seen along the way, with the command that was running.
  final List<String> overflows = [];

  WidgetTester get _tester => driver.tester;

  static const _lookupTimeout = Duration(seconds: 7);
  static const _settle = Duration(milliseconds: 1200);

  Future<void> runFile(String path, {Map<String, String> env = const {}}) async {
    final file = File(path);
    final documents = loadYamlDocuments(file.readAsStringSync(), sourceUrl: file.uri);
    if (documents.length != 2) throw FormatException('$path needs a config section and a command list');

    final config = documents.first.contents.value;
    if (config is! YamlMap || config['appId'] == null) throw FormatException('$path has no appId');
    final defaults = config['env'] as YamlMap? ?? YamlMap();
    final flowEnv = {for (final entry in defaults.entries) '${entry.key}': '${entry.value}', ...env};

    await _runCommands(documents.last.contents as YamlList, flowEnv, file.parent);
  }

  Future<void> _runCommands(YamlList commands, Map<String, String> env, Directory directory) async {
    for (final node in commands.nodes) {
      final location = '${node.span.sourceUrl?.pathSegments.last}:${node.span.start.line + 1}';
      final command = node.value;
      final name = command is YamlMap ? command.keys.single as String : command as String;
      final args = command is YamlMap ? command.values.single : null;
      // ignore: avoid_print
      print('[dry run] $location $name ${args is String ? args : ''}');

      final errorsBefore = driver.errors.length;
      try {
        await _run(name, args, env, directory);
      } catch (error) {
        final described = driver.screenNodes().where((node) => node.identifier.isNotEmpty || node.iosTexts.isNotEmpty);
        throw TestFailure('$location `$name` failed: $error\nOn screen:\n  ${described.join('\n  ')}');
      }
      _checkErrors(location, name, driver.errors.skip(errorsBefore));
    }
  }

  void _checkErrors(String location, String command, Iterable<String> newErrors) {
    for (final error in newErrors) {
      if (error.contains('A RenderFlex overflowed')) {
        final lines = error.split('\n').where((line) => line.contains('overflowed by') || line.contains('file:///'));
        overflows.add('$location `$command`: ${lines.take(2).map((line) => line.trim()).join(' ')}');
      } else {
        throw TestFailure('$location `$command` caused an error:\n$error');
      }
    }
  }

  Future<void> _run(String name, Object? args, Map<String, String> env, Directory directory) async {
    String substitute(String value) =>
        value.replaceAllMapped(RegExp(r'\$\{(\w+)\}'), (match) => env[match[1]] ?? match[0]!);
    MaestroSelector selector(Object? yaml) => MaestroSelector.parse(yaml, substitute);

    switch (name) {
      case 'launchApp':
        await driver.launchHarness(size: _deviceSize);
      case 'tapOn' when args is YamlMap && args['point'] != null:
        await _tester.tapAt(_point('${args['point']}'));
        await driver.wait(_settle);
      case 'tapOn':
        await _tapOn(selector(args), optional: _flag(args, 'optional'));
      case 'longPressOn':
        final node = await _waitFor(selector(args));
        await _tester.longPressAt(node!.rect.center);
        await driver.wait(_settle);
      case 'assertVisible':
        await _waitFor(selector(args));
      case 'assertNotVisible':
        await _waitUntilGone(selector(args));
      case 'extendedWaitUntil':
        final map = args as YamlMap;
        final timeout = Duration(milliseconds: int.parse('${map['timeout'] ?? 10000}'));
        if (map['visible'] != null) await _waitFor(selector(map['visible']), timeout: timeout);
        if (map['notVisible'] != null) await _waitUntilGone(selector(map['notVisible']), timeout: timeout);
      case 'inputText':
        await _inputText(substitute('$args'));
      case 'eraseText':
        await _eraseText(args == null ? 50 : int.parse('$args'));
      case 'hideKeyboard':
        FocusManager.instance.primaryFocus?.unfocus();
        await driver.wait(const Duration(milliseconds: 500));
      case 'pressKey':
        await _pressKey('$args');
      case 'scroll':
        await _swipe(_Direction.up);
      case 'scrollUntilVisible':
        await _scrollUntilVisible(args as YamlMap, selector);
      case 'swipe':
        await _swipeCommand(args as YamlMap, selector);
      case 'waitForAnimationToEnd':
        await driver.wait(const Duration(seconds: 2));
      case 'takeScreenshot':
        break;
      case 'runFlow':
        await _runFlow(args, env, directory, selector);
      case 'back':
        throw UnsupportedError('`back` only works on Android: tap the screen\'s own Back button instead');
      default:
        throw UnsupportedError('The dry run doesn\'t support `$name`');
    }
  }

  static const _deviceSize = Size(390, 844);

  bool _flag(Object? args, String key) => args is YamlMap && args[key] == true;

  /// A point given as "x%, y%" of the screen, or in pixels as "x, y".
  Offset _point(String point) {
    final parts = point.split(',').map((part) => part.trim()).toList();
    double coordinate(String part, double extent) =>
        part.endsWith('%') ? extent * double.parse(part.substring(0, part.length - 1)) / 100 : double.parse(part);
    return Offset(coordinate(parts[0], driver.screenSize.width), coordinate(parts[1], driver.screenSize.height));
  }

  MaestroScreenNode? _find(MaestroSelector selector) => selector.find(driver.screenNodes());

  Future<MaestroScreenNode?> _waitFor(
    MaestroSelector selector, {
    bool optional = false,
    Duration timeout = _lookupTimeout,
  }) async {
    for (var waited = Duration.zero; waited < timeout; waited += const Duration(milliseconds: 200)) {
      final node = _find(selector);
      if (node != null) return node;
      await driver.wait(const Duration(milliseconds: 200));
    }
    if (optional) return null;
    throw StateError('No element matches $selector');
  }

  Future<void> _waitUntilGone(MaestroSelector selector, {Duration timeout = _lookupTimeout}) async {
    for (var waited = Duration.zero; waited < timeout; waited += const Duration(milliseconds: 200)) {
      if (_find(selector) == null) return;
      await driver.wait(const Duration(milliseconds: 200));
    }
    throw StateError('$selector is still visible: ${_find(selector)}');
  }

  Future<void> _tapOn(MaestroSelector selector, {required bool optional}) async {
    final scenario = RegExp(r'^scenario_(\w+)$').firstMatch(selector.id ?? '');
    if (scenario != null) await driver.prepareScenario(scenario[1]!);

    final node = await _waitFor(selector, optional: optional);
    if (node == null) return;
    await _tester.tapAt(node.rect.center);
    await driver.wait(_settle);
  }

  EditableTextState _focusedField() {
    final fields = _tester.stateList<EditableTextState>(find.byType(EditableText)).where(
          (field) => field.widget.focusNode.hasFocus,
        );
    if (fields.isEmpty) throw StateError('No text field has focus, so the text would go nowhere');
    return fields.single;
  }

  Future<void> _inputText(String text) async {
    final field = _focusedField();
    final value = field.textEditingValue;
    final selection = value.selection.isValid ? value.selection : TextSelection.collapsed(offset: value.text.length);
    final updated = value.replaced(selection, text);
    _tester.testTextInput.updateEditingValue(updated);
    await driver.wait(const Duration(milliseconds: 600));
  }

  Future<void> _eraseText(int characters) async {
    final field = _focusedField();
    final text = field.textEditingValue.text;
    final kept = text.substring(0, (text.length - characters).clamp(0, text.length));
    _tester.testTextInput.updateEditingValue(
      TextEditingValue(text: kept, selection: TextSelection.collapsed(offset: kept.length)),
    );
    await driver.wait(const Duration(milliseconds: 600));
  }

  Future<void> _pressKey(String key) async {
    switch (key.toLowerCase()) {
      case 'enter':
        final action = _focusedField().widget.textInputAction ?? TextInputAction.done;
        await _tester.testTextInput.receiveAction(action);
        await driver.wait(_settle);
      default:
        throw UnsupportedError('The dry run doesn\'t support pressKey $key');
    }
  }

  Future<void> _swipe(_Direction direction, {Offset? from}) async {
    final size = driver.screenSize;
    final start = from ?? Offset(size.width / 2, size.height / 2);
    final offset = switch (direction) {
      _Direction.up => Offset(0, -size.height * 0.35),
      _Direction.down => Offset(0, size.height * 0.35),
      _Direction.left => Offset(-size.width * 0.6, 0),
      _Direction.right => Offset(size.width * 0.6, 0),
    };
    await _tester.timedDragFrom(start, offset, const Duration(milliseconds: 400));
    await driver.wait(_settle);
  }

  Future<void> _swipeCommand(YamlMap args, MaestroSelector Function(Object?) selector) async {
    final direction = _Direction.parse('${args['direction']}');
    final from = args['from'] == null ? null : await _waitFor(selector(args['from']));
    await _swipe(direction, from: from?.rect.center);
  }

  Future<void> _scrollUntilVisible(YamlMap args, MaestroSelector Function(Object?) selector) async {
    final target = selector(args['element']);
    // Scrolling DOWN through content means swiping up, as on a phone.
    final swipe = switch (_Direction.parse('${args['direction'] ?? 'DOWN'}')) {
      _Direction.down => _Direction.up,
      _Direction.up => _Direction.down,
      _Direction.left => _Direction.right,
      _Direction.right => _Direction.left,
    };
    // Maestro keeps swiping until its timeout (20s by default), which is roughly 15 swipes.
    final attempts = ((args['timeout'] as int? ?? 20000) / 20000 * 15).ceil();
    for (var attempt = 0; attempt < attempts; attempt++) {
      final node = _find(target);
      if (node != null && node.isFullyOnScreen) return;
      await _swipe(swipe);
    }
    throw StateError('Scrolled $attempts times without finding $target');
  }

  Future<void> _runFlow(
    Object? args,
    Map<String, String> env,
    Directory directory,
    MaestroSelector Function(Object?) selector,
  ) async {
    if (args is String) return runFile('${directory.path}/$args', env: env);
    final map = args as YamlMap;
    final when = map['when'] as YamlMap?;
    if (when != null) {
      if (when['visible'] != null && _find(selector(when['visible'])) == null) return;
      if (when['notVisible'] != null && _find(selector(when['notVisible'])) != null) return;
      if (when['platform'] != null) throw UnsupportedError('Platform-specific flows can\'t be dry run');
    }
    String substitute(String value) =>
        value.replaceAllMapped(RegExp(r'\$\{(\w+)\}'), (match) => env[match[1]] ?? match[0]!);
    final childEnv = {
      ...env,
      for (final entry in (map['env'] as YamlMap? ?? YamlMap()).entries) '${entry.key}': substitute('${entry.value}'),
    };
    if (map['file'] != null) return runFile('${directory.path}/${map['file']}', env: childEnv);
    await _runCommands(map['commands'] as YamlList, childEnv, directory);
  }
}

enum _Direction {
  up,
  down,
  left,
  right;

  static _Direction parse(String value) => _Direction.values.byName(value.toLowerCase());
}

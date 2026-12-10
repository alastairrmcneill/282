import 'package:yaml/yaml.dart';

import 'maestro_screen_node.dart';

/// The subset of Maestro's element selector the flows use: `text`, `id`, `index`, `below`, `above` and
/// `childOf`.
///
/// Text and ids are matched like Maestro does: the whole attribute against a case-insensitive regex, or the
/// literal string. A text selector has to match on both iOS and Android, so flows can't come to depend on one.
class MaestroSelector {
  const MaestroSelector({this.text, this.id, this.index, this.below, this.above, this.childOf});

  factory MaestroSelector.parse(Object? yaml, String Function(String) substitute) {
    if (yaml is String) return MaestroSelector(text: substitute(yaml));
    if (yaml is! YamlMap) throw FormatException('Unsupported selector: $yaml');
    const supported = {'text', 'id', 'index', 'below', 'above', 'childOf', 'optional', 'retryTapIfNoChange'};
    final unsupported = yaml.keys.where((key) => !supported.contains(key));
    if (unsupported.isNotEmpty) throw FormatException('Unsupported selector keys: $unsupported');

    String? string(String key) => yaml[key] == null ? null : substitute('${yaml[key]}');
    return MaestroSelector(
      text: string('text'),
      id: string('id'),
      index: yaml['index'] == null ? null : int.parse('${yaml['index']}'),
      below: yaml['below'] == null ? null : MaestroSelector.parse(yaml['below'], substitute),
      above: yaml['above'] == null ? null : MaestroSelector.parse(yaml['above'], substitute),
      childOf: yaml['childOf'] == null ? null : MaestroSelector.parse(yaml['childOf'], substitute),
    );
  }

  final String? text;
  final String? id;
  final int? index;
  final MaestroSelector? below;
  final MaestroSelector? above;
  final MaestroSelector? childOf;

  /// The node Maestro would act on, or null when there's none. Throws when several distinct nodes match
  /// and no index says which one, since Maestro would silently pick one of them.
  MaestroScreenNode? find(List<MaestroScreenNode> nodes) {
    final matches = _matches(nodes);
    if (index != null) return index! < matches.length ? matches[index!] : null;
    if (matches.isEmpty) return null;
    // Relative selectors pick the closest match, as Maestro does.
    if (below != null || above != null) return matches.first;
    final distinct = {for (final node in matches) node.rect};
    if (distinct.length > 1) {
      throw StateError('$this is ambiguous, it matches:\n  ${matches.join('\n  ')}');
    }
    return matches.first;
  }

  List<MaestroScreenNode> _matches(List<MaestroScreenNode> nodes) {
    var matches = nodes.where(_matchesNode).toList();
    if (childOf != null) {
      final parent = childOf!.find(nodes);
      if (parent == null) return const [];
      matches = matches.where((node) => node.ancestorIds.contains(parent.id)).toList();
    }
    final belowAnchor = below?.find(nodes);
    if (below != null) {
      if (belowAnchor == null) return const [];
      matches = matches.where((node) => node.rect.top >= belowAnchor.rect.bottom - 1).toList()
        ..sort((a, b) => a.rect.top.compareTo(b.rect.top));
    }
    final aboveAnchor = above?.find(nodes);
    if (above != null) {
      if (aboveAnchor == null) return const [];
      matches = matches.where((node) => node.rect.bottom <= aboveAnchor.rect.top + 1).toList()
        ..sort((a, b) => b.rect.bottom.compareTo(a.rect.bottom));
    }
    return matches;
  }

  bool _matchesNode(MaestroScreenNode node) {
    if (id != null && !_matchesValue(id!, node.identifier)) return false;
    if (text != null) {
      bool matchesAny(List<String> values) => values.any((value) => _matchesValue(text!, value));
      if (!matchesAny(node.iosTexts) || !matchesAny(node.androidTexts)) return false;
    }
    return text != null || id != null;
  }

  static bool _matchesValue(String pattern, String value) {
    if (pattern == value) return true;
    try {
      return RegExp('^(?:$pattern)\$', caseSensitive: false, dotAll: true).hasMatch(value);
    } on FormatException {
      return false;
    }
  }

  @override
  String toString() => [
        if (text != null) 'text: "$text"',
        if (id != null) 'id: "$id"',
        if (index != null) 'index: $index',
        if (below != null) 'below: {$below}',
        if (above != null) 'above: {$above}',
        if (childOf != null) 'childOf: {$childOf}',
      ].join(', ');
}

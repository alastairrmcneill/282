import 'package:flutter/rendering.dart';

/// A semantics node, described the way Maestro reads it on each platform.
class MaestroScreenNode {
  const MaestroScreenNode({
    required this.id,
    required this.ancestorIds,
    required this.bounds,
    required this.rect,
    required this.data,
  });

  final int id;
  final List<int> ancestorIds;

  /// Logical-pixel bounds, and the part of them on screen.
  final Rect bounds;
  final Rect rect;
  final SemanticsData data;

  bool get isFullyOnScreen => bounds == rect;

  String get identifier => data.identifier;

  bool get isTextField => data.flagsCollection.isTextField;

  /// iOS exposes the label and value as separate attributes.
  List<String> get iosTexts => [data.label, data.value].where((text) => text.isNotEmpty).toList();

  /// Flutter's Android bridge puts a text field's value in `text` and its label in `hintText`, and joins
  /// value, label and hint into `content-desc` for everything else.
  List<String> get androidTexts {
    if (isTextField) {
      return [data.value, _join([data.label, data.hint])].where((text) => text.isNotEmpty).toList();
    }
    final content = _join([data.value, data.label, data.hint]);
    return content.isEmpty ? const [] : [content];
  }

  static String _join(List<String> parts) => parts.where((part) => part.isNotEmpty).join(', ');

  @override
  String toString() {
    final parts = [
      if (identifier.isNotEmpty) 'id=$identifier',
      ...{...iosTexts, ...androidTexts}.map((text) => '"${text.replaceAll('\n', r'\n')}"'),
    ];
    final r = rect;
    return '${parts.join(' ')} @(${r.left.round()},${r.top.round()} ${r.width.round()}x${r.height.round()})';
  }
}

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class YearInReviewShareHelper {
  static Future<void> shareBoundary({
    required RenderRepaintBoundary boundary,
    required int year,
    String? link,
  }) async {
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('Could not encode Year in Review image');

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/282_year_in_review_$year.png');
    await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);

    final text = link == null ? 'My $year on the hills with 282' : 'My $year on the hills with 282 - $link';
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: 'image/png')], text: text),
    );
  }
}

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class MunroNameCopyText extends StatelessWidget {
  final String name;
  const MunroNameCopyText({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineLarge?.copyWith(
      color: Colors.white,
      letterSpacing: -0.5,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.read<AppHaptics>().selection();
        Clipboard.setData(ClipboardData(text: name));
        showSnackBar(context, 'Copied "$name"');
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Flexible(
            child: AutoSizeText(
              name,
              style: style,
              maxLines: 1,
              minFontSize: 22,
              overflowReplacement: AutoSizeText(name, style: style, maxLines: 2),
            ),
          ),
          Opacity(
            opacity: 0.6,
            child: Icon(PhosphorIconsRegular.copy, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

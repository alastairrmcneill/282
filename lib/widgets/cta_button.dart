import 'package:material_ui/material_ui.dart';

class CtaButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool? disabled;
  final double? width;
  final double? height;

  const CtaButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.width = double.infinity,
    this.height = 48,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: FilledButton(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
          ),
        ),
        onPressed: disabled == true ? null : onPressed,
        child: child,
      ),
    );
  }
}

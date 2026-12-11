import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class PasswordFormField extends StatefulWidget {
  final TextEditingController textEditingController;
  final String? Function(String?)? validator;
  const PasswordFormField({Key? key, required this.textEditingController, this.validator}) : super(key: key);

  @override
  State<PasswordFormField> createState() => _PasswordFormFieldState();
}

class _PasswordFormFieldState extends State<PasswordFormField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final RegExp passwordRegex = RegExp(r"^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[^A-Za-z\d\s])[A-Za-z\d\W]{8,}$");
    return AppTextFormField(
      hintText: 'Password',
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.none,
      suffixIcon: IconButton(
        onPressed: () {
          context.read<AppHaptics>().success();
          setState(() {
            _obscureText = !_obscureText;
          });
        },
        icon: _obscureText ? const Icon(Icons.visibility_off_rounded) : const Icon(Icons.visibility_rounded),
      ),
      keyboardType: TextInputType.visiblePassword,
      autocorrect: false,
      enableSuggestions: false,
      obscureText: _obscureText,
      onChanged: (value) {
        widget.textEditingController.text = value;
      },
      validator: widget.validator ??
          (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Required';
            }
            if (!passwordRegex.hasMatch(value)) {
              return 'Password must meet the requirements';
            }
            return null;
          },
      onSaved: (value) {
        widget.textEditingController.text = value!.trim();
      },
    );
  }
}

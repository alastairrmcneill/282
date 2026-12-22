import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

Future<TimeOfDay?> showAppTimePicker({
  required BuildContext context,
  TimeOfDay? initialTime,
  String? helpText,
}) async {
  final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

  if (isIOS) {
    return await showCupertinoModalPopup(
      context: context,
      builder: (context) => _IosTimePicker(
        initialTime: initialTime ?? TimeOfDay.now(),
      ),
    );
  } else {
    return await showTimePicker(
      context: context,
      helpText: helpText,
      initialEntryMode: TimePickerEntryMode.dial,
      hourLabelText: 'Hour',
      minuteLabelText: 'Minute',
      initialTime: initialTime ?? TimeOfDay.now(),
    );
  }
}

class _IosTimePicker extends StatefulWidget {
  final TimeOfDay initialTime;

  const _IosTimePicker({
    required this.initialTime,
  });

  @override
  State<_IosTimePicker> createState() => __IosTimePickerState();
}

class __IosTimePickerState extends State<_IosTimePicker> {
  late TimeOfDay _selectedTime = widget.initialTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.colors.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                CupertinoButton(
                  child: const Text('Done'),
                  onPressed: () => Navigator.of(context).pop(_selectedTime),
                ),
              ],
            ),
            SizedBox(
              height: 216,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                use24hFormat: MediaQuery.of(context).alwaysUse24HourFormat,
                initialDateTime: DateTime(
                  0,
                  0,
                  0,
                  widget.initialTime.hour,
                  widget.initialTime.minute,
                ),
                onDateTimeChanged: (dateTime) => _selectedTime = TimeOfDay(
                  hour: dateTime.hour,
                  minute: dateTime.minute,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

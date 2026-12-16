import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/app_haptics.dart';

Future<Duration?> showAppDurationPicker(
  BuildContext context, {
  Duration initialDuration = Duration.zero,
}) async {
  final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

  if (isIOS) {
    return await showCupertinoModalPopup(
      context: context,
      builder: (context) => _IosDurationPicker(initialDuration: initialDuration),
    );
  } else {
    return await showDialog<Duration>(
      context: context,
      builder: (context) => _AndroidDurationPicker(initialDuration: initialDuration),
    );
  }
}

class _AndroidDurationPicker extends StatefulWidget {
  final Duration initialDuration;

  const _AndroidDurationPicker({this.initialDuration = Duration.zero});

  @override
  __AndroidDurationPickerState createState() => __AndroidDurationPickerState();
}

class __AndroidDurationPickerState extends State<_AndroidDurationPicker> {
  int _hours = 0;
  int _minutes = 0;
  final FixedExtentScrollController _hourController = FixedExtentScrollController();
  final FixedExtentScrollController _minuteController = FixedExtentScrollController();

  @override
  void initState() {
    super.initState();
    _hours = widget.initialDuration.inHours;
    _minutes = widget.initialDuration.inMinutes % 60;
    _hourController.jumpToItem(_hours);
    _minuteController.jumpToItem(_minutes);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 5,
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SizedBox(
          height: 300,
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Select Duration',
                  style: TextStyle(fontSize: 14, color: context.colors.textPrimary),
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _buildFlatPicker(_hours, 23, (value) {
                        setState(() {
                          _hours = value;
                        });
                      }, 'h', _hourController, _hours),
                    ),
                    Expanded(
                      child: _buildFlatPicker(_minutes, 59, (value) {
                        setState(() {
                          _minutes = value;
                        });
                      }, 'm', _minuteController, _minutes),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    context.read<AppHaptics>().success();
                    final duration = Duration(
                      hours: _hours,
                      minutes: _minutes,
                    );
                    Navigator.of(context).pop(duration);
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                  ),
                  child: const Text('OK'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlatPicker(int currentValue, int maxValue, ValueChanged<int> onSelectedItemChanged, String unit,
      FixedExtentScrollController controller, int selectedValue) {
    return Stack(
      children: [
        ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: 80.0,
          physics: FixedExtentScrollPhysics(),
          onSelectedItemChanged: onSelectedItemChanged,
          childDelegate: ListWheelChildBuilderDelegate(
            builder: (context, index) {
              if (index < 0 || index > maxValue) return null;
              final isSelected = index == selectedValue;
              return Center(
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontSize: 24,
                    color: isSelected ? context.colors.textPrimary : Colors.grey,
                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              );
            },
            childCount: maxValue + 1,
          ),
        ),
        _buildSelectionOverlay(),
        Positioned(
          right: 20,
          top: 0,
          bottom: 0,
          child: Center(
            child: Text(
              unit,
              style: TextStyle(fontSize: 24, color: context.colors.textPrimary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionOverlay() {
    return const IgnorePointer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Divider(
            color: Colors.grey,
            thickness: 1,
            indent: 15,
            endIndent: 15,
          ),
          SizedBox(height: 54.0), // Spacing to match the picker item height (80.0) minus divider
          Divider(
            color: Colors.grey,
            thickness: 1,
            indent: 15,
            endIndent: 15,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }
}

class _IosDurationPicker extends StatefulWidget {
  final Duration initialDuration;

  const _IosDurationPicker({
    required this.initialDuration,
  });

  @override
  State<_IosDurationPicker> createState() => __IosDurationPickerState();
}

class __IosDurationPickerState extends State<_IosDurationPicker> {
  late Duration _selectedDuration = widget.initialDuration;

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
                  onPressed: () => Navigator.of(context).pop(_selectedDuration),
                ),
              ],
            ),
            SizedBox(
              height: 216,
              child: CupertinoTimerPicker(
                mode: CupertinoTimerPickerMode.hm,
                initialTimerDuration: widget.initialDuration,
                onTimerDurationChanged: (duration) => _selectedDuration = duration,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

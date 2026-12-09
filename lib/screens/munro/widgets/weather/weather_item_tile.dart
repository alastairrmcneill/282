import 'package:material_ui/material_ui.dart';

class WeatherItemTile extends StatelessWidget {
  final IconData iconData;
  final String value;
  const WeatherItemTile({super.key, required this.iconData, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          iconData,
          size: 20,
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ),
      ],
    );
  }
}

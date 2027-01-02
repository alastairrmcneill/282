import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/explore/helpers/helpers.dart';
import 'package:two_eight_two/screens/explore/widgets/munro_summary_tile.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/app_haptics.dart';

class MunroSummaryCarousel extends StatefulWidget {
  final int munroId;
  final ValueChanged<int> onMunroChanged;
  const MunroSummaryCarousel({super.key, required this.munroId, required this.onMunroChanged});

  @override
  State<MunroSummaryCarousel> createState() => _MunroSummaryCarouselState();
}

class _MunroSummaryCarouselState extends State<MunroSummaryCarousel> {
  late List<Munro> _munros;
  late PageController _controller;
  late int _currentId;

  @override
  void initState() {
    super.initState();
    _anchor();
  }

  @override
  void didUpdateWidget(MunroSummaryCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Selected from outside the carousel (e.g. a pin tap), so start again from that munro
    if (widget.munroId != oldWidget.munroId && widget.munroId != _currentId) {
      _controller.dispose();
      _anchor();
    }
  }

  void _anchor() {
    final munroState = context.read<MunroState>();
    final anchor = munroState.munroList.firstWhere((m) => m.id == widget.munroId);
    _munros = regionMunros(anchor, munroState.filteredMunroList);
    _currentId = anchor.id;
    _controller = PageController(viewportFraction: 0.9, keepPage: false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: PageView.builder(
        key: ValueKey(_munros.first.id),
        controller: _controller,
        itemCount: _munros.length,
        onPageChanged: (page) {
          _currentId = _munros[page].id;
          context.read<AppHaptics>().selection();
          widget.onMunroChanged(_currentId);
        },
        itemBuilder: (context, page) => MunroSummaryTile(munroId: _munros[page].id),
      ),
    );
  }
}

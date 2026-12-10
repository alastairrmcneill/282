import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'analytics_base.dart';

extension AnalyticsContext on BuildContext {
  Analytics get analytics => read<Analytics>();
}

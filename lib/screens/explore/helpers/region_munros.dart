import 'dart:math';

import 'package:two_eight_two/models/models.dart';

List<Munro> regionMunros(Munro anchor, List<Munro> munros) {
  // A degree of longitude is about 0.54 of a degree of latitude in Scotland
  double distance(Munro m) => pow(m.lat - anchor.lat, 2) + pow((m.lng - anchor.lng) * 0.54, 2).toDouble();

  final others = munros.where((m) => m.area == anchor.area && m.id != anchor.id).toList()
    ..sort((a, b) => distance(a).compareTo(distance(b)));

  return [anchor, ...others];
}

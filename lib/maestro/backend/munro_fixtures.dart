import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:two_eight_two/models/models.dart';

/// Builds the munro list from the bundled `assets/munros.json`, the same 282
/// munros the real `vu_munros` view serves.
class MunroFixtures {
  static Future<List<Munro>> load(AssetBundle bundle) async {
    final raw = jsonDecode(await bundle.loadString('assets/munros.json')) as List<dynamic>;
    final munros = raw.map((json) => _fromAsset(json as Map<String, dynamic>)).toList();
    for (final munro in munros) {
      munro.commonlyClimbedWith = _nearestNeighbours(munro, munros);
    }
    return munros;
  }

  static Munro _fromAsset(Map<String, dynamic> json) {
    return Munro(
      id: int.parse(json['id'] as String),
      name: json['name'] as String,
      extra: json['extra'] as String? ?? '',
      area: json['area'] as String,
      meters: json['meters'] as int,
      section: json['section'] as String,
      region: json['region'] as String,
      feet: json['feet'] as int,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      link: json['link'] as String,
      description: json['description'] as String,
      pictureURL: json['pictureURL'] as String,
      startingPointURL: json['startingPointURL'] as String,
      commonlyClimbedWith: [],
      totalSummitCount: 0,
    );
  }

  // Munros within a few km of each other are usually bagged on the same day.
  static List<MunroCommonlyClimbedWith> _nearestNeighbours(Munro munro, List<Munro> all) {
    final nearby = all.where((other) => other.id != munro.id && _distanceKm(munro, other) < 4).toList()
      ..sort((a, b) => _distanceKm(munro, a).compareTo(_distanceKm(munro, b)));
    return nearby
        .take(4)
        .map((other) => MunroCommonlyClimbedWith(
              munroId: munro.id,
              climbedWithId: other.id,
              togetherCount: 40 - (_distanceKm(munro, other) * 8).round(),
            ))
        .toList();
  }

  static double _distanceKm(Munro a, Munro b) {
    const earthRadiusKm = 6371.0;
    final dLat = _radians(b.lat - a.lat);
    final dLng = _radians(b.lng - a.lng);
    final h = sin(dLat / 2) * sin(dLat / 2) + cos(_radians(a.lat)) * cos(_radians(b.lat)) * sin(dLng / 2) * sin(dLng / 2);
    return 2 * earthRadiusKm * asin(sqrt(h));
  }

  static double _radians(double degrees) => degrees * pi / 180;
}

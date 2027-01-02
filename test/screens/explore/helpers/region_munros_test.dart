import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/explore/helpers/helpers.dart';

void main() {
  test('anchor first, then same area only, nearest first', () {
    Munro munro(int id, String area, double lat) => Munro.empty.copy(id: id, area: area, lat: lat, lng: -5);

    final anchor = munro(1, 'Skye', 57);
    final result = regionMunros(anchor, [munro(2, 'Skye', 57.3), munro(3, 'Fife', 57), anchor, munro(4, 'Skye', 57.1)]);

    expect(result.map((m) => m.id), [1, 4, 2]);
  });
}

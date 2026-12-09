import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:two_eight_two/repos/repos.dart';

void main() {
  group('AppFlagsRepository', () {
    test('lastAppUpdateDialogDate defaults to a date in the dd/MM/yyyy format it is stored in', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = AppFlagsRepository(await SharedPreferences.getInstance());

      expect(DateFormat('dd/MM/yyyy').parse(repository.lastAppUpdateDialogDate), DateTime(2000));
    });
  });
}

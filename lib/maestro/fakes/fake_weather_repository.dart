import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeWeatherRepository implements WeartherRepository {
  FakeWeatherRepository(this._backend, {required this.longText});

  final FakeBackend _backend;
  final bool longText;

  static const _icons = ['01d', '02d', '03d', '04d', '09d', '10d', '13d', '50d'];
  static const _descriptions = ['clear sky', 'few clouds', 'scattered clouds', 'broken clouds', 'shower rain', 'rain', 'snow', 'mist'];

  @override
  Future<List<Weather>> fetchWeather({
    required double lat,
    required double lon,
    required String metric,
    required String apiKey,
  }) {
    return _backend.run('weather.fetchWeather', () {
      final today = DateTime.now();
      final metricUnits = metric == 'metric';
      return List.generate(8, (day) {
        final date = DateTime(today.year, today.month, today.day + day, 12);
        final celsius = 4.0 + day;
        double temperature(double c) => metricUnits ? c : c * 9 / 5 + 32;
        return Weather(
          date: date,
          sunrise: DateTime(date.year, date.month, date.day, 8, 15),
          sunset: DateTime(date.year, date.month, date.day, 15, 45),
          summary: longText
              ? 'Expect a day of persistent heavy rain, gale force gusts on the summits, poor visibility in hill fog '
                  'and a significant wind chill, clearing to sunny intervals later in the afternoon'
              : 'Expect a day of partly cloudy with rain',
          temperature: temperature(celsius),
          temperatureMin: temperature(celsius - 6),
          temperatureMax: temperature(celsius + 3),
          windSpeed: metricUnits ? 12.5 + day : 28.0 + day,
          humidity: 70 + day,
          description: _descriptions[day % _descriptions.length],
          rain: day.isEven ? 0.65 : 0.1,
          icon: _icons[day % _icons.length],
        );
      });
    });
  }
}

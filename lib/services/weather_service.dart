import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  static Future<Weather> fetch() async {
    final url = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': '31.2',
        'longitude': '29.92',
        'current':
            'temperature_2m,relative_humidity_2m,'
            'apparent_temperature,weather_code,wind_speed_10m',
        'timezone': 'Africa/Cairo',
        '_': DateTime.now().millisecondsSinceEpoch.toString(),
      },
    );

    final response = await http.get(url).timeout(
      const Duration(seconds: 8),
    );

    if (response.statusCode != 200) {
      throw Exception('Weather request failed');
    }

    return Weather.fromJson(jsonDecode(response.body));
  }
}
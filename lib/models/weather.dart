class Weather {
  final double temperature, feelsLike, wind;
  final int humidity, code;
  final String time;
  Weather({required this.temperature, required this.feelsLike, required this.wind, required this.humidity, required this.code, required this.time});
  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    return Weather(temperature: (current['temperature_2m'] as num).toDouble(), feelsLike: (current['apparent_temperature'] as num).toDouble(), wind: (current['wind_speed_10m'] as num).toDouble(), humidity: (current['relative_humidity_2m'] as num).toInt(), code: (current['weather_code'] as num).toInt(), time: current['time']);
  }
  String get description {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy / cloudy';
    if (code <= 48) return 'Fog';
    if (code <= 67) return 'Rain or drizzle';
    if (code <= 77) return 'Snow';
    if (code <= 86) return 'Showers';
    return 'Thunderstorm';
  }
}

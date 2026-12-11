import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Weather? weather;

  bool loading = true;
  String error = '';

  DateTime? lastRefresh;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() {
      loading = true;
      error = '';
    });

    try {
      final result = await WeatherService.fetch();

      if (!mounted) return;

      setState(() {
        weather = result;
        lastRefresh = DateTime.now();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        weather = null;
        error =
            'Unable to load weather. Check your internet '
            'connection and try again.';
        loading = false;
      });
    }
  }

  String refreshTime() {
    if (lastRefresh == null) {
      return '';
    }

    final hour =
        lastRefresh!.hour.toString().padLeft(2, '0');

    final minute =
        lastRefresh!.minute.toString().padLeft(2, '0');

    final second =
        lastRefresh!.second.toString().padLeft(2, '0');

    return '$hour:$minute:$second';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Alexandria, Egypt',
          style: Theme.of(context).textTheme.headlineSmall,
        ),

        const Text('Current campus weather'),

        const SizedBox(height: 16),

        if (loading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading weather...'),
              ],
            ),
          )

        else if (error.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.cloud_off_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),

                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                ],
              ),
            ),
          )

        else if (weather != null) ...[
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF17365D),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  weather!.code == 0
                      ? Icons.wb_sunny_outlined
                      : Icons.cloud_outlined,
                  color: Colors.white,
                  size: 52,
                ),

                Text(
                  '${weather!.temperature.round()}°C',
                  style: const TextStyle(
                    fontSize: 48,
                    color: Colors.white,
                  ),
                ),

                Text(
                  weather!.description,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.thermostat),
              title: const Text('Feels like'),
              subtitle: Text('${weather!.feelsLike}°C'),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.water_drop_outlined,
              ),
              title: const Text('Humidity'),
              subtitle: Text('${weather!.humidity}%'),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.air),
              title: const Text('Wind speed'),
              subtitle: Text('${weather!.wind} km/h'),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Updated: ${weather!.time.replaceAll('T', ' ')}'
            ' · Open-Meteo',
          ),

          const SizedBox(height: 4),

          Text(
            'Last refreshed: ${refreshTime()}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],

        const SizedBox(height: 16),

        OutlinedButton.icon(
          onPressed: loading ? null : refresh,
          icon: const Icon(Icons.refresh),
          label: Text(
            loading ? 'Refreshing...' : 'Refresh weather',
          ),
        ),
      ],
    );
  }
}
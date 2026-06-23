import 'package:flutter/material.dart';
import '../../services/weather_service.dart';
import '../../services/map_service.dart';
import '../../utils/logger.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  final MapService _mapService = MapService();
  Map<String, dynamic>? _weatherData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  void _fetchWeather() async {
    try {
      final pos = await _mapService.getCurrentLocation();
      final data = await _weatherService.getWeather(pos.latitude, pos.longitude);
      setState(() {
        _weatherData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      logger.e(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Weather')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _weatherData == null
              ? const Center(child: Text('Failed to load weather data'))
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${_weatherData!['main']['temp']}°C',
                        style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _weatherData!['weather'][0]['description'].toString().toUpperCase(),
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          WeatherInfoTile(
                            label: 'Humidity',
                            value: '${_weatherData!['main']['humidity']}%',
                            icon: Icons.water_drop,
                          ),
                          WeatherInfoTile(
                            label: 'Wind',
                            value: '${_weatherData!['wind']['speed']} m/s',
                            icon: Icons.air,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }
}

class WeatherInfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const WeatherInfoTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    );
  }
}

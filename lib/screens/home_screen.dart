import 'package:flutter/material.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/services/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _cityController = TextEditingController();
  Weather? _currentWeather;
  List<Weather>? _forecast;
  bool _isLoading = false;

  void _getWeather() async {
    if (_cityController.text.isEmpty) {
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final currentWeather = await _weatherService.getCurrentWeather(_cityController.text);
      final forecast = await _weatherService.getForecast(_cityController.text);
      setState(() {
        _currentWeather = currentWeather;
        _forecast = forecast;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText: 'Enter City',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _getWeather,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : _currentWeather == null
                    ? const Text('Enter a city to get the weather')
                    : Column(
                        children: [
                          Text(
                            _currentWeather!.cityName,
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${_currentWeather!.temperature.toStringAsFixed(1)}°C',
                            style: const TextStyle(fontSize: 50),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _currentWeather!.description,
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ForecastScreen(forecast: _forecast!),
                                ),
                              );
                            },
                            child: const Text('View Tomorrow\'s Forecast'),
                          ),
                        ],
                      ),
          ],
        ),
      ),
    );
  }
}

class ForecastScreen extends StatelessWidget {
  final List<Weather> forecast;

  const ForecastScreen({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final tomorrowForecast = forecast.where((item) {
      return item.date.day == tomorrow.day;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tomorrow\'s Forecast'),
      ),
      body: ListView.builder(
        itemCount: tomorrowForecast.length,
        itemBuilder: (context, index) {
          final weather = tomorrowForecast[index];
          return ListTile(
            leading: Image.network(
              'https://openweathermap.org/img/w/${weather.icon}.png',
            ),
            title: Text('${weather.temperature.toStringAsFixed(1)}°C'),
            subtitle: Text(weather.description),
            trailing: Text('${weather.date.hour}:00'),
          );
        },
      ),
    );
  }
}
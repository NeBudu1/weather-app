
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  final String apiKey = '594758d5e2ec8316f23c457057b5a862';
  final String baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> getCurrentWeather(String city) async {
    final response = await http.get(Uri.parse('$baseUrl/weather?q=$city&appid=$apiKey&units=metric'));

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 401) {
      throw Exception('Invalid API key. Please check your API key and try again.');
    } else {
      throw Exception('Failed to load weather');
    }
  }

  Future<List<Weather>> getForecast(String city) async {
    final response = await http.get(Uri.parse('$baseUrl/forecast?q=$city&appid=$apiKey&units=metric'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final list = data['list'] as List;
      return list.map((item) => Weather.fromJson(item)).toList();
    } else if (response.statusCode == 401) {
      throw Exception('Invalid API key. Please check your API key and try again.');
    } else {
      throw Exception('Failed to load forecast');
    }
  }
}

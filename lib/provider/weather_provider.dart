import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/model/weatherapp_model.dart';
import '../controller/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherappModel? _weather;
  bool _isLoading = false;

  WeatherappModel? get weather => _weather;
  bool get isLoading => _isLoading;

  /// Fetch weather data for a city
  Future<void> fetchWeather(String city) async {
    _isLoading = true;
    notifyListeners();

    try {
      WeatherappModel? fetchedWeather = await WeatherService().fetchWeather(city);
      _weather = fetchedWeather;
      await _saveLastSearchedCity(city);
    } catch (e) {
      print("Error fetching weather: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load last searched city from SharedPreferences
  Future<void> loadLastSearchedCity() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? lastCity = prefs.getString('last_searched_city');
    if (lastCity != null && lastCity.isNotEmpty) {
      await fetchWeather(lastCity);
    }
  }

  /// Save last searched city to SharedPreferences
  Future<void> _saveLastSearchedCity(String city) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_searched_city', city);
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:weather_app/model/weatherapp_model.dart';


class WeatherService {
  static const String apiKey = 'ebb51788138341570e20bce06e1153b6'; 
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';


  Future<WeatherappModel?> fetchWeather(String city) async {
    final url = Uri.parse('$baseUrl?q=$city&units=metric&appid=$apiKey');
    
    try {
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherappModel.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

Future<List<Map<String, dynamic>>> fetchHourlyForecast(String city, int selectedIndex) async {
  final String apiUrl = "https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric";
  final response = await http.get(Uri.parse(apiUrl));

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    
    // 🔹 Check if "list" exists
    if (!data.containsKey("list") || data["list"] == null) {
      print("❌ API Error: 'list' key missing in response");
      return [];
    }

    List<dynamic> forecasts = data["list"];
    print("✅ Full API Response: ${jsonEncode(data)}"); // Debugging

    DateTime now = DateTime.now();
    DateTime targetDate = now;

    if (selectedIndex == 0) {
      targetDate = now.add(const Duration(days: 1)); // Tomorrow
    }
    else if (selectedIndex == 1) {
      targetDate = now.add(const Duration(days: 1)); // Tomorrow
    } else if (selectedIndex == 2) {
      targetDate = now.add(const Duration(days: 7)); // Next 7 Days
    }

    String formattedDate = DateFormat('yyyy-MM-dd').format(targetDate);

    // 🔹 Filter forecasts matching the selected date
    List<Map<String, dynamic>> hourlyData = forecasts
        .where((forecast) {
          DateTime forecastTime = DateTime.parse(forecast["dt_txt"]);
          return forecastTime.isAfter(now) &&
              DateFormat('yyyy-MM-dd').format(forecastTime) == formattedDate;
        })
        .take(8) // Limit to next 8 hours
        .map((forecast) {
          DateTime forecastTime = DateTime.parse(forecast["dt_txt"]);
          return {
            "time": DateFormat('h a').format(forecastTime), // Example: "12 PM"
            "temp": "${forecast["main"]["temp"].toString()}°C",
            "icon": _mapWeatherIcon(forecast["weather"][0]["icon"]), 
             "description": forecast["weather"][0]["description"]
          };
        }).toList();

    print("✅ Filtered Hourly Data: $hourlyData");
    return hourlyData;
  } else {
    print("❌ API Error: ${response.body}");
    throw Exception("Failed to load weather data");
  }
}

String _mapWeatherIcon(String iconCode) {
  return "https://openweathermap.org/img/wn/$iconCode@2x.png";
}


}
 








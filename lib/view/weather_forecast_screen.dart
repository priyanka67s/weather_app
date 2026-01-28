import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherForecastScreen extends StatefulWidget {
  final String city;

  const WeatherForecastScreen({super.key, required this.city});

  @override
  State<WeatherForecastScreen> createState() => _WeatherForecastScreenState();
}

class _WeatherForecastScreenState extends State<WeatherForecastScreen> {
  final String apiKey = "ebb51788138341570e20bce06e1153b6"; // Replace with your OpenWeatherMap API Key
  List<Map<String, dynamic>> forecast = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    final String url =
        "https://api.openweathermap.org/data/2.5/forecast?q=${widget.city}&appid=$apiKey&units=metric";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> list = data["list"];

        // Extract next 7 days of weather at 12:00 PM
        Map<String, Map<String, dynamic>> dailyForecast = {};

        for (var item in list) {
          String date = item["dt_txt"].split(" ")[0]; // Extract only date
          if (!dailyForecast.containsKey(date)) {
            dailyForecast[date] = {
              "temp": item["main"]["temp"].toStringAsFixed(1),
              "humidity": item["main"]["humidity"].toString(),
              "wind": item["wind"]["speed"].toString(),
              "icon": item["weather"][0]["icon"],
              "description": item["weather"][0]["description"],
              "rainfall": (item.containsKey("rain") && item["rain"] != null)
                  ? "${item["rain"]["3h"] ?? 0} mm"
                  : "0 mm", // Default to 0 mm if no rain data
            };
          }
        }

        setState(() {
          forecast = dailyForecast.entries
              .map((e) => {"date": e.key, ...e.value})
              .toList();
          isLoading = false;
        });
      } else {
        print("Error: ${response.body}");
      }
    } catch (e) {
      print("API Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
  decoration: const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.fromARGB(255, 255, 245, 230), // Light peach
        Color.fromARGB(255, 254, 157, 67), // Soft orange
        Color.fromARGB(255, 242, 154, 67),  // Warm orange
        // Color.fromARGB(255, 249, 123, 45),  // Deep orange
      ],
    ),
  ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "Next 7 Days",
            style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(11.0),
                child: Column(
                  children: [
                    _buildTomorrowCard(),
                    const SizedBox(height: 16),
                    Expanded(child: _buildForecastList()),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTomorrowCard() {
    if (forecast.isEmpty) return const SizedBox();

    var tomorrow = forecast[0];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Tomorrow", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Text("${tomorrow['temp']}°",
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 5),
                 (tomorrow['icon'] == "02n")
        ? Image.asset("assets/sunnyclound.png", width: 60) 
        : Image.network(
            "https://openweathermap.org/img/wn/${tomorrow['icon']}@2x.png",
            width: 60,
           color: Colors.amber,
          ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _weatherDetail("assets/rainfall.png", "${tomorrow['rainfall']}"),
              _weatherDetail('assets/wind.png', "${tomorrow['wind']} km/h"),
              _weatherDetail('assets/humidity.png', "${tomorrow['humidity']}%"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weatherDetail(String iconPath, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
     
      children: [
        Image.asset(iconPath, width: 80, height: 80, fit: BoxFit.contain),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildForecastList() {
    return ListView.builder(
      itemCount: forecast.length,
      itemBuilder: (context, index) {
        var day = forecast[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
             color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(day['date']),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
               Row(
  children: [
    Text(
      "${day['temp']}°",
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
    const SizedBox(width: 8),
    if (day['icon'] == "02n") // ✅ Use custom asset for "02n"
      Image.asset("assets/sunnyclound.png", width: 60)
    else if (day['icon'] == "01d") // ✅ Apply white color for "01d"
      ColorFiltered(
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcATop),
        child: Image.network(
          "https://openweathermap.org/img/wn/${day['icon']}@2x.png",
          width: 60,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.error, color: Colors.red);
          },
        ),
      )
    else // ✅ Default case for other icons
      Image.network(
        "https://openweathermap.org/img/wn/${day['icon']}@2x.png",
        width: 60,
        color: Colors.amber,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.error, color: Colors.red);
        },
      ),
  ],
),

              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(String dateString) {
    DateTime date = DateTime.parse(dateString);
    List<String> weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
    return weekdays[date.weekday % 7];
  }
}

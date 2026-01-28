import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/provider/weather_provider.dart';
import 'package:weather_app/view/weather_forecast_screen.dart';

import '../controller/weather_service.dart';

class WeatherScreen extends StatefulWidget {

  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
   bool _isSearching = false;
  final TextEditingController _controller = TextEditingController();
@override
void initState() {
  super.initState();
  Future.microtask(() => _loadLastSearchedCity());
}

Future<void> _loadLastSearchedCity() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? lastCity = prefs.getString('last_searched_city');

  if (lastCity == null) {
    lastCity = "Stockholm"; // Set default city to Stockholm
    await prefs.setString('last_searched_city', lastCity); // Save it
  }

  _controller.text = lastCity; // Pre-fill search bar
  if (mounted) {
    Provider.of<WeatherProvider>(context, listen: false).fetchWeather(lastCity);
  }
   setState(() {
    _isSearching = false; // Ensure this is set to false only once
  });
}

  void _performSearch() {
    String city = _controller.text.trim();
    if (city.isNotEmpty) {
      Provider.of<WeatherProvider>(context, listen: false).fetchWeather(city);
    }
     setState(() {
    _isSearching = false; // Ensure this is set to false only once
  });
  }


  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      body:Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(

            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromARGB(255, 255, 245, 230),
               Color.fromARGB(255, 254, 225, 198),

              Color.fromARGB(255, 249, 173, 98),
                  Color.fromARGB(255, 249, 123, 45),
             
             
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                   _isSearching
            ? Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: "Enter City Name",
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onSubmitted: (value) => _performSearch(), // Search on Enter key
                  onEditingComplete: _performSearch, // Search when losing focus
                ),
              )
            : IconButton(
                icon: const Icon(Icons.search, color: Colors.black, size: 40),
                onPressed: () {
                  setState(() {
                    _isSearching = true;
                  });
                },
              ),
        const Icon(Icons.menu_outlined, color: Colors.black, size: 40),
                  ],
                ),
               
                 Expanded(
                  child: Consumer<WeatherProvider>(
                    builder: (context, WeatherProvider, child) {
                      if (WeatherProvider.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (WeatherProvider.weather == null) {
                        return const Center(child: Text("Enter a city to get weather"));
                      }

                      final weather = WeatherProvider.weather!;
                      return Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                          Text(
                           "${weather.cityName},\n${weather.country}", // City and Country on separate lines
                           // textAlign: TextAlign.center, // Ensure both city & country are shown
                            style: GoogleFonts.lato(
                              fontSize: 36, 
                              fontWeight: FontWeight.bold, 
                              color: Colors.black,
                              height: 1.5
                            ),
                            maxLines: 2, // Ensures text stays in one line
                            overflow: TextOverflow.ellipsis, // Prevents text from cutting off
                          ),
                              const SizedBox(height: 4), // Small spacing between city & date
                              Text(
                                DateFormat('E, MMM d').format(DateTime.parse(weather.date)), 
                                style: GoogleFonts.lato(
                                  fontSize: 16, // Slightly larger for better visibility
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black12,
                                  
                                ),
                              ),
                           Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Image.asset(
                                'assets/cludy.png',
                                width: 200, // Reduce image size to match UI
                                height: 220,
                                fit: BoxFit.fitHeight,
                                
                              ),
                              //const SizedBox(width: 10), // Add spacing
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start, // Align text properly
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none, // Ensures °C is not clipped
                                    children: [
                                      Text(
                                        "${weather.temperature}",
                                        style: GoogleFonts.lato(
                                          fontSize: 50, // Match UI
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      Positioned(
                                        top: -5, // Move °C slightly upwards
                                        right: -10, // Adjust horizontal positioning
                                        child: Text(
                                          "°C",
                                          style: GoogleFonts.lato(
                                            fontSize: 18, // Smaller than temperature
                                            fontWeight: FontWeight.w400,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    weather.weatherCondition,
                                    style: GoogleFonts.lato(
                                      fontSize: 18, // Slightly bigger
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                              const SizedBox(height: 20),
                               Column(
                                children: [
                                              WeatherInfoRow(
                                label: "Rainfall",
                                value: "${weather.rainfall} cm",
                                iconPath: "assets/rainfall.png",
                              ),
                              WeatherInfoRow(
                                label: "Wind",
                                value: "${weather.windSpeed} km/h",
                                iconPath: "assets/wind.png",
                              ),
                              WeatherInfoRow(
                                label: "Humidity",
                                value: "${weather.humidity}%",
                                iconPath: "assets/humidity.png",
                              ),
                                ],
                              ),
                              const SizedBox(height: 20),
                               TodayTomorrowSegment(controller: _controller,),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class WeatherInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final String iconPath;

  const WeatherInfoRow({
    super.key,
    required this.label,
    required this.value,
    required this.iconPath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                iconPath,
                width: 60, // Increased size to match the UI reference
                height: 60,
                fit: BoxFit.cover, // Ensures proper scaling
              ),
              const SizedBox(width: 10), // More spacing for better alignment
              Text(
                label,
                style: GoogleFonts.lato(
                  fontSize: 14, // Slightly bigger for better readability
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
           const SizedBox(width: 120),
          Text(
            value,
            style: GoogleFonts.lato(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
class TodayTomorrowSegment extends StatefulWidget {
final TextEditingController controller;// City name parameter

   const TodayTomorrowSegment( {super.key,required this.controller });

  @override
  _TodayTomorrowSegmentState createState() => _TodayTomorrowSegmentState();
}


class _TodayTomorrowSegmentState extends State<TodayTomorrowSegment> {
  int _selectedIndex = 0;
  final List<String> _options = ["Today", "Tomorrow", "Next 7 Days"];
  List<Map<String, dynamic>> _weatherData = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = "";
  
  
  final WeatherService _weatherService = WeatherService(); // WeatherService instance

  @override
  void initState() {
    super.initState();
    _fetchWeatherData(); // Fetch weather data on initialization

    // Listen for city changes
    widget.controller.addListener(() {
      _fetchWeatherData(); // Re-fetch data when the city changes
    });
  }

Future<void> _fetchWeatherData() async {
  setState(() {
    _isLoading = true;
    _hasError = false;
  });

  try {
    String city = widget.controller.text.trim();
    if (city.isEmpty) return;

    var response = await _weatherService.fetchHourlyForecast(city, _selectedIndex);

    // Debug: Print full API response
    print("Raw API Response: $response");

    setState(() {
      _weatherData = response; // Ensure response is not empty
      _isLoading = false;
    });
  } catch (e) {
    setState(() {
      _isLoading = false;
      _hasError = true;
      _errorMessage = e.toString();
    });
  }
}

  @override
  Widget build(BuildContext context) {
     String city = widget.controller.text.trim();
    return Column(
      children: [
        // ✅ Segmented Control
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(_options.length, (index) {
            return GestureDetector(
             onTap: () {
  setState(() {
    _selectedIndex = index;
  });

  if (index == 2) { // Assuming index 1 is for the "Next 7 Days" tab
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WeatherForecastScreen(city: city),
      ),
    );
  } else {
    _fetchWeatherData(); // Refresh data on tab change
  }
},
              child: Column(
                children: [
                  Text(
                    _options[index],
                    style: GoogleFonts.lato(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _selectedIndex == index ? Colors.black : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 5),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: _selectedIndex == index ? 30 : 0,
                    height: 3,
                    decoration: BoxDecoration(
                      color: _selectedIndex == index ? Colors.black : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  )
                ],
              ),
            );
          }),
        ),
    
        const SizedBox(height: 20),
    
        // ✅ Weather Data Section
        _isLoading
            ? const CircularProgressIndicator()
            : _hasError
                ? Column(
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 40),
                      const SizedBox(height: 10),
                      const Text(
                        "Failed to load weather data",
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                      Text(_errorMessage, style: const TextStyle(color: Colors.red)),
                    ],
                  )
                : _buildScrollableForecast(),
      ],
    );
  }

 
Widget _buildScrollableForecast() {
  
  return SizedBox(
    height: 100,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: _weatherData.length,
      itemBuilder: (context, index) {
Color iconColor = getIconColor(
  double.tryParse(_weatherData[index]["temp"].toString()) ?? 0.0, // ✅ Convert to double safely
  _weatherData[index]["description"].toString(),
);
        bool isNow = index == 0; // Check if it's the first element ("Now")
        return Container(
          width: 70,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isNow ? Colors.white.withOpacity(0.4) : Colors.white.withOpacity(0.2), // White background for "Now"
            borderRadius: BorderRadius.circular(25),
            
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  isNow ? "Now" : _weatherData[index]["time"], // Display "Now" instead of time for the first item
                  style: GoogleFonts.lato(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black, // Black text for visibility
                  ),
                ),
              ),
           ColorFiltered(
  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn), // ✅ Apply dynamic color
  child: FadeInImage(
    placeholder: const AssetImage('assets/transparent.png'), // ✅ Transparent placeholder
    image: NetworkImage(_weatherData[index]["icon"]),
    width: 40,
    height: 40,
    fit: BoxFit.cover,
    imageErrorBuilder: (context, error, stackTrace) {
      return const Icon(Icons.error, color: Colors.red); // 🚨 Error fallback
    },
  ),
),
              Expanded(
                child: Text(
                  _weatherData[index]["temp"],
                  style: GoogleFonts.lato(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
Color getIconColor(double temperature, String condition) {
  if (condition.toLowerCase().contains("sun") || 
      condition.toLowerCase().contains("clear sky") || 
      temperature >= 32) { 
    return Colors.amber; // 🔶 Yellow for warm/sunny weather
  } else {
    return Colors.white; // ⚪ White for cold/rainy/snowy weather
  }
}

}


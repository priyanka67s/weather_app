class WeatherappModel {
  final String cityName;
  final String country;
  final String date;
  final String icon;
  final String weatherCondition;
  final double temperature;
  final double windSpeed;
  final int humidity;
  final double rainfall;

  WeatherappModel({
    required this.cityName,
    required this.country,
    required this.date,
    required this.icon,
    required this.weatherCondition,
    required this.temperature,
    required this.windSpeed,
    required this.humidity,
    required this.rainfall,
  });

  factory WeatherappModel.fromJson(Map<String, dynamic> json) {
    return WeatherappModel(
      cityName: json["name"],
      country: json['sys']['country'],
      date: DateTime.now().toLocal().toString().split(' ')[0],
      icon: json["weather"][0]["icon"],
      weatherCondition: json["weather"][0]["description"],
      temperature: json["main"]["temp"].toDouble(),
      windSpeed: json["wind"]["speed"].toDouble(),
      humidity: json["main"]["humidity"],
      rainfall: (json["rain"]?['1h'] ?? 0.0).toDouble(),
    );
  }
}
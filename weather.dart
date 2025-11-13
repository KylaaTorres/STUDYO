import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final String apiKey = "ce2ef6a5664cdf16d81e355ffad6bf76";
  String city = "Capas";
  Map<String, dynamic>? weatherData;
  List<dynamic>? hourlyForecast;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    try {
      // Current weather
      final weatherUrl =
          "https://api.openweathermap.org/data/2.5/weather?q=$city&units=metric&appid=$apiKey";
      final weatherResponse = await http.get(Uri.parse(weatherUrl));

      // Forecast
      final forecastUrl =
          "https://api.openweathermap.org/data/2.5/forecast?q=$city&units=metric&appid=$apiKey";
      final forecastResponse = await http.get(Uri.parse(forecastUrl));

      if (weatherResponse.statusCode == 200 &&
          forecastResponse.statusCode == 200) {
        setState(() {
          weatherData = json.decode(weatherResponse.body);
          hourlyForecast = json.decode(forecastResponse.body)['list'];
        });
      }
    } catch (e) {
      print("Error fetching weather: $e");
    }
  }

  void _searchCity() {
    if (_searchController.text.isNotEmpty) {
      setState(() {
        city = _searchController.text;
      });
      fetchWeather();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (weatherData == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFEAF0FF),
        body: Center(
            child: CircularProgressIndicator(color: Color(0xFF0A1A4F))),
      );
    }

    final temp = weatherData!['main']['temp'];
    final description = weatherData!['weather'][0]['main'];
    final humidity = weatherData!['main']['humidity'];
    final wind = weatherData!['wind']['speed'];
    final feelsLike = weatherData!['main']['feels_like'];
    final maxTemp = weatherData!['main']['temp_max'];
    final minTemp = weatherData!['main']['temp_min'];

    return Scaffold(
      backgroundColor: const Color(0xFFEAF0FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Search bar
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search city',
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF0A1A4F)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (value) => _searchCity(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _searchCity,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A1A4F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    ),
                    child: const Text('Go'),
                  )
                ],
              ),
              const SizedBox(height: 20),

              // Top row with location
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(Icons.location_on_outlined, color: Color(0xFF0A1A4F)),
                  const SizedBox(width: 5),
                  Text(
                    city,
                    style: const TextStyle(
                      color: Color(0xFF0A1A4F),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // Weather icon
              Icon(
                description.toLowerCase().contains("rain")
                    ? Icons.cloudy_snowing
                    : description.toLowerCase().contains("cloud")
                    ? Icons.cloud
                    : Icons.wb_sunny,
                color: Colors.orangeAccent,
                size: 90,
              ),
              const SizedBox(height: 10),

              // Temperature
              Text(
                "${temp.toStringAsFixed(1)}°",
                style: const TextStyle(
                  fontSize: 65,
                  color: Color(0xFF0A1A4F),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),

              // Weather description
              Text(
                description,
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Max: ${maxTemp.toStringAsFixed(1)}°  Min: ${minTemp.toStringAsFixed(1)}°",
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black45,
                ),
              ),
              const SizedBox(height: 20),

              // Stats box
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _infoItem(Icons.water_drop, "$humidity%", "Humidity"),
                    _infoItem(Icons.air, "$wind m/s", "Wind"),
                    _infoItem(Icons.thermostat, "${feelsLike.toStringAsFixed(1)}°", "Feels"),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Hourly Forecast
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Today",
                  style: TextStyle(fontSize: 20, color: Color(0xFF0A1A4F), fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                height: 120, // fixed height to avoid overflow
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 5,
                  itemBuilder: (context, index) {
                    final hourData = hourlyForecast![index];
                    final time = DateFormat('HH:mm').format(DateTime.parse(hourData['dt_txt']));
                    final temp = hourData['main']['temp'];
                    final weather = hourData['weather'][0]['main'];

                    return Container(
                      width: 80,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: index == 2 ? const Color(0xFF0A1A4F) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 3,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            weather.toLowerCase().contains("rain")
                                ? Icons.cloudy_snowing
                                : weather.toLowerCase().contains("cloud")
                                ? Icons.cloud
                                : Icons.wb_sunny,
                            color: index == 2 ? Colors.white : Colors.orangeAccent,
                            size: 25,
                          ),
                          const SizedBox(height: 5),
                          Text("${temp.toStringAsFixed(0)}°C",
                              style: TextStyle(
                                  color: index == 2 ? Colors.white : Colors.black87,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(time,
                              style: TextStyle(
                                  color: index == 2 ? Colors.white : Colors.black54,
                                  fontSize: 13)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF0A1A4F), size: 25),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF0A1A4F),
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black45,
          ),
        ),
      ],
    );
  }
}

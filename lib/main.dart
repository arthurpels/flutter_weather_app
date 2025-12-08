import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather & Outfit',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController(
    text: 'Томск',
  );

  bool _isLoading = false;
  String _errorMessage = '';

  String _cityName = '';
  double _temperature = 0;
  String _condition = '';
  double _feelsLike = 0;
  int _humidity = 0;
  double _windSpeed = 0;

  final String _yandexApiKey = '5a319e4a-d953-4760-b104-f9719f029bfc';

  final Map<String, Map<String, double>> _cityCoords = {
    'Томск': {'lat': 56.4977, 'lon': 84.9744},
    'Москва': {'lat': 55.7558, 'lon': 37.6173},
    'Санкт-Петербург': {'lat': 59.9311, 'lon': 30.3609},
    'Новосибирск': {'lat': 55.0084, 'lon': 82.9357},
  };

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  String _getOutfitRecommendation(double temp) {
    if (temp < -15) {
      return '🧥 Пуховик, шапка, шарф, перчатки';
    } else if (temp < 0) {
      return '🧥 Тёплая куртка, шапка';
    } else if (temp < 15) {
      return '🧥 Ветровка или лёгкая куртка';
    } else if (temp < 25) {
      return '👕 Футболка и джинсы';
    } else {
      return '👕 Шорты и футболка';
    }
  }

  String _translateCondition(String condition) {
    const translations = {
      'clear': 'ясно',
      'partly-cloudy': 'малооблачно',
      'cloudy': 'облачно',
      'overcast': 'пасмурно',
      'drizzle': 'морось',
      'light-rain': 'небольшой дождь',
      'rain': 'дождь',
      'moderate-rain': 'умеренный дождь',
      'heavy-rain': 'сильный дождь',
      'continuous-heavy-rain': 'длительный сильный дождь',
      'showers': 'ливень',
      'wet-snow': 'дождь со снегом',
      'light-snow': 'небольшой снег',
      'snow': 'снег',
      'snow-showers': 'снегопад',
      'hail': 'град',
      'thunderstorm': 'гроза',
      'thunderstorm-with-rain': 'дождь с грозой',
      'thunderstorm-with-hail': 'гроза с градом',
    };
    return translations[condition] ?? condition;
  }

  Future<void> _fetchWeather() async {
    final city = _cityController.text;

    if (!_cityCoords.containsKey(city)) {
      setState(() {
        _errorMessage =
            'Город не найден. Доступны: ${_cityCoords.keys.join(", ")}';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final coords = _cityCoords[city]!;
    final lat = coords['lat'];
    final lon = coords['lon'];

    final url = Uri.parse(
      'https://api.weather.yandex.ru/v2/forecast?lat=$lat&lon=$lon&lang=ru_RU',
    );

    try {
      final response = await http.get(
        url,
        headers: {'X-Yandex-Weather-Key': _yandexApiKey},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          _cityName = city;
          _temperature = data['fact']['temp'].toDouble();
          _feelsLike = data['fact']['feels_like'].toDouble();
          _humidity = data['fact']['humidity'];
          _windSpeed = data['fact']['wind_speed'].toDouble();
          _condition = _translateCondition(data['fact']['condition']);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Ошибка API: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Ошибка сети: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Погода и Одежда'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _cityController.text,
              decoration: const InputDecoration(
                labelText: 'Выберите город',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city),
              ),
              items: _cityCoords.keys.map((city) {
                return DropdownMenuItem(value: city, child: Text(city));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _cityController.text = value;
                  });
                  _fetchWeather();
                }
              },
            ),

            const SizedBox(height: 24),

            if (_isLoading)
              const CircularProgressIndicator()
            else if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 16),
                textAlign: TextAlign.center,
              )
            else if (_cityName.isNotEmpty)
              Column(
                children: [
                  Text(
                    _cityName,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    '${_temperature.toStringAsFixed(1)}°C',
                    style: const TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    _condition,
                    style: const TextStyle(fontSize: 20, color: Colors.grey),
                  ),

                  const SizedBox(height: 32),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade100, Colors.purple.shade100],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.shade300, width: 2),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Что одеть?',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _getOutfitRecommendation(_temperature),
                          style: const TextStyle(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildWeatherDetail(
                            'Ощущается как',
                            '${_feelsLike.toStringAsFixed(1)}°C',
                            Icons.thermostat,
                          ),
                          const Divider(),
                          _buildWeatherDetail(
                            'Влажность',
                            '$_humidity%',
                            Icons.water_drop,
                          ),
                          const Divider(),
                          _buildWeatherDetail(
                            'Ветер',
                            '${_windSpeed.toStringAsFixed(1)} м/с',
                            Icons.air,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetail(String label, String value, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 16)),
          ],
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

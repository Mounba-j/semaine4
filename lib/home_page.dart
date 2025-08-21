import 'package:flutter/material.dart';
import 'dart:convert' as convert;
import 'package:http/http.dart' as http;

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _cityController = TextEditingController();
  String? _weatherResult;
  String? _weatherType; // ex: 'Clear', 'Rain', 'Clouds', etc.
  bool _loading = false;

  Future<void> fetchWeather(String city) async {
    setState(() {
      _loading = true;
      _weatherResult = null;
      _weatherType = null;
    });
    final apiKey = '8bf9f7c3450402042e1c6fb88edf57a9';
    final url = 'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=fr';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = convert.json.decode(response.body);
        setState(() {
          _weatherType = data['weather'][0]['main'];
          _weatherResult =
              'Météo à ${data['name']} :\n${data['weather'][0]['description']}\nTempérature : ${data['main']['temp']}°C';
        });
      } else {
        setState(() {
          _weatherResult = 'Ville non trouvée ou erreur API.';
          _weatherType = null;
        });
      }
    } catch (e) {
      setState(() {
        _weatherResult = 'Erreur de connexion.';
        _weatherType = null;
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Widget _buildWeatherAnimation(String weatherType) {
    switch (weatherType) {
      case 'Clear':
        return Image.asset('assets/weather/sunny.gif', fit: BoxFit.contain);
      case 'Rain':
        return Image.asset('assets/weather/rain.gif', fit: BoxFit.contain);
      case 'Clouds':
        return Image.asset('assets/weather/cloudy.gif', fit: BoxFit.contain);
      case 'Snow':
        return Image.asset('assets/weather/snow.gif', fit: BoxFit.contain);
      case 'Thunderstorm':
        return Image.asset('assets/weather/thunder.gif', fit: BoxFit.contain);
      case 'Drizzle':
        return Image.asset('assets/weather/drizzle.gif', fit: BoxFit.contain);
      case 'Mist':
      case 'Fog':
        return Image.asset('assets/weather/fog.gif', fit: BoxFit.contain);
      default:
        return Image.asset('assets/weather/unknown.gif', fit: BoxFit.contain);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Météo par ville'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    TextField(
                      controller: _cityController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Entrez une ville',
                        hintText: 'Entrez le nom de la ville',
                        prefixIcon: Icon(Icons.location_city),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.search),
                        label: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Afficher la météo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF667755),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: _loading
                            ? null
                            : () {
                                final city = _cityController.text.trim();
                                if (city.isNotEmpty) {
                                  fetchWeather(city);
                                }
                              },
                      ),
                    ),
                    const SizedBox(height: 30),
                    if (_weatherResult != null) ...[
                      if (_weatherType != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: SizedBox(
                            height: 120,
                            width: double.infinity,
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: _buildWeatherAnimation(_weatherType!),
                            ),
                          ),
                        ),
                      Card(
                        color: Colors.grey[100],
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            _weatherResult!,
                            style: const TextStyle(fontSize: 18),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

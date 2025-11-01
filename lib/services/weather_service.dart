import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  final String _apiKey = "9c68d7518af97f31d711d754ea6a33c9";
  //key API, hrs daftar dlu, br muncul
  final String _baseUrl = "https://api.openweathermap.org/data/2.5/weather";
  //API yg dipakai

  Future<Weather> fetchWeather(String capital) async {
    //jika tidak ada ibu kota, lempar error
    if (capital == "N/A") {
      throw Exception('No capital city available to fetch weather.');
    }

    //gunakan 'units=metric' untuk Celcius
    final String url = '$_baseUrl?q=$capital&appid=$_apiKey&units=metric';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) { //kalau sukses tampilin weather
        return Weather.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Weather data not found for $capital.');
      }
      else {
        throw Exception('Failed to load weather (Code: ${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Failed to fetch weather: $e');
    }
  }
}
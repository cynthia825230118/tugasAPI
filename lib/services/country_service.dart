import 'dart:convert';
import 'package:http/http.dart' as http; //buat panggil API
import '../models/country.dart';

class CountryService {
  final String _baseUrl = "https://restcountries.com/v3.1/all";
  //API buat daftar negara

  Future<List<Country>> fetchCountries() async {
    try {
      final response = await http.get(Uri.parse("$_baseUrl?fields=name,capital"));
      //hasil http ke url

      if (response.statusCode == 200) {
        //jika server mengembalikan respon OK
        List<dynamic> body = json.decode(response.body);
        List<Country> countries = body
            .map((dynamic item) => Country.fromJson(item))
            .toList();

        //urutkan berdasarkan nama
        countries.sort((a, b) => a.name.compareTo(b.name));
        return countries;
      } else {
        //jika server tidak mengembalikan respon OK
        throw Exception('Failed to load countries (Code: ${response.statusCode})');
      }
    } catch (e) {
      //tangani error jaringan atau parsing
      throw Exception('Failed to fetch countries: $e');
    }
  }
}
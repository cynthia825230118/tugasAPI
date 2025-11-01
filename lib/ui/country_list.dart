import 'package:flutter/material.dart';
import '../../models/country.dart';
import '../../models/weather.dart';
import '../../services/country_service.dart';
import '../../services/weather_service.dart';

class CountryListScreen extends StatefulWidget {
  const CountryListScreen({super.key});

  @override
  State<CountryListScreen> createState() => _CountryListScreenState();
}

class _CountryListScreenState extends State<CountryListScreen> {
  //inisialisasi service
  final CountryService _countryService = CountryService();
  final WeatherService _weatherService = WeatherService();

  //future untuk menampung data negara
  late Future<List<Country>> _countriesFuture;

  // BARU: Controller dan state untuk search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    //panggil API saat widget pertama kali dibuat
    _countriesFuture = _countryService.fetchCountries();

    // BARU: Tambahkan listener ke search controller
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  // BARU: Jangan lupa dispose controller
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  //fungsi untuk mengambil data cuaca dan menampilkan dialog
  void _fetchWeatherAndShowDialog(Country country) async {
    //tampilkan dialog loading terlebih dahulu
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Dialog(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text("Fetching weather..."),
            ],
          ),
        ),
      ),
    );

    try {
      //panggil API cuaca
      final weather = await _weatherService.fetchWeather(country.capital);

      //tutup dialog loading
      if (mounted) Navigator.of(context).pop();

      //tampilkan dialog hasil cuaca
      if (mounted) _showWeatherDialog(country, weather);
    } catch (e) {
      //tutup dialog loading
      if (mounted) Navigator.of(context).pop();

      //tampilkan dialog error
      if (mounted) _showErrorDialog(e.toString());
    }
  }

  //dialog untuk menampilkan CUACA
  void _showWeatherDialog(Country country, Weather weather) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Weather in ${country.capital}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${weather.temperature.toStringAsFixed(1)} °C',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.teal[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weather.description,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  //dialog untuk menampilkan ERROR
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Countries and Weather'),
      ),
      body: Center(
        //gunakan FutureBuilder untuk menangani state loading, error, dan data
        child: FutureBuilder<List<Country>>(
          future: _countriesFuture,
          builder: (context, snapshot) {
            // ----- 1. STATE LOADING -----
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            // ----- 2. STATE ERROR -----
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[700], size: 50),
                    const SizedBox(height: 16),
                    Text(
                      'Error: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red[700], fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal[500],
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        //coba lagi panggil API
                        setState(() {
                          _countriesFuture = _countryService.fetchCountries();
                        });
                      },
                      child: const Text('Try Again'),
                    )
                  ],
                ),
              );
            }

            // ----- 3. STATE DATA (SUCCESS) -----
            if (snapshot.hasData) {
              final countries = snapshot.data!;

              //filter daftar negara
              final filteredCountries = countries.where((country) {
                final countryNameLower = country.name.toLowerCase();
                final queryLower = _searchQuery.toLowerCase();
                return countryNameLower.contains(queryLower);
              }).toList();

              //column untuk menampung search bar dan list
              return Column(
                children: [
                  //TextField untuk search bar
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Search Country',
                        hintText: 'Enter country name...',
                        prefixIcon: Icon(Icons.search, color: Colors.teal[400]),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 10.0, horizontal: 15.0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30.0),
                          borderSide: BorderSide(color: Colors.teal[200]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30.0),
                          borderSide: BorderSide(color: Colors.teal[200]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30.0),
                          borderSide:
                          BorderSide(color: Colors.teal[600]!, width: 2.0),
                        ),
                      ),
                    ),
                  ),

                  //pesan jika tidak ada hasil
                  if (filteredCountries.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        'No countries found.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredCountries.length, //list yang difilter
                        itemBuilder: (context, index) {
                          final country = filteredCountries[index]; //list yang difilter

                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 4.0),
                            color: Colors.teal[500], //latar belakang gelap
                            child: ListTile(
                              leading: Icon(
                                Icons.public,
                                color: Colors.white,
                              ),
                              title: Text(
                                country.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white
                                ),
                              ),
                              subtitle: Text(
                                'Capital: ${country.capital}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              onTap: () {
                                //panggil fungsi untuk mengambil data cuaca (API kedua)
                                _fetchWeatherAndShowDialog(country);
                              },
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            }

            //state default (seharusnya tidak pernah tercapai)
            return const Text('No data');
          },
        ),
      ),
    );
  }
}
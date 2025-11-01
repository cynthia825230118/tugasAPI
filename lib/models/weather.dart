//inisialisasi kelas dan variabel
class Weather {
  final String description;
  final double temperature;

  //constructor
  Weather({
    required this.description,
    required this.temperature,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      //'weather' adalah list, ngambil yang pertama
      description: json['weather'][0]['description'] ?? 'No description',
      //'main' adalah map, ambil temperatur dr map
      temperature: json['main']['temp']?.toDouble() ?? 0.0,
    );
  }
}
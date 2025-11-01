//deklarasi kelas dan variabel
class Country {
  final String name;
  final String capital;

  //constructor
  Country({
    required this.name,
    required this.capital,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    //API kadang mengembalikan capital sebagai list, kadang tidak.
    //kadang capital tidak ada (null) atau kosong.
    String capitalName = "N/A"; //Default jika tidak ada ibu kota
    //meriksa 'capital' di json tidak null dan merupakan list yang tidak kosong
    if (json['capital'] != null && (json['capital'] as List).isNotEmpty) {
      capitalName = json['capital'][0];
    }

    return Country(
      name: json['name']['common'] ?? 'Unknown Country',
      capital: capitalName,
    );
  }
}
import 'package:flutter/material.dart';
import 'ui/country_list.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Country Weather App',
      theme: ThemeData(
        //menggunakan Colors.teal sebagai swatch utama
        primarySwatch: Colors.teal,

        //mengatur warna spesifik dari rentang yang diminta
        scaffoldBackgroundColor: Colors.teal[50], //latar belakang utama (paling terang)

        appBarTheme: AppBarTheme(
          backgroundColor: Colors.teal[600], //appBar (paling gelap)
          foregroundColor: Colors.white, //teks di AppBar
          elevation: 2.0,
        ),

        //mengatur ColorScheme untuk konsistensi
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.teal,
          brightness: Brightness.light,
        ).copyWith(
          primary: Colors.teal[500],
          secondary: Colors.teal[300], // Warna aksen (untuk tombol)
        ),

        //tema untuk ListTile agar lebih rapi
        listTileTheme: ListTileThemeData(
          tileColor: Colors.teal,
          selectedTileColor: Colors.teal[100],
          iconColor: Colors.teal[400],
        ),

        //tema untuk Card (digunakan di dialog cuaca)
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 4.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),

        //tema untuk Progress Indicator
        progressIndicatorTheme: ProgressIndicatorThemeData(
          color: Colors.teal[600], //warna indikator loading
        ),

        //tema Teks
        textTheme: const TextTheme(
          titleLarge: TextStyle(color: Colors.black87),
          bodyMedium: TextStyle(color: Colors.black54),
        ),
      ),
      home: const CountryListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
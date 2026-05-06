import 'package:flutter/material.dart';
import 'pages/home_pages.dart';

void main() {
  runApp(const SawikuApp());
}

class SawikuApp extends StatelessWidget {
  const SawikuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Deteksi Penyakit Daun Sawi",
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: "Roboto",
      ),
      home: const HomePage(),
    );
  }
}
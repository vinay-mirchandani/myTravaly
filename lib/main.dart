import 'package:flutter/material.dart';
import 'package:mytravaly/auth/view/googleAuth.dart';

void main() {
  runApp(const HotelSearchApp());
}

class HotelSearchApp extends StatelessWidget {
  const HotelSearchApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyTravaly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
        ),
      ),
      home: const GoogleAuth(),
    );
  }
}






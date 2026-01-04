import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/user_controller.dart';
import 'controllers/parking_controller.dart';
import 'controllers/reservation_controller.dart';
import 'views/welcome_page.dart';

const Color kPrimaryColor = Color(0xFF4DB6AC);

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserController()),
        ChangeNotifierProvider(create: (_) => ParkingController()),
        ChangeNotifierProvider(create: (_) => ReservationController()),
      ],
      child: const SiParkirApp(),
    ),
  );
}

class SiParkirApp extends StatelessWidget {
  const SiParkirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SiParkir Bogor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: kPrimaryColor,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimaryColor),
        useMaterial3: true,
      ),
      home: const WelcomePage(),
    );
  }
}
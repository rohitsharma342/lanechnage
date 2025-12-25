import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'screens/splash_screen.dart';
import 'controllers/game_controller.dart';
import 'constants/colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GameController(),
      child: MaterialApp(
        title: 'Lane Changer Game',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: MaterialColor(
            0xFF99BD00,
            <int, Color>{
              50: const Color(0xFFF5F9E8),
              100: const Color(0xFFE6F0C6),
              200: const Color(0xFFD5E6A0),
              300: const Color(0xFFC4DC7A),
              400: const Color(0xFFB7D45E),
              500: AppColors.primary,
              600: const Color(0xFF8AAA00),
              700: const Color(0xFF799600),
              800: const Color(0xFF688200),
              900: const Color(0xFF486100),
            },
          ),
          visualDensity: VisualDensity.adaptivePlatformDensity,
          fontFamily: 'Roboto',
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
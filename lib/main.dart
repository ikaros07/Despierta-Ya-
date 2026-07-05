import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/mapa_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const ParaYaApp());
}

class ParaYaApp extends StatelessWidget {
  const ParaYaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ParaYa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const MapaScreen(),
    );
  }
}

// lib/main.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'providers/download_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Request storage permission on Android (best-effort; errors are silent)
  await _requestPermissions();

  runApp(
    ChangeNotifierProvider(
      create: (_) => DownloadProvider()..init(),
      child: const YoDowApp(),
    ),
  );
}

Future<void> _requestPermissions() async {
  if (!Platform.isAndroid) return;
  // Android 13+ uses READ_MEDIA_VIDEO, older uses WRITE_EXTERNAL_STORAGE
  await [
    Permission.storage,
    Permission.videos,
    Permission.audio,
    Permission.notification,
  ].request();
}

class YoDowApp extends StatelessWidget {
  const YoDowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YoDow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFDB1540),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFDB1540),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDB1540),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/ad_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash/splash_screen.dart';

class SouqMrApp extends StatelessWidget {
  const SouqMrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AdProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Souq MR',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
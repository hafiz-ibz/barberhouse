import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/auth_screens.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(ChangeNotifierProvider(create: (_) => AuthProvider()..init(), child: const BarberHouseApp()));
}

class BarberHouseApp extends StatelessWidget {
  const BarberHouseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BarberHouse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC9A227), brightness: Brightness.dark),
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      ),
      home: Consumer<AuthProvider>(builder: (_, auth, __) {
        if (auth.loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        return auth.isLoggedIn ? const MainShell() : const LoginScreen();
      }),
    );
  }
}

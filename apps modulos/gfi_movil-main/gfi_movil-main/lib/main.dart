import 'package:flutter/material.dart';
import 'package:proyecto_de_prueba/src/screens/membresia/membresia_screen.dart';
import 'package:proyecto_de_prueba/src/screens/splash_screen/splash_screen.dart';
import 'src/screens/auth/login_screen.dart';
import 'src/screens/auth/registro_screen.dart';
import 'src/screens/home/dashboard_screen.dart';
import 'src/screens/movimientos/ingresos_screen.dart';
import 'src/screens/movimientos/egresos_screen.dart';
import 'src/screens/deudas/deudas_screen.dart';
import 'src/screens/metas/metas_screen.dart';
import 'src/screens/testimonios/testimonios_screen.dart';

void main() {
  runApp(const GfiApp());
}

class GfiApp extends StatelessWidget {
  const GfiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GFI - Gestión Financiera Integral',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF9800),
          surface: Color(0xFF1E1E1E),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login_screen': (context) => const LoginScreen(),
        '/registro_screen': (context) => const RegistroScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/ingresos': (context) => const IngresosScreen(),
        '/egresos': (context) => const EgresosScreen(),
        '/deudas': (context) => const DeudasScreen(),
        '/metas': (context) => const MetasAhorroScreen(),
        '/testimonios': (context) => const TestimoniosScreen(),
        '/membresia': (context) => const MembresiaScreen(),
      },
    );
  }
}
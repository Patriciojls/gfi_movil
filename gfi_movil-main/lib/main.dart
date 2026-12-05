import 'package:flutter/material.dart';
import 'package:gfi_movil/config/api_config.dart';
import 'package:gfi_movil/screens/dashboard_screen/dashboard_screen.dart';
import 'package:gfi_movil/screens/deuda_screen/deuda_screen.dart';
import 'package:gfi_movil/screens/egreso_screen/egreso_screen.dart';
import 'package:gfi_movil/screens/ingreso_screen/ingreso_screen.dart';
import 'package:gfi_movil/screens/login_screen/login_screen.dart';
import 'package:gfi_movil/screens/membresia_screen/membresia_screen.dart';
import 'package:gfi_movil/screens/meta_screen/meta_screen.dart';
import 'package:gfi_movil/screens/register_screen/register_screen.dart';
import 'package:gfi_movil/screens/reporte_screen/reporte_screen.dart';
import 'package:gfi_movil/screens/splash_screen/splash_screen.dart';
import 'package:gfi_movil/screens/testimonios_screen/testimonios_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Permite regresar al login cuando el token vence (ver ApiConfig.sesionExpirada)
      navigatorKey: ApiConfig.navigatorKey,
      routes: {
        "/login_screen": (context) => const LoginScreen(),
        "/register_screen": (context) => const RegisterScreen(),
        "/dashboard_screen": (context) => const DashboardScreen(),
        "/ingreso_screen": (context) => const IngresoScreen(),
        "/egreso_screen": (context) => const EgresoScreen(),
        "/deuda_screen": (context) => const DeudaScreen(),
        "/meta_screen": (context) => const MetaScreen(),
        "/reporte_screen": (context) => const ReporteScreen(),
        "/testimonios_screen": (context) => const TestimoniosScreen(),
        "/membresia_screen": (context) => const MembresiaScreen(),
      },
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
      home: const SplashScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'src/config/api_cliente.dart';
import 'package:gfi_movil/src/screens/membresia/membresia_screen.dart';
import 'package:gfi_movil/src/screens/splash_screen/splash_screen.dart';
import 'src/screens/auth/login_screen.dart';
import 'src/screens/auth/registro_screen.dart';
import 'src/screens/home/dashboard_screen.dart';
// Módulos conectados a la API (lib/src/modulos)
import 'src/modulos/ingresos/screens/ingreso_screen.dart';
import 'src/modulos/egresos/screens/egresos_screen.dart';
import 'src/modulos/deudas/screens/lista_deudas_screen.dart';
import 'src/modulos/metas/screens/metas_ahorro_screen.dart';
import 'src/modulos/reportes/screens/reportes_screen.dart';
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
      // Permiten regresar al login si el token expira (ver ApiCliente)
      navigatorKey: ApiCliente.navigatorKey,
      scaffoldMessengerKey: ApiCliente.mensajeroKey,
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
        '/ingresos': (context) => const IngresoScreen(),
        '/egresos': (context) => const EgresosScreen(),
        '/deudas': (context) => const ListaDeudasScreen(),
        '/metas': (context) => const MetasAhorroScreen(),
        '/reportes': (context) => const ReportesScreen(),
        '/testimonios': (context) => const TestimoniosScreen(),
        '/membresia': (context) => const MembresiaScreen(),
      },
    );
  }
}
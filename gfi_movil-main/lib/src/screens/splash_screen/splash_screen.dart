import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/src/config/sesion.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _decidirPantalla();
  }

  // Mientras se ve la animación (4 segundos) se revisa si hay una sesión guardada.
  // Si el token sigue vigente va directo al Dashboard; si no, al Login.
  Future<void> _decidirPantalla() async {
    final resultados = await Future.wait([
      Sesion.restaurar(),
      Future.delayed(const Duration(seconds: 4), () => true),
    ]);
    final haySesion = resultados.first;

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(haySesion ? '/dashboard' : '/login_screen');
  }

  @override
  Widget build(BuildContext context) {
    // Diseño responsivo con MediaQuery (buena práctica del profe)
    double alturaResponsiva = MediaQuery.of(context).size.height;

    return Scaffold(
      // Fondo oscuro de GFI
      backgroundColor: const Color(0xFF121212),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          // Logotipo animado de arriba hacia abajo
          FadeInDownBig(
            child: Container(
              height: alturaResponsiva / 3,
              alignment: Alignment.center,
              // Logo de GFI desde la carpeta assets
              child: Image.asset(
                "assets/iconos/logo_web.png",
                width: alturaResponsiva / 3,
                height: alturaResponsiva / 3,
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Nombre de la app animado de abajo hacia arriba
          FadeInUp(
            child: Container(
              margin: EdgeInsets.only(top: alturaResponsiva / 35),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              height: alturaResponsiva / 18,
              child: FittedBox(
                child: Text(
                  "GFI",
                  style: GoogleFonts.b612(
                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 60,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Subtítulo de la app
          FadeInUp(
            child: Container(
              margin: EdgeInsets.only(top: alturaResponsiva / 60),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "Gestión Financiera Integral",
                textAlign: TextAlign.center,
                style: GoogleFonts.b612(
                  textStyle: const TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ),
          // Derechos de autor
          FadeInUp(
            child: Container(
              margin: EdgeInsets.only(top: alturaResponsiva / 35),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "© 2026 Equipo GFI. Todos los derechos reservados",
                textAlign: TextAlign.center,
                style: GoogleFonts.b612(
                  textStyle: const TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 50),
          // Indicador de carga naranja
          FadeInUp(
            child: const SpinKitDualRing(
              color: Color(0xFFFF9800),
              size: 60,
            ),
          ),
        ],
      ),
    );
  }
}
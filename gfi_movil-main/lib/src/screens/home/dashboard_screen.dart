import 'package:flutter/material.dart';
import 'package:gfi_movil/src/config/sesion.dart';

// Colores del tema GFI
const Color _fondo = Color(0xFF121212);
const Color _tarjeta = Color(0xFF1E1E1E);
const Color _borde = Color(0xFF2A2A2D);
const Color _gris = Color(0xFF9E9E9E);
const Color _acento = Color(0xFFFF9800);

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        backgroundColor: _fondo,
        elevation: 0,
        title: const Text("GFI - Inicio", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      drawer: Drawer(
        backgroundColor: _fondo,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: _tarjeta),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Image.asset(
                      "assets/iconos/logo_web.png",
                      height: 60,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 10),
                    const Text("GFI", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const Text("Gestión Financiera Integral", style: TextStyle(color: _gris, fontSize: 14)),
                  ],
                ),
              ),
              // Menú de navegación con sus respectivas rutas
              ListTile(
                leading: const Icon(Icons.home, color: _acento),
                title: const Text("Inicio", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                tileColor: _tarjeta,
              ),
              ListTile(
                leading: const Icon(Icons.attach_money, color: Colors.white),
                title: const Text("Ingresos", style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pushNamed(context, '/ingresos'),
              ),
              ListTile(
                leading: const Icon(Icons.money_off, color: Colors.white),
                title: const Text("Egresos", style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pushNamed(context, '/egresos'),
              ),
              ListTile(
                leading: const Icon(Icons.request_quote, color: Colors.white),
                title: const Text("Deudas", style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pushNamed(context, '/deudas'),
              ),
              ListTile(
                leading: const Icon(Icons.savings, color: Colors.white),
                title: const Text("Metas de Ahorro", style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pushNamed(context, '/metas'),
              ),
              ListTile(
                leading: const Icon(Icons.bar_chart, color: Colors.white),
                title: const Text("Reportes", style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pushNamed(context, '/reportes'),
              ),
              ListTile(
                leading: const Icon(Icons.reviews, color: Colors.white),
                title: const Text("Testimonios", style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pushNamed(context, '/testimonios'),
              ),
              const Divider(color: _borde),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text("Cerrar sesión", style: TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Sesion.cerrar(); // Se borra el token
                  Navigator.pushReplacementNamed(context, '/login_screen');
                },
              ),
              ListTile(
                leading: const Icon(Icons.card_membership, color: Colors.white),
                title: const Text("Suscripción", style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pushNamed(context, '/membresia'),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Resumen Financiero", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _crearTarjeta("Balance Total", "\$ 14,800.00", "Disponible para operar"),
            const SizedBox(height: 12),
            _crearTarjeta("Ingresos del mes", "\$ 22,200.00", "↑ 15% vs mes anterior"),
            const SizedBox(height: 12),
            _crearTarjeta("Gastos del mes", "\$ 7,400.00", "Dentro del presupuesto"),
          ],
        ),
      ),
    );
  }

  // Función auxiliar corta para las tarjetas de resumen
  Widget _crearTarjeta(String titulo, String valor, String detalle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: _tarjeta, borderRadius: BorderRadius.circular(16), border: Border.all(color: _borde)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(color: _gris, fontSize: 14)),
          const SizedBox(height: 8),
          Text(valor, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(detalle, style: const TextStyle(color: _acento, fontSize: 12)),
        ],
      ),
    );
  }
}
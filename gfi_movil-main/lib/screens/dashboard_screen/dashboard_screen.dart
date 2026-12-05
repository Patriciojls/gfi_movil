import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gfi_movil/config/api_config.dart';
import 'package:gfi_movil/data/models/ingreso_model/ingreso_model.dart';
import 'package:gfi_movil/data/models/egreso_model/egreso_model.dart';
import 'package:gfi_movil/data/repositories/ingreso_repository/ingreso_repository.dart';
import 'package:gfi_movil/data/repositories/egreso_repository/egreso_repository.dart';

// Colores del tema GFI
const Color _fondo = Color(0xFF121212);
const Color _tarjeta = Color(0xFF1E1E1E);
const Color _borde = Color(0xFF2A2A2D);
const Color _gris = Color(0xFF9E9E9E);
const Color _acento = Color(0xFFFF9800);

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Instancias de los repositories que se usan para el resumen
  final IngresoRepository datosIngresos = IngresoRepository();
  final EgresoRepository datosEgresos = EgresoRepository();

  // El resumen necesita las dos listas, por eso se piden juntas con Future.wait
  late Future<List<dynamic>> _futureResumen;
  String nombreUsuario = "";

  @override
  void initState() {
    super.initState();
    _cargarNombre();
    _refrescarResumen();
  }

  // Lee el nombre que se guardó con SharedPreferences en el login
  Future<void> _cargarNombre() async {
    final preferencias = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      nombreUsuario = preferencias.getString(ApiConfig.claveNombre) ?? "";
    });
  }

  void _refrescarResumen() {
    setState(() {
      _futureResumen = Future.wait([
        datosIngresos.getAllIngresos(),
        datosEgresos.getAllEgresos(),
      ]);
    });
  }

  // Abre un módulo y, al regresar, vuelve a calcular el resumen
  Future<void> _abrirModulo(String ruta) async {
    Navigator.pop(context); // Cierra el menú lateral
    await Navigator.pushNamed(context, ruta);
    if (mounted) {
      _refrescarResumen();
    }
  }

  // Cierra la sesión: borra el token con SharedPreferences y regresa al login
  Future<void> _cerrarSesion() async {
    await ApiConfig.cerrarSesion();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, "/login_screen", (Route<dynamic> route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        backgroundColor: _fondo,
        foregroundColor: Colors.white,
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
              // Menú de navegación con sus respectivas rutas (definidas en main.dart)
              const ListTile(
                leading: Icon(Icons.home, color: _acento),
                title: Text("Inicio", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                tileColor: _tarjeta,
              ),
              _opcionMenu(Icons.attach_money, "Ingresos", "/ingreso_screen"),
              _opcionMenu(Icons.money_off, "Egresos", "/egreso_screen"),
              _opcionMenu(Icons.request_quote, "Deudas", "/deuda_screen"),
              _opcionMenu(Icons.savings, "Metas de Ahorro", "/meta_screen"),
              _opcionMenu(Icons.bar_chart, "Reportes", "/reporte_screen"),
              _opcionMenu(Icons.reviews, "Testimonios", "/testimonios_screen"),
              _opcionMenu(Icons.card_membership, "Suscripción", "/membresia_screen"),
              const Divider(color: _borde),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text("Cerrar sesión", style: TextStyle(color: Colors.redAccent)),
                onTap: _cerrarSesion,
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        color: _acento,
        onRefresh: () async => _refrescarResumen(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nombreUsuario.isEmpty ? "Bienvenido" : "Hola, $nombreUsuario",
                style: const TextStyle(color: _acento, fontSize: 16),
              ),
              const SizedBox(height: 4),
              const Text("Resumen Financiero", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              // El resumen se calcula con los datos reales de la API
              FutureBuilder<List<dynamic>>(
                future: _futureResumen,
                builder: (context, snapshot) {
                  // Cuando se carguen los datos del snapshot
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(child: SpinKitDualRing(color: _acento, size: 50)),
                    );
                  }

                  // Cuando surja un error durante la carga de datos
                  if (snapshot.hasError) {
                    return _crearTarjeta("Sin conexión", "--", "No se pudo cargar el resumen: ${snapshot.error}");
                  }

                  final ingresos = (snapshot.data![0] as IngresoModel).data;
                  final egresos = (snapshot.data![1] as EgresoModel).data;

                  double totalIngresos = 0;
                  for (final ingreso in ingresos) {
                    totalIngresos += ingreso.monto;
                  }
                  double totalEgresos = 0;
                  for (final egreso in egresos) {
                    totalEgresos += egreso.monto;
                  }
                  final balance = totalIngresos - totalEgresos;

                  return Column(
                    children: [
                      _crearTarjeta("Balance Total", "\$ ${balance.toStringAsFixed(2)}",
                          balance >= 0 ? "Disponible para operar" : "Gastas más de lo que ingresas"),
                      const SizedBox(height: 12),
                      _crearTarjeta("Ingresos registrados", "\$ ${totalIngresos.toStringAsFixed(2)}",
                          "${ingresos.length} movimientos"),
                      const SizedBox(height: 12),
                      _crearTarjeta("Gastos registrados", "\$ ${totalEgresos.toStringAsFixed(2)}",
                          "${egresos.length} movimientos"),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Opción del menú lateral
  Widget _opcionMenu(IconData icono, String texto, String ruta) {
    return ListTile(
      leading: Icon(icono, color: Colors.white),
      title: Text(texto, style: const TextStyle(color: Colors.white)),
      onTap: () => _abrirModulo(ruta),
    );
  }

  // Función auxiliar para las tarjetas de resumen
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

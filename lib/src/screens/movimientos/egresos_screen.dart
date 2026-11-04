import 'package:flutter/material.dart';

// Colores del tema GFI
const Color _fondo = Color(0xFF121212);
const Color _tarjeta = Color(0xFF1E1E1E);
const Color _borde = Color(0xFF2A2A2D);
const Color _gris = Color(0xFF9E9E9E);
const Color _acento = Color(0xFFFF9800);

class EgresosScreen extends StatelessWidget {
  const EgresosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        backgroundColor: _fondo,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: const Text("Registro de Egresos", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.add_circle, color: _acento, size: 30), onPressed: () {})],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Administra el dinero que sale de tu cuenta.", style: TextStyle(color: _gris, fontSize: 14)),
            const SizedBox(height: 20),
            // Tarjetas de resumen
            Row(children: [
              _crearResumen(Icons.event_note, "ESTE MES", "\$9,850"),
              const SizedBox(width: 10),
              _crearResumen(Icons.show_chart, "PROMEDIO", "\$3,283"),
              const SizedBox(width: 10),
              _crearResumen(Icons.account_balance, "TOTAL AÑO", "\$68,400"),
            ]),
            const SizedBox(height: 24),
            const Text("Historial de Salidas", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // Tabla con scroll horizontal
            Container(
              decoration: BoxDecoration(color: _tarjeta, borderRadius: BorderRadius.circular(12), border: Border.all(color: _borde)),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 550,
                  child: Column(children: [
                    _crearFila("FECHA", "CATEGORÍA", Icons.category, "DESCRIPCIÓN", "MONTO", esEncabezado: true),
                    _crearFila("09/07", "Renta", Icons.home, "Pago mensual", "-\$5,500"),
                    _crearFila("06/07", "Comida", Icons.shopping_cart, "Supermercado", "-\$2,150"),
                    _crearFila("03/07", "Transporte", Icons.car_rental, "Gasolina", "-\$2,200"),
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Función para las tarjetas de arriba
  Widget _crearResumen(IconData icono, String titulo, String valor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: _tarjeta, borderRadius: BorderRadius.circular(12), border: Border.all(color: _borde)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icono, color: _acento, size: 24),
          const SizedBox(height: 8),
          Text(titulo, style: const TextStyle(color: _gris, fontSize: 11)),
          Text(valor, style: const TextStyle(color: _acento, fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }

  // Función unificada para filas y encabezados de la tabla
  Widget _crearFila(String c1, String c2, IconData icono, String c3, String c4, {bool esEncabezado = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: _borde))),
      child: Row(
        children: [
          SizedBox(width: 60, child: Text(c1, style: TextStyle(color: esEncabezado ? _gris : Colors.white, fontSize: 13, fontWeight: esEncabezado ? FontWeight.bold : FontWeight.normal))),
          SizedBox(width: 110, child: Row(children: [Icon(icono, color: _acento, size: 18), const SizedBox(width: 5), Text(c2, style: TextStyle(color: esEncabezado ? _gris : _acento, fontSize: 13, fontWeight: FontWeight.w600))])),
          Expanded(child: Text(c3, style: TextStyle(color: esEncabezado ? _gris : Colors.white, fontSize: 13))),
          SizedBox(width: 80, child: Text(c4, textAlign: TextAlign.right, style: TextStyle(color: esEncabezado ? _gris : _acento, fontSize: 13, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

// ---------- COLORES (Tema oficial de GFI) ----------
const Color _fondo = Color(0xFF121212);       // Fondo principal oscuro
const Color _tarjeta = Color(0xFF1E1E1E);     // Fondo de las tarjetas
const Color _borde = Color(0xFF2A2A2D);       // Bordes sutiles
const Color _gris = Color(0xFF9E9E9E);        // Textos secundarios
const Color _acento = Color(0xFFFF9800);      // Naranja GFI
const Color _verdeIngreso = Color(0xFF4CAF50); // Verde para destacar dinero que entra

class IngresosScreen extends StatelessWidget {
  const IngresosScreen({super.key});

  // FUNCIÓN 1: Crea las tarjetas de resumen de arriba
  Widget _crearTarjetaResumen(IconData icono, String titulo, String valor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _tarjeta,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borde),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: _acento, size: 24),
            const SizedBox(height: 8),
            Text(titulo, style: const TextStyle(color: _gris, fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              valor,
              style: const TextStyle(
                color: _verdeIngreso, // Verde para indicar ingreso
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FUNCIÓN 2: Crea cada fila de la lista de ingresos
  Widget _crearFilaIngreso(String fecha, String categoria, IconData icono, String descripcion, String monto) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _tarjeta,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borde),
      ),
      child: Row(
        children: [
          // 1. Ícono de la categoría en un círculo
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _acento.withOpacity(0.15), // Naranja suave de fondo
              shape: BoxShape.circle,
            ),
            child: Icon(icono, color: _acento, size: 24),
          ),
          const SizedBox(width: 16),

          // 2. Información del ingreso (ocupa el espacio restante)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoria,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  descripcion,
                  style: const TextStyle(color: _gris, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis, // Corta el texto si es muy largo
                ),
                const SizedBox(height: 4),
                Text(
                  fecha,
                  style: const TextStyle(color: _gris, fontSize: 11),
                ),
              ],
            ),
          ),

          // 3. El monto alineado a la derecha
          Text(
            monto,
            style: const TextStyle(
              color: _verdeIngreso,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PANTALLA COMPLETA
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,

      // Barra superior simple y limpia
      appBar: AppBar(
        backgroundColor: _fondo,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context), // Regresa a la pantalla anterior
        ),
        title: const Text(
          "Mis Ingresos",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          // Botón rápido para agregar en la barra superior
          IconButton(
            icon: const Icon(Icons.add_circle, color: _acento, size: 30),
            onPressed: () {
              // Aquí iría la lógica para abrir el formulario de nuevo ingreso
            },
          ),
        ],
      ),

      // Cuerpo de la pantalla con scroll
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECCIÓN 1: Tarjetas de Resumen ---
            const Text(
              "Resumen del período",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _crearTarjetaResumen(Icons.calendar_today, "ESTE MES", "+\$22,200"),
                const SizedBox(width: 10),
                _crearTarjetaResumen(Icons.trending_up, "PROMEDIO", "+\$7,400"),
                const SizedBox(width: 10),
                _crearTarjetaResumen(Icons.account_balance, "TOTAL AÑO", "+\$145,800"),
              ],
            ),

            const SizedBox(height: 24),

            // --- SECCIÓN 2: Lista de Ingresos ---
            const Text(
              "Historial de Ingresos",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Usamos Column en lugar de ListView para simplificar la explicación del código
            Column(
              children: [
                _crearFilaIngreso(
                    "08/10/2026",
                    "Salario",
                    Icons.work,
                    "Pago quincenal - Empresa ABC",
                    "+\$12,500.00"
                ),
                _crearFilaIngreso(
                    "05/10/2026",
                    "Freelance",
                    Icons.computer,
                    "Proyecto de diseño web",
                    "+\$8,500.00"
                ),
                _crearFilaIngreso(
                    "02/10/2026",
                    "Ventas",
                    Icons.shopping_bag,
                    "Venta de producto digital",
                    "+\$1,200.00"
                ),
              ],
            ),
          ],
        ),
      ),

      // Botón flotante (FAB) estándar en móviles para acciones principales
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Acción para abrir formulario de nuevo ingreso
        },
        backgroundColor: _acento,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text(
          "Nuevo Ingreso",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
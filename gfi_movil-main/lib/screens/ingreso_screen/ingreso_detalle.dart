import 'package:flutter/material.dart';
import 'package:gfi_movil/data/models/ingreso_model/ingreso_model.dart';

class IngresoDetalle extends StatelessWidget {
  final Datum ingreso;

  const IngresoDetalle({super.key, required this.ingreso});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalle del Ingreso"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Tarjeta de resumen de monto
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              color: const Color(0xFF1E1E1E),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: Colors.greenAccent,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Monto Registrado",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "+\$${ingreso.monto.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.greenAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tarjeta con información detallada
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _itemDetalle(
                      icon: Icons.tag,
                      label: "ID del Ingreso",
                      value: ingreso.idIngreso?.toString() ?? "Sin ID",
                    ),
                    const Divider(),
                    _itemDetalle(
                      icon: Icons.calendar_today,
                      label: "Fecha",
                      value: ingreso.fecha,
                    ),
                    const Divider(),
                    _itemDetalle(
                      icon: Icons.category,
                      label: "Categoría",
                      value: ingreso.categoria,
                    ),
                    const Divider(),
                    _itemDetalle(
                      icon: Icons.description,
                      label: "Descripción",
                      value: ingreso.descripcion,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemDetalle({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFFF9800), size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

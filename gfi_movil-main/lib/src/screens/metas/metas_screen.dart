import 'package:flutter/material.dart';

class MetasAhorroScreen extends StatelessWidget {
  const MetasAhorroScreen({super.key});
  static const orange = Color(0xFFE67E22);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: orange, size: 20),
                label: const Text('Volver al dashboard', style: TextStyle(color: orange, fontWeight: FontWeight.bold)),
              ),
            ),
            const Text('Metas de Ahorro', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
            const Text('Administra tus metas y da seguimiento a tu progreso', style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 15),
            Row(children: ['Mis Metas', 'Nueva Meta', 'Editar Meta'].map((t) => Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Text(t, style: TextStyle(color: t == 'Mis Metas' ? orange : Colors.grey, fontWeight: t == 'Mis Metas' ? FontWeight.bold : null, decoration: t == 'Mis Metas' ? TextDecoration.underline : null)),
            )).toList()),
            const SizedBox(height: 15),
            const _MetaCard('Comprar Laptop Nueva', 600, 1200, '15/12/2026'),
            const SizedBox(height: 16),
            const _MetaCard('Viaje de Vacaciones', 2250, 3000, '30/08/2026'),
          ],
        ),
      ),
    );
  }
}

class _MetaCard extends StatelessWidget {
  final String titulo, fecha;
  final double actual, total;
  const _MetaCard(this.titulo, this.actual, this.total, this.fecha);

  @override
  Widget build(BuildContext context) {
    final pct = (actual / total).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF1C1C1E), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(titulo, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const Row(children: [Icon(Icons.edit_outlined, color: Colors.grey, size: 20), SizedBox(width: 12), Icon(Icons.delete_outline, color: Colors.grey, size: 20)]),
            ],
          ),
          const SizedBox(height: 6),
          Text.rich(TextSpan(children: [
            TextSpan(text: '\$$actual ', style: const TextStyle(color: Color(0xFFE67E22), fontWeight: FontWeight.bold, fontSize: 15)),
            TextSpan(text: 'de \$$total', style: const TextStyle(color: Colors.white, fontSize: 15)),
          ])),
          Text('Fecha límite: $fecha', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 12),
          Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(value: pct, minHeight: 20, backgroundColor: const Color(0xFF2C2C2E), valueColor: const AlwaysStoppedAnimation(Color(0xFFE67E22))),
              ),
              Text('${(pct * 100).toInt()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
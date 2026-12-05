import 'package:flutter/material.dart';

// Colores del tema GFI
const Color _fondo = Color(0xFF121212);
const Color _tarjeta = Color(0xFF1E1E1E);
const Color _borde = Color(0xFF2A2A2D);
const Color _gris = Color(0xFF9E9E9E);
const Color _acento = Color(0xFFFF9800);

// Modelo simple de testimonio
class Testimonio {
  final String nombre, cargo, texto;
  final int estrellas;
  const Testimonio(this.nombre, this.cargo, this.texto, this.estrellas);
}

class TestimoniosScreen extends StatelessWidget {
  const TestimoniosScreen({super.key});

  // Lista de testimonios de ejemplo
  final List<Testimonio> _testimonios = const [
    Testimonio('María López', 'Dueña de Panadería', 'Con GFI por fin entiendo mis gastos y ya no pierdo dinero.', 5),
    Testimonio('Carlos Hernández', 'Emprendedor tech', 'Muy fácil de usar. Me ayuda mucho a separar mis gastos.', 4),
    Testimonio('Lucía Ramírez', 'Tienda de ropa', 'El control de deudas me salvó. Ya sé cuándo pagar.', 5),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        backgroundColor: _fondo,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Testimonios', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Historias reales de emprendedores que ya usan GFI.',
            style: TextStyle(color: _gris, fontSize: 14),
          ),
          const SizedBox(height: 20),
          _crearResumen(),
          const SizedBox(height: 20),
          for (final t in _testimonios) ...[
            _crearTarjeta(t),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  // Widget de resumen con promedio
  Widget _crearResumen() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _tarjeta,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borde),
      ),
      child: Row(
        children: [
          const Text('4.7', style: TextStyle(color: _acento, fontSize: 48, fontWeight: FontWeight.bold)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(
                  5,
                      (i) => Icon(i < 4 ? Icons.star : Icons.star_border, color: _acento, size: 20),
                ),
              ),
              const SizedBox(height: 4),
              Text('${_testimonios.length} testimonios', style: const TextStyle(color: _gris, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  // Widget de tarjeta de testimonio
  Widget _crearTarjeta(Testimonio t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _tarjeta,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: _acento,
                child: Text(t.nombre[0], style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.nombre, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                    Text(t.cargo.toUpperCase(), style: TextStyle(color: _acento, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              5,
                  (i) => Icon(i < t.estrellas ? Icons.star : Icons.star_border, color: _acento, size: 16),
            ),
          ),
          const SizedBox(height: 10),
          Text('"${t.texto}"', style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}
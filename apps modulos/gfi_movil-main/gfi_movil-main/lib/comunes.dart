import 'package:flutter/material.dart';

// Colores del tema GFI (usando tus colores actuales)
const Color fondo = Color(0xFF121212);
const Color tarjeta = Color(0xFF1E1E1E);
const Color borde = Color(0xFF2A2A2D);
const Color gris = Color(0xFF9E9E9E);
const Color acento = Color(0xFFFF9800);

// Widget: Caja contenedora con fondo oscuro y bordes redondeados
Widget caja(Widget hijo) {
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: tarjeta,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: borde),
    ),
    child: hijo,
  );
}

// Widget: Título grande en blanco
Widget titulo(String texto) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(
      texto,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 26,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

// Widget: Campo de texto con etiqueta
Widget campo(String etiqueta, String ejemplo, IconData? izq, IconData? der) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: const TextStyle(color: gris)),
        const SizedBox(height: 8),
        TextField(
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: ejemplo,
            prefixIcon: izq == null ? null : Icon(izq, color: gris),
            suffixIcon: der == null ? null : Icon(der, color: gris),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borde),
            ),
          ),
        ),
      ],
    ),
  );
}

// Widget: Botón naranja con icono
Widget boton(String texto, IconData icono) {
  return ElevatedButton.icon(
    onPressed: () {},
    icon: Icon(icono, color: Colors.black),
    label: Text(
      texto,
      style: const TextStyle(color: Colors.black, fontSize: 18),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: acento,
      minimumSize: const Size(double.infinity, 56),
    ),
  );
}
/// Modelo de un egreso (dinero que sale).
/// Coincide con la tabla `egresos` y con la API gfi_api/egresos.
class Egreso {
  final int? id;
  final String fecha; // Formato AAAA-MM-DD
  final String categoria;
  final String descripcion;
  final double monto;

  Egreso({
    this.id,
    required this.fecha,
    required this.categoria,
    required this.descripcion,
    required this.monto,
  });

  // Lee los datos que llegan de la API (el monto llega como texto: "5500.00")
  factory Egreso.fromJson(Map<String, dynamic> json) {
    return Egreso(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      fecha: json['fecha']?.toString() ?? '',
      categoria: json['categoria']?.toString() ?? '',
      descripcion: json['descripcion']?.toString() ?? '',
      monto: double.tryParse(json['monto']?.toString() ?? '') ?? 0,
    );
  }

  // Convierte el egreso en JSON para enviarlo a la API
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'fecha': fecha,
      'categoria': categoria,
      'descripcion': descripcion,
      'monto': monto,
    };
  }

  /// Fecha convertida a DateTime (o null si el texto no es válido)
  DateTime? get fechaComoDateTime => DateTime.tryParse(fecha);
}

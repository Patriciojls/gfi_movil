// DAM Actividad 5 — Gestión Financiera Integral, módulo de reportes

class Reporte {
  final int? id;
  final String titulo;
  final String tipo; // ingresos, egresos o balance
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final String tipoGrafica; // barras o circular
  final String observaciones;
  final DateTime? fechaCreacion;

  const Reporte({
    this.id,
    required this.titulo,
    required this.tipo,
    required this.fechaInicio,
    required this.fechaFin,
    required this.tipoGrafica,
    this.observaciones = '',
    this.fechaCreacion,
  });

  factory Reporte.fromJson(Map<String, dynamic> json) {
    return Reporte(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()),
      titulo: json['titulo']?.toString() ?? '',
      tipo: json['tipo']?.toString() ?? 'balance',
      fechaInicio: DateTime.parse(json['fecha_inicio'].toString()),
      fechaFin: DateTime.parse(json['fecha_fin'].toString()),
      tipoGrafica: json['tipo_grafica']?.toString() ?? 'barras',
      observaciones: json['observaciones']?.toString() ?? '',
      fechaCreacion: json['fecha_creacion'] != null
          ? DateTime.tryParse(json['fecha_creacion'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    String fecha(DateTime f) =>
        '${f.year}-${f.month.toString().padLeft(2, '0')}-${f.day.toString().padLeft(2, '0')}';
    return {
      'titulo': titulo,
      'tipo': tipo,
      'fecha_inicio': fecha(fechaInicio),
      'fecha_fin': fecha(fechaFin),
      'tipo_grafica': tipoGrafica,
      'observaciones': observaciones,
    };
  }
}

/// Total de una categoría dentro del resumen (una barra o una rebanada de la gráfica)
class CategoriaResumen {
  final String categoria;
  final double total;

  const CategoriaResumen({required this.categoria, required this.total});

  factory CategoriaResumen.fromJson(Map<String, dynamic> json) {
    return CategoriaResumen(
      categoria: json['categoria']?.toString() ?? '',
      total: double.tryParse(json['total']?.toString() ?? '') ?? 0,
    );
  }
}

/// Resumen que calcula la API con los ingresos y egresos del rango de fechas del reporte
class ResumenReporte {
  final double totalIngresos;
  final double totalEgresos;
  final double balance;
  final List<CategoriaResumen> categorias;

  const ResumenReporte({
    required this.totalIngresos,
    required this.totalEgresos,
    required this.balance,
    required this.categorias,
  });

  factory ResumenReporte.fromJson(Map<String, dynamic> json) {
    double numero(dynamic v) => double.tryParse(v?.toString() ?? '') ?? 0;
    final lista = json['categorias'] is List ? json['categorias'] as List : const [];
    return ResumenReporte(
      totalIngresos: numero(json['total_ingresos']),
      totalEgresos: numero(json['total_egresos']),
      balance: numero(json['balance']),
      categorias: lista
          .map((e) => CategoriaResumen.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

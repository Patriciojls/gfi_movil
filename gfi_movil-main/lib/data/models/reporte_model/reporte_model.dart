import 'dart:convert';

ReporteModel reporteModelFromJson(String str) => ReporteModel.fromJson(json.decode(str));

String reporteModelToJson(ReporteModel data) => json.encode(data.toJson());

// Respuesta de la API de reportes: {"status": "success", "data": [ ... ]}
class ReporteModel {
  final String status;
  final List<Datum> data;

  ReporteModel({
    required this.status,
    required this.data,
  });

  factory ReporteModel.fromJson(Map<String, dynamic> json) => ReporteModel(
    status: json["status"]?.toString() ?? "",
    data: json["data"] == null ? [] : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

// Un reporte (tabla reportes). El "resumen" solo llega al pedir un reporte (action=show)
class Datum {
  final int? idReporte;
  final String titulo;
  final String tipo; // ingresos, egresos o balance
  final String fechaInicio; // AAAA-MM-DD
  final String fechaFin; // AAAA-MM-DD
  final String tipoGrafica; // barras o circular
  final String observaciones;
  final Resumen? resumen;

  Datum({
    this.idReporte,
    required this.titulo,
    required this.tipo,
    required this.fechaInicio,
    required this.fechaFin,
    required this.tipoGrafica,
    required this.observaciones,
    this.resumen,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    idReporte: int.tryParse(json["id"]?.toString() ?? ""),
    titulo: json["titulo"]?.toString() ?? "",
    tipo: json["tipo"]?.toString() ?? "balance",
    fechaInicio: json["fecha_inicio"]?.toString() ?? "",
    fechaFin: json["fecha_fin"]?.toString() ?? "",
    tipoGrafica: json["tipo_grafica"]?.toString() ?? "barras",
    observaciones: json["observaciones"]?.toString() ?? "",
    resumen: json["resumen"] == null ? null : Resumen.fromJson(json["resumen"]),
  );

  Map<String, dynamic> toJson() => {
    "titulo": titulo,
    "tipo": tipo,
    "fecha_inicio": fechaInicio,
    "fecha_fin": fechaFin,
    "tipo_grafica": tipoGrafica,
    "observaciones": observaciones,
  };
}

// Totales que calcula la API con los ingresos y egresos del rango de fechas
class Resumen {
  final double totalIngresos;
  final double totalEgresos;
  final double balance;
  final List<Categoria> categorias;

  Resumen({
    required this.totalIngresos,
    required this.totalEgresos,
    required this.balance,
    required this.categorias,
  });

  factory Resumen.fromJson(Map<String, dynamic> json) => Resumen(
    totalIngresos: double.tryParse(json["total_ingresos"]?.toString() ?? "") ?? 0,
    totalEgresos: double.tryParse(json["total_egresos"]?.toString() ?? "") ?? 0,
    balance: double.tryParse(json["balance"]?.toString() ?? "") ?? 0,
    categorias: json["categorias"] == null ? [] : List<Categoria>.from(json["categorias"].map((x) => Categoria.fromJson(x))),
  );
}

// Total de una categoría (una barra o una rebanada de la gráfica)
class Categoria {
  final String categoria;
  final double total;

  Categoria({
    required this.categoria,
    required this.total,
  });

  factory Categoria.fromJson(Map<String, dynamic> json) => Categoria(
    categoria: json["categoria"]?.toString() ?? "",
    total: double.tryParse(json["total"]?.toString() ?? "") ?? 0,
  );
}

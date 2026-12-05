import 'dart:convert';

MetaModel metaModelFromJson(String str) => MetaModel.fromJson(json.decode(str));

String metaModelToJson(MetaModel data) => json.encode(data.toJson());

// Respuesta de la API de metas: {"status": "success", "data": [ ... ]}
class MetaModel {
  final String status;
  final List<Datum> data;

  MetaModel({
    required this.status,
    required this.data,
  });

  factory MetaModel.fromJson(Map<String, dynamic> json) => MetaModel(
    status: json["status"]?.toString() ?? "",
    data: json["data"] == null ? [] : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

// Una meta de ahorro (tabla metas_ahorro)
class Datum {
  final int? idMeta;
  final String titulo;
  final double actual;
  final double total;
  final String fecha; // Fecha límite, formato AAAA-MM-DD

  Datum({
    this.idMeta,
    required this.titulo,
    required this.actual,
    required this.total,
    required this.fecha,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    idMeta: int.tryParse(json["id"]?.toString() ?? ""),
    titulo: json["titulo"]?.toString() ?? "",
    actual: double.tryParse(json["actual"]?.toString() ?? "") ?? 0,
    total: double.tryParse(json["total"]?.toString() ?? "") ?? 0,
    fecha: json["fecha"]?.toString() ?? "",
  );

  Map<String, dynamic> toJson() => {
    "titulo": titulo,
    "actual": actual,
    "total": total,
    "fecha": fecha,
  };

  // Avance de la meta (0.0 a 1.0)
  double get progreso {
    if (total <= 0) return 0;
    return (actual / total).clamp(0, 1).toDouble();
  }
}

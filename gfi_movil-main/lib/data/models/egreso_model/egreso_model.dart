import 'dart:convert';

EgresoModel egresoModelFromJson(String str) => EgresoModel.fromJson(json.decode(str));

String egresoModelToJson(EgresoModel data) => json.encode(data.toJson());

// Respuesta de la API de egresos: {"status": "success", "data": [ ... ]}
class EgresoModel {
  final String status;
  final List<Datum> data;

  EgresoModel({
    required this.status,
    required this.data,
  });

  factory EgresoModel.fromJson(Map<String, dynamic> json) => EgresoModel(
    status: json["status"]?.toString() ?? "",
    data: json["data"] == null ? [] : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

// Un egreso (tabla egresos)
class Datum {
  final int? idEgreso;
  final String fecha; // Formato AAAA-MM-DD
  final String categoria;
  final String descripcion;
  final double monto;

  Datum({
    this.idEgreso,
    required this.fecha,
    required this.categoria,
    required this.descripcion,
    required this.monto,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    idEgreso: int.tryParse(json["id"]?.toString() ?? ""),
    fecha: json["fecha"]?.toString() ?? "",
    categoria: json["categoria"]?.toString() ?? "",
    descripcion: json["descripcion"]?.toString() ?? "",
    monto: double.tryParse(json["monto"]?.toString() ?? "") ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "fecha": fecha,
    "categoria": categoria,
    "descripcion": descripcion,
    "monto": monto,
  };
}

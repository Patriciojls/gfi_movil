import 'dart:convert';

IngresoModel ingresoModelFromJson(String str) => IngresoModel.fromJson(json.decode(str));

String ingresoModelToJson(IngresoModel data) => json.encode(data.toJson());

// Respuesta de la API de ingresos: {"status": "success", "data": [ ... ]}
class IngresoModel {
  final String status;
  final List<Datum> data;

  IngresoModel({
    required this.status,
    required this.data,
  });

  factory IngresoModel.fromJson(Map<String, dynamic> json) => IngresoModel(
    status: json["status"]?.toString() ?? "",
    data: json["data"] == null ? [] : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

// Un ingreso (tabla ingresos)
class Datum {
  final int? idIngreso;
  final String fecha; // Formato AAAA-MM-DD
  final String categoria;
  final String descripcion;
  final double monto;

  Datum({
    this.idIngreso,
    required this.fecha,
    required this.categoria,
    required this.descripcion,
    required this.monto,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    idIngreso: int.tryParse(json["id_ingreso"]?.toString() ?? ""),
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

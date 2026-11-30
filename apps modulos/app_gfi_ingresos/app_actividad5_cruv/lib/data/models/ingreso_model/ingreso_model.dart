import 'dart:convert';

IngresoModel ingresoModelFromJson(String str) =>
    IngresoModel.fromJson(json.decode(str));

String ingresoModelToJson(IngresoModel data) => json.encode(data.toJson());

class IngresoModel {
  final String status;
  final List<Ingreso> data;

  IngresoModel({
    required this.status,
    required this.data,
  });

  factory IngresoModel.fromJson(Map<String, dynamic> json) => IngresoModel(
        status: json["status"]?.toString() ?? "",
        data: json["data"] != null
            ? List<Ingreso>.from(json["data"].map((x) => Ingreso.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class Ingreso {
  int? idIngreso;
  String fecha;
  String categoria;
  String descripcion;
  String monto;

  Ingreso({
    this.idIngreso,
    required this.fecha,
    required this.categoria,
    required this.descripcion,
    required this.monto,
  });

  factory Ingreso.fromJson(Map<String, dynamic> json) => Ingreso(
        idIngreso: json["id_ingreso"] != null
            ? int.tryParse(json["id_ingreso"].toString())
            : null,
        fecha: json["fecha"]?.toString() ?? "",
        categoria: json["categoria"]?.toString() ?? "",
        descripcion: json["descripcion"]?.toString() ?? "",
        monto: json["monto"]?.toString() ?? "",
      );

  Map<String, dynamic> toJson() => {
        if (idIngreso != null) "id_ingreso": idIngreso,
        "fecha": fecha,
        "categoria": categoria,
        "descripcion": descripcion,
        "monto": monto,
      };
}

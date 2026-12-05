import 'dart:convert';

DeudaModel deudaModelFromJson(String str) => DeudaModel.fromJson(json.decode(str));

String deudaModelToJson(DeudaModel data) => json.encode(data.toJson());

// Respuesta de la API de deudas: {"status": "success", "data": [ ... ]}
class DeudaModel {
  final String status;
  final List<Datum> data;

  DeudaModel({
    required this.status,
    required this.data,
  });

  factory DeudaModel.fromJson(Map<String, dynamic> json) => DeudaModel(
    status: json["status"]?.toString() ?? "",
    data: json["data"] == null ? [] : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

// Una deuda (tabla deudas)
class Datum {
  final int? idDeuda;
  final String nombreDeuda;
  final double montoTotal;
  final double saldoPendiente;
  final double tasaInteresAnual;
  final double pagoMensual;
  final int mesesRestantes;
  final String fechaProximoPago; // Formato AAAA-MM-DD

  Datum({
    this.idDeuda,
    required this.nombreDeuda,
    required this.montoTotal,
    required this.saldoPendiente,
    required this.tasaInteresAnual,
    required this.pagoMensual,
    required this.mesesRestantes,
    required this.fechaProximoPago,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    idDeuda: int.tryParse(json["idDeuda"]?.toString() ?? ""),
    nombreDeuda: json["nombreDeuda"]?.toString() ?? "",
    montoTotal: double.tryParse(json["montoTotal"]?.toString() ?? "") ?? 0,
    saldoPendiente: double.tryParse(json["saldoPendiente"]?.toString() ?? "") ?? 0,
    tasaInteresAnual: double.tryParse(json["tasaInteresAnual"]?.toString() ?? "") ?? 0,
    pagoMensual: double.tryParse(json["pagoMensual"]?.toString() ?? "") ?? 0,
    mesesRestantes: int.tryParse(json["mesesRestantes"]?.toString() ?? "") ?? 0,
    fechaProximoPago: json["fechaProximoPago"]?.toString() ?? "",
  );

  // El idUsuario no se manda: la API lo toma del token
  Map<String, dynamic> toJson() => {
    "nombreDeuda": nombreDeuda,
    "montoTotal": montoTotal,
    "saldoPendiente": saldoPendiente,
    "tasaInteresAnual": tasaInteresAnual,
    "pagoMensual": pagoMensual,
    "mesesRestantes": mesesRestantes,
    "fechaProximoPago": fechaProximoPago,
  };

  // Porcentaje pagado de la deuda (0.0 a 1.0)
  double get porcentajePagado {
    if (montoTotal <= 0) return 0;
    final pagado = (montoTotal - saldoPendiente) / montoTotal;
    return pagado.clamp(0, 1).toDouble();
  }
}

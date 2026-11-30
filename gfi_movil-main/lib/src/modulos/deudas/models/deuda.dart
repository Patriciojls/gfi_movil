class Deuda {
  final int? idDeuda;
  final int idUsuario;
  final String nombreDeuda;
  final double montoTotal;
  final double saldoPendiente;
  final double tasaInteresAnual;
  final double pagoMensual;
  final int mesesRestantes;
  final String fechaProximoPago;

  Deuda({
    this.idDeuda,
    required this.idUsuario,
    required this.nombreDeuda,
    required this.montoTotal,
    required this.saldoPendiente,
    required this.tasaInteresAnual,
    required this.pagoMensual,
    required this.mesesRestantes,
    required this.fechaProximoPago,
  });

  // Lee los datos que llegan de la API y los guarda en la clase Deuda
  factory Deuda.fromJson(Map<String, dynamic> json) {
    return Deuda(
      idDeuda: json['idDeuda'],
      idUsuario: json['idUsuario'],
      nombreDeuda: json['nombreDeuda'],
      montoTotal: json['montoTotal'].toDouble(),
      saldoPendiente: json['saldoPendiente'].toDouble(),
      tasaInteresAnual: json['tasaInteresAnual'].toDouble(),
      pagoMensual: json['pagoMensual'].toDouble(),
      mesesRestantes: json['mesesRestantes'],
      fechaProximoPago: json['fechaProximoPago'],
    );
  }

  // Convierte el objeto Deuda en JSON para enviarlo a la API
  Map<String, dynamic> toJson() {
    return {
      'idUsuario': idUsuario,
      'nombreDeuda': nombreDeuda,
      'montoTotal': montoTotal,
      'saldoPendiente': saldoPendiente,
      'tasaInteresAnual': tasaInteresAnual,
      'pagoMensual': pagoMensual,
      'mesesRestantes': mesesRestantes,
      'fechaProximoPago': fechaProximoPago,
    };
  }

  // Método para calcular los meses restantes
  int calcularMesesRestantes() {
    if (pagoMensual <= 0) return 0; // Evita división entre cero
    // Divide el saldo entre el pago y redondea hacia arriba
    return (saldoPendiente / pagoMensual).ceil();
  }

  // Método para calcular la fecha del próximo pago (sumando 1 mes a la fecha actual)
  String calcularProximaFechaPago() {
    DateTime fechaActual = DateTime.now();
    DateTime proximoPago = DateTime(fechaActual.year, fechaActual.month + 1, fechaActual.day);
    return '${proximoPago.year}-${proximoPago.month.toString().padLeft(2, '0')}-${proximoPago.day.toString().padLeft(2, '0')}';
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:quickalert/quickalert.dart';
import 'package:gfi_movil/data/models/deuda_model/deuda_model.dart';
import 'package:gfi_movil/data/repositories/deuda_repository/deuda_repository.dart';

// Detalle de una deuda. Desde aquí se registran abonos (pagos parciales)
class DeudaDetalle extends StatefulWidget {
  final Datum deuda;

  const DeudaDetalle({super.key, required this.deuda});

  @override
  State<DeudaDetalle> createState() => _DeudaDetalleState();
}

class _DeudaDetalleState extends State<DeudaDetalle> {
  final DeudaRepository deudaRepo = DeudaRepository();
  final TextEditingController abonoController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    abonoController.dispose();
    super.dispose();
  }

  // Pide el monto del abono con un diálogo
  Future<void> _mostrarDialogoAbono() async {
    abonoController.clear();

    final abono = await showDialog<double>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        title: const Text("Registrar abono"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Saldo actual: \$${widget.deuda.saldoPendiente.toStringAsFixed(2)}"),
            const SizedBox(height: 16),
            TextField(
              controller: abonoController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Monto a abonar",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contextoDialogo, null),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              final monto = double.tryParse(abonoController.text.trim());
              if (monto != null && monto > 0) {
                Navigator.pop(contextoDialogo, monto);
              }
            },
            child: const Text("Pagar", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );

    if (abono != null) {
      await _procesarAbono(abono);
    }
  }

  // Resta el abono al saldo y actualiza la deuda en la API (PUT)
  Future<void> _procesarAbono(double abono) async {
    final deuda = widget.deuda;

    if (abono > deuda.saldoPendiente) {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.warning,
        title: "Abono inválido",
        text: "El abono no puede ser mayor al saldo pendiente.",
      );
      return;
    }

    final nuevoSaldo = deuda.saldoPendiente - abono;
    final hoy = DateTime.now();
    final proximo = DateTime(hoy.year, hoy.month + 1, hoy.day);

    final deudaActualizada = Datum(
      idDeuda: deuda.idDeuda,
      nombreDeuda: deuda.nombreDeuda,
      montoTotal: deuda.montoTotal,
      saldoPendiente: nuevoSaldo,
      tasaInteresAnual: deuda.tasaInteresAnual,
      pagoMensual: deuda.pagoMensual,
      mesesRestantes: deuda.pagoMensual > 0 ? (nuevoSaldo / deuda.pagoMensual).ceil() : 0,
      fechaProximoPago:
          "${proximo.year}-${proximo.month.toString().padLeft(2, '0')}-${proximo.day.toString().padLeft(2, '0')}",
    );

    setState(() {
      _isLoading = true;
    });

    final success = await deudaRepo.guardarDatos(context, deudaActualizada);

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });

    if (success) {
      // Regresar a DeudaScreen para que recargue la lista
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deuda = widget.deuda;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalle de la deuda"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tarjeta con el saldo y el avance
            Card(
              elevation: 4,
              color: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(deuda.nombreDeuda,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 12),
                    const Text("Saldo pendiente", style: TextStyle(color: Colors.white70)),
                    Text(
                      "\$${deuda.saldoPendiente.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.redAccent),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: deuda.porcentajePagado,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                      color: Colors.green,
                      backgroundColor: Colors.grey.shade800,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Pagado: ${(deuda.porcentajePagado * 100).toStringAsFixed(0)}%",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Datos de la deuda
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _itemDetalle(Icons.attach_money, "Monto total", "\$${deuda.montoTotal.toStringAsFixed(2)}"),
                    const Divider(),
                    _itemDetalle(Icons.percent, "Tasa de interés anual", "${deuda.tasaInteresAnual}%"),
                    const Divider(),
                    _itemDetalle(Icons.payments, "Pago mensual", "\$${deuda.pagoMensual.toStringAsFixed(2)}"),
                    const Divider(),
                    _itemDetalle(Icons.hourglass_bottom, "Meses restantes", "${deuda.mesesRestantes}"),
                    const Divider(),
                    _itemDetalle(Icons.calendar_today, "Próximo pago", deuda.fechaProximoPago),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _isLoading
                ? const SpinKitWave(color: Color(0xFFFF9800), size: 30)
                : ElevatedButton.icon(
                    onPressed: deuda.saldoPendiente > 0 ? _mostrarDialogoAbono : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    icon: const Icon(Icons.add_card),
                    label: Text(deuda.saldoPendiente > 0 ? "Registrar abono" : "Deuda liquidada"),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _itemDetalle(IconData icono, String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icono, color: const Color(0xFFFF9800)),
          const SizedBox(width: 14),
          Expanded(child: Text(etiqueta, style: TextStyle(color: Colors.grey.shade500))),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

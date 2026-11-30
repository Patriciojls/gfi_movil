import 'package:flutter/material.dart';
import '../data/models/deuda.dart';
import '../data/repositories/deudas_repository.dart';

class DetalleDeudaScreen extends StatefulWidget {
  final Deuda deuda;
  final VoidCallback onDeudaActualizada;

  const DetalleDeudaScreen({
    super.key,
    required this.deuda,
    required this.onDeudaActualizada,
  });

  @override
  State<DetalleDeudaScreen> createState() => _DetalleDeudaScreenState();
}

class _DetalleDeudaScreenState extends State<DetalleDeudaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repository = DeudasRepository();
  final _abonoController = TextEditingController(); // Controlador para el monto del abono
  bool _editando = false;
  bool _guardando = false;

  late TextEditingController _nombreController;
  late TextEditingController _saldoController;
  late TextEditingController _pagoController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.deuda.nombreDeuda);
    _saldoController =
        TextEditingController(text: widget.deuda.saldoPendiente.toString());
    _pagoController =
        TextEditingController(text: widget.deuda.pagoMensual.toString());
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _saldoController.dispose();
    _pagoController.dispose();
    _abonoController.dispose();
    super.dispose();
  }

  // Función que abre el diálogo para registrar un abono
  Future<void> _mostrarDialogoAbono() async {
    _abonoController.clear();

    final abono = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar Abono'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Saldo actual: \$${widget.deuda.saldoPendiente.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _abonoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Monto a abonar',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              final monto = double.tryParse(_abonoController.text);
              if (monto != null && monto > 0) {
                Navigator.pop(context, monto);
              }
            },
            child: const Text('Pagar', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );

    if (abono != null) {
      _procesarAbono(abono);
    }
  }

  // Función que procesa el abono y actualiza la deuda
  Future<void> _procesarAbono(double montoAbono) async {
    if (montoAbono > widget.deuda.saldoPendiente) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El abono no puede ser mayor al saldo pendiente'),
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    // Lógica de negocio: recalcular saldo y meses
    final nuevoSaldo = widget.deuda.saldoPendiente - montoAbono;
    final nuevoPagoMensual = widget.deuda.pagoMensual;

    int nuevosMeses = 0;
    if (nuevoPagoMensual > 0) {
      nuevosMeses = (nuevoSaldo / nuevoPagoMensual).ceil();
    }

    final deudaActualizada = Deuda(
      idUsuario: widget.deuda.idUsuario,
      nombreDeuda: widget.deuda.nombreDeuda,
      montoTotal: widget.deuda.montoTotal,
      saldoPendiente: nuevoSaldo,
      tasaInteresAnual: widget.deuda.tasaInteresAnual,
      pagoMensual: nuevoPagoMensual,
      mesesRestantes: nuevosMeses,
      fechaProximoPago: widget.deuda.calcularProximaFechaPago(),
    );

    try {
      await _repository.actualizarDeuda(
        widget.deuda.idDeuda!,
        deudaActualizada,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Abono de \$${montoAbono.toStringAsFixed(2)} registrado. Nuevo saldo: \$${nuevoSaldo.toStringAsFixed(2)}',
            ),
          ),
        );
        widget.onDeudaActualizada();
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al registrar abono: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  Future<void> _guardarCambios() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _guardando = true;
      });

      final deudaActualizada = Deuda(
        idUsuario: widget.deuda.idUsuario,
        nombreDeuda: _nombreController.text,
        montoTotal: widget.deuda.montoTotal,
        saldoPendiente: double.parse(_saldoController.text),
        tasaInteresAnual: widget.deuda.tasaInteresAnual,
        pagoMensual: double.parse(_pagoController.text),
        mesesRestantes: widget.deuda.mesesRestantes,
        fechaProximoPago: widget.deuda.fechaProximoPago,
      );

      try {
        await _repository.actualizarDeuda(
          widget.deuda.idDeuda!,
          deudaActualizada,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Deuda actualizada correctamente')),
          );
          setState(() {
            _editando = false;
          });
          widget.onDeudaActualizada();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al actualizar: $e')),
          );
        }
      } finally {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  Future<void> _confirmarEliminacion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar deuda?'),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${widget.deuda.nombreDeuda}"? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await _repository.eliminarDeuda(widget.deuda.idDeuda!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Deuda eliminada correctamente')),
          );
          widget.onDeudaActualizada();
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al eliminar: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Deuda'),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_editando ? Icons.save : Icons.edit),
            onPressed: () {
              if (_editando) {
                _guardarCambios();
              } else {
                setState(() {
                  _editando = true;
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _confirmarEliminacion,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Información de la deuda',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),
                      _campoInfo(
                        'Monto total',
                        '\$${widget.deuda.montoTotal.toStringAsFixed(2)}',
                      ),
                      _campoInfo(
                        'Saldo pendiente',
                        '\$${widget.deuda.saldoPendiente.toStringAsFixed(2)}',
                      ),
                      _campoInfo(
                        'Tasa de interés anual',
                        '${widget.deuda.tasaInteresAnual}%',
                      ),
                      _campoInfo(
                        'Pago mensual',
                        '\$${widget.deuda.pagoMensual.toStringAsFixed(2)}',
                      ),
                      _campoInfo(
                        'Meses restantes',
                        '${widget.deuda.mesesRestantes} meses',
                      ),
                      _campoInfo('Próximo pago', widget.deuda.fechaProximoPago),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Botón grande para registrar abono
              ElevatedButton.icon(
                onPressed: _guardando ? null : _mostrarDialogoAbono,
                icon: const Icon(Icons.payment),
                label: const Text('Registrar Abono / Pago'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_editando) ...[
                const Text(
                  'Editar información',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la deuda',
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.isEmpty) {
                      return 'Ingresa el nombre';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _saldoController,
                  decoration: const InputDecoration(
                    labelText: 'Saldo pendiente',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (valor) {
                    if (valor == null || valor.isEmpty) {
                      return 'Ingresa el saldo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _pagoController,
                  decoration: const InputDecoration(
                    labelText: 'Pago mensual',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (valor) {
                    if (valor == null || valor.isEmpty) {
                      return 'Ingresa el pago mensual';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _guardando ? null : _guardarCambios,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade900,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _guardando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'Guardar Cambios',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _campoInfo(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: const TextStyle(color: Colors.grey)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
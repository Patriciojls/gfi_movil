import 'package:flutter/material.dart';
import '../models/deuda.dart';
import '../repositories/deudas_repository.dart';

class RegistroDeudaScreen extends StatefulWidget {
  const RegistroDeudaScreen({super.key});

  @override
  State<RegistroDeudaScreen> createState() => _RegistroDeudaScreenState();
}

class _RegistroDeudaScreenState extends State<RegistroDeudaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repository = DeudasRepository();
  bool _guardando = false;
  int _mesesCalculados = 0; // Variable para guardar los meses calculados

  // Controladores para los campos de texto
  final _nombreController = TextEditingController();
  final _montoController = TextEditingController();
  final _saldoController = TextEditingController();
  final _tasaController = TextEditingController();
  final _pagoController = TextEditingController();
  final _mesesController = TextEditingController();
  final _fechaController = TextEditingController();

  @override
  void dispose() {
    _nombreController.dispose();
    _montoController.dispose();
    _saldoController.dispose();
    _tasaController.dispose();
    _pagoController.dispose();
    _mesesController.dispose();
    _fechaController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Sugerir automáticamente la fecha de hoy más un mes
    final hoy = DateTime.now();
    final proximoPago = DateTime(hoy.year, hoy.month + 1, hoy.day);
    _fechaController.text =
    '${proximoPago.year}-${proximoPago.month.toString().padLeft(2, '0')}-${proximoPago.day.toString().padLeft(2, '0')}';
  }

  // Función que recalcula los meses cada vez que cambia el monto o el pago
  void _recalcularMeses() {
    final monto = double.tryParse(_montoController.text) ?? 0;
    final pago = double.tryParse(_pagoController.text) ?? 0;

    if (pago > 0 && monto > 0) {
      final meses = (monto / pago).ceil();
      setState(() {
        _mesesCalculados = meses;
        _mesesController.text = meses.toString();
      });
    } else {
      setState(() {
        _mesesCalculados = 0;
        _mesesController.text = '';
      });
    }
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (fecha != null) {
      setState(() {
        _fechaController.text =
        '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _guardarDeuda() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _guardando = true;
      });

      final nuevaDeuda = Deuda(
        idUsuario: 1,
        nombreDeuda: _nombreController.text,
        montoTotal: double.parse(_montoController.text),
        saldoPendiente: double.parse(_saldoController.text),
        tasaInteresAnual: double.parse(_tasaController.text),
        pagoMensual: double.parse(_pagoController.text),
        mesesRestantes:
        _mesesCalculados > 0 ? _mesesCalculados : (int.tryParse(_mesesController.text) ?? 0),
        fechaProximoPago: _fechaController.text,
      );

      try {
        await _repository.crearDeuda(nuevaDeuda);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Deuda registrada correctamente')),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al registrar: $e')),
          );
        }
      } finally {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Deuda'),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la deuda',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Ingresa el nombre de la deuda';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(
                  labelText: 'Monto total',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                onChanged: (valor) => _recalcularMeses(),
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Ingresa el monto total';
                  }
                  if (double.tryParse(valor) == null) {
                    return 'Ingresa un número válido';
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
                  prefixIcon: Icon(Icons.account_balance),
                ),
                keyboardType: TextInputType.number,
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Ingresa el saldo pendiente';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tasaController,
                decoration: const InputDecoration(
                  labelText: 'Tasa de interés anual (%)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.percent),
                ),
                keyboardType: TextInputType.number,
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Ingresa la tasa de interés';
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
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                keyboardType: TextInputType.number,
                onChanged: (valor) => _recalcularMeses(),
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Ingresa el pago mensual';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mesesController,
                decoration: const InputDecoration(
                  labelText: 'Meses restantes (calculado automáticamente)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.date_range),
                ),
                readOnly: true, // ← Esta línea hace que no se pueda editar
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Primero ingresa el monto y el pago mensual';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fechaController,
                decoration: const InputDecoration(
                  labelText: 'Fecha de próximo pago',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.event),
                ),
                readOnly: true,
                onTap: _seleccionarFecha,
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Selecciona una fecha';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Aquí se muestra el resultado del cálculo automático
              if (_mesesCalculados > 0)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0x1AFF9800),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0x66FF9800)),
                  ),
                  child: Text(
                    'Tiempo estimado para pagar: $_mesesCalculados meses',
                    style: TextStyle(
                      color: const Color(0xFFFF9800),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ElevatedButton(
                onPressed: _guardando ? null : _guardarDeuda,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9800),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _guardando
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  'Guardar Deuda',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
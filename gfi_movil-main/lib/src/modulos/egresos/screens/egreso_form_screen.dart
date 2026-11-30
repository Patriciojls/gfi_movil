import 'package:flutter/material.dart';
import '../models/egreso.dart';
import '../repositories/egresos_repository.dart';

// Colores del tema GFI
const Color _acento = Color(0xFFFF9800);

/// Categorías disponibles para un egreso
const List<String> categoriasEgreso = [
  'Renta',
  'Comida',
  'Transporte',
  'Servicios',
  'Entretenimiento',
  'Salud',
  'Educación',
  'Otros',
];

/// Formulario para registrar un egreso nuevo o editar uno existente.
/// Regresa `true` a la pantalla anterior si se guardó correctamente.
class EgresoFormScreen extends StatefulWidget {
  final Egreso? egreso; // null = nuevo egreso

  const EgresoFormScreen({super.key, this.egreso});

  @override
  State<EgresoFormScreen> createState() => _EgresoFormScreenState();
}

class _EgresoFormScreenState extends State<EgresoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repositorio = EgresosRepository();
  final _descripcionCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  final _fechaCtrl = TextEditingController();
  String? _categoria;
  bool _guardando = false;

  bool get _esEdicion => widget.egreso != null;

  @override
  void initState() {
    super.initState();
    final egreso = widget.egreso;
    if (egreso != null) {
      _descripcionCtrl.text = egreso.descripcion;
      _montoCtrl.text = egreso.monto.toStringAsFixed(2);
      _fechaCtrl.text = egreso.fecha;
      // Si la categoría guardada no está en la lista, se usa "Otros"
      _categoria = categoriasEgreso.contains(egreso.categoria) ? egreso.categoria : 'Otros';
    } else {
      _fechaCtrl.text = _formatearFecha(DateTime.now());
    }
  }

  @override
  void dispose() {
    _descripcionCtrl.dispose();
    _montoCtrl.dispose();
    _fechaCtrl.dispose();
    super.dispose();
  }

  // Convierte una fecha a texto AAAA-MM-DD (el formato que pide la API)
  String _formatearFecha(DateTime fecha) {
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '${fecha.year}-$mes-$dia';
  }

  Future<void> _seleccionarFecha() async {
    final seleccionada = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_fechaCtrl.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (seleccionada != null) {
      setState(() => _fechaCtrl.text = _formatearFecha(seleccionada));
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final egreso = Egreso(
      id: widget.egreso?.id,
      fecha: _fechaCtrl.text.trim(),
      categoria: _categoria!,
      descripcion: _descripcionCtrl.text.trim(),
      monto: double.parse(_montoCtrl.text.trim()),
    );

    try {
      final mensaje = _esEdicion
          ? await _repositorio.actualizarEgreso(egreso)
          : await _repositorio.crearEgreso(egreso);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  InputDecoration _decoracion(String etiqueta, IconData icono) {
    return InputDecoration(
      labelText: etiqueta,
      prefixIcon: Icon(icono, color: _acento),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Egreso' : 'Nuevo Egreso'),
        backgroundColor: _acento,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Descripción
              TextFormField(
                controller: _descripcionCtrl,
                maxLength: 150,
                decoration: _decoracion('Descripción', Icons.description),
                validator: (valor) => (valor == null || valor.trim().isEmpty)
                    ? 'La descripción es obligatoria'
                    : null,
              ),
              const SizedBox(height: 8),

              // Categoría
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: _decoracion('Categoría', Icons.category),
                items: categoriasEgreso
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (valor) => setState(() => _categoria = valor),
                validator: (valor) => valor == null ? 'Seleccione una categoría' : null,
              ),
              const SizedBox(height: 16),

              // Monto
              TextFormField(
                controller: _montoCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoracion('Monto', Icons.attach_money),
                validator: (valor) {
                  final monto = double.tryParse(valor?.trim() ?? '');
                  if (monto == null) return 'Ingrese un monto válido';
                  if (monto <= 0) return 'El monto debe ser mayor a 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Fecha (se elige con el calendario)
              TextFormField(
                controller: _fechaCtrl,
                readOnly: true,
                onTap: _seleccionarFecha,
                decoration: _decoracion('Fecha', Icons.calendar_today),
                validator: (valor) => (valor == null || valor.isEmpty)
                    ? 'Seleccione una fecha'
                    : null,
              ),
              const SizedBox(height: 24),

              // Botón guardar
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _guardando ? null : _guardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _acento,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  icon: _guardando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(_esEdicion ? 'Actualizar Egreso' : 'Guardar Egreso'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

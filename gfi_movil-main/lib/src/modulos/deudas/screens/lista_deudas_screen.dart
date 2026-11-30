import 'package:flutter/material.dart';
import '../models/deuda.dart';
import '../repositories/deudas_repository.dart';
import 'registro_deuda_screen.dart';
import 'detalle_deuda_screen.dart';

class ListaDeudasScreen extends StatefulWidget {
  const ListaDeudasScreen({super.key});

  @override
  State<ListaDeudasScreen> createState() => _ListaDeudasScreenState();
}

class _ListaDeudasScreenState extends State<ListaDeudasScreen> {
  final DeudasRepository _repository = DeudasRepository();
  List<Deuda> _deudas = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDeudas();
  }

  Future<void> _cargarDeudas() async {
    setState(() {
      _cargando = true;
    });

    try {
      final deudas = await _repository.obtenerDeudas();
      setState(() {
        _deudas = deudas;
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _cargando = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar las deudas: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Deudas'),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _deudas.isEmpty
          ? const Center(
        child: Text(
          'No tienes deudas registradas.\nPresiona + para agregar una.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _deudas.length,
        itemBuilder: (context, index) {
          final deuda = _deudas[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: const Color(0x33FF9800),
                child: Icon(
                  Icons.money_off,
                  color: const Color(0xFFFF9800),
                ),
              ),
              title: Text(
                deuda.nombreDeuda,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text('Saldo pendiente: \$${deuda.saldoPendiente.toStringAsFixed(2)}'),
                  Text('Pago mensual: \$${deuda.pagoMensual.toStringAsFixed(2)}'),
                  Text('Próximo pago: ${deuda.fechaProximoPago}'),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetalleDeudaScreen(
                      deuda: deuda,
                      onDeudaActualizada: _cargarDeudas,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RegistroDeudaScreen(),
            ),
          );
          if (resultado == true) {
            _cargarDeudas();
          }
        },
        backgroundColor: const Color(0xFFFF9800),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
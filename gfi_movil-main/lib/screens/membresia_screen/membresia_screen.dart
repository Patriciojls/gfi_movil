import 'package:flutter/material.dart';
import 'package:gfi_movil/config/estilos_gfi.dart';

class MembresiaScreen extends StatelessWidget {
  const MembresiaScreen({super.key});

  // Widget: Tarjeta de plan (Ver Plan)
  Widget tarjetaPlan(String titulo, String precio, IconData icono) {
    return caja(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, color: acento, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      precio,
                      style: const TextStyle(color: gris, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Lista de beneficios
          for (int i = 0; i < 4; i++) ...[
            Row(
              children: [
                Icon(Icons.check, color: acento, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Beneficios de la membresía',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          // Botón Eliminar
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.delete_outline, color: gris),
            label: const Text(
              'Eliminar',
              style: TextStyle(color: gris, fontSize: 14),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
              side: const BorderSide(color: borde),
            ),
          ),
        ],
      ),
    );
  }

  // Widget: Tarjeta de plan simplificada (Contratar Plan)
  Widget planSimple(String titulo, String descripcion, String precio, IconData icono) {
    return caja(
      Row(
        children: [
          Icon(icono, color: acento, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  descripcion,
                  style: const TextStyle(color: gris, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            precio,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: fondo,
        appBar: AppBar(
          backgroundColor: fondo,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Suscripción y Facturación',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Administra tu membresía actual y tus fiscales.',
                style: TextStyle(color: gris, fontSize: 12),
              ),
            ],
          ),
          bottom: const TabBar(
            labelColor: acento,
            unselectedLabelColor: gris,
            indicatorColor: acento,
            tabs: [
              Tab(text: 'Ver Plan'),
              Tab(text: 'Contratar Plan'),
              Tab(text: 'Facturación'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // PESTAÑA 1: Ver Plan
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 12),
                tarjetaPlan('Plan Premium', '\$00/mes', Icons.workspace_premium),
                tarjetaPlan('Plan Básico', '\$00/mes', Icons.verified_user),
              ],
            ),

            // PESTAÑA 2: Contratar Plan
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 12),
                // Alerta
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: tarjeta,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: acento),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: acento, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Alerta sobre el estado del plan seleccionado',
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Planes
                planSimple(
                  'Plan Básico',
                  'Administra tu membresía actual y tus fiscales.',
                  '\$00/mes',
                  Icons.workspace_premium,
                ),
                planSimple(
                  'Plan Premium',
                  'Administra tu membresía actual y tus fiscales.',
                  '\$00/mes',
                  Icons.star_outline,
                ),
                const SizedBox(height: 24),
                // Método de pago
                const Text(
                  'Método de pago',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: tarjeta,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borde),
                  ),
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: null,
                    dropdownColor: tarjeta,
                    decoration: const InputDecoration(
                      hintText: 'Seleccionar método de pago',
                      hintStyle: TextStyle(color: gris, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.keyboard_arrow_down, color: gris),
                    items: const [
                      DropdownMenuItem(value: 'tarjeta', child: Text('Tarjeta de crédito/débito', style: TextStyle(color: Colors.white))),
                      DropdownMenuItem(value: 'paypal', child: Text('PayPal', style: TextStyle(color: Colors.white))),
                      DropdownMenuItem(value: 'transferencia', child: Text('Transferencia bancaria', style: TextStyle(color: Colors.white))),
                    ],
                    onChanged: (value) {},
                  ),
                ),
                const SizedBox(height: 20),
                // Botón contratar
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.credit_card, color: Colors.black),
                  label: const Text(
                    'Contratar/ Actualizar plan',
                    style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: acento,
                    minimumSize: const Size(double.infinity, 52),
                  ),
                ),
              ],
            ),

            // PESTAÑA 3: Facturación
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 12),
                caja(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.description, color: acento, size: 28),
                          const SizedBox(width: 12),
                          const Text(
                            'Datos fiscales',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      campo('RFC', 'Ej. ABC123456789', null, null),
                      campo('Razón Social o Nombre Completo', 'Ej. Ejemplo S.A. de C.V', null, null),
                      campo('Dirección Fiscal (Calle, Número, C.P, etc..)', 'Ej. Av. Insurgentes Sur 123, Col. Roma, C.P. 06700', null, null),
                      campo('Regimen Fiscal', 'Selecciona un régimen fiscal', null, Icons.keyboard_arrow_down),
                      campo('Uso de CFDI', 'Selecciona un uso de CFDI', null, Icons.keyboard_arrow_down),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {},
                              child: const Text(
                                'Limpiar campos',
                                style: TextStyle(color: Colors.white, fontSize: 14),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 48),
                                side: const BorderSide(color: borde),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.save, color: Colors.black),
                              label: const Text(
                                'Guardar datos',
                                style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: acento,
                                minimumSize: const Size(0, 48),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
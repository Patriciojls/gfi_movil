import 'package:flutter/material.dart';
import '../../../comunes.dart'; // Importa el archivo común

class DeudasScreen extends StatelessWidget {
  const DeudasScreen({super.key});

  // Widget auxiliar: Muestra un dato pequeño (título + valor)
  Widget dato(String t, String v) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t, style: const TextStyle(color: gris, fontSize: 12)),
          Text(v, style: const TextStyle(color: Colors.white, fontSize: 17)),
        ],
      ),
    );
  }

  // Widget auxiliar: Tarjeta de una deuda
  Widget deuda(String nombre, String banco, IconData icono, String monto, String saldo, String tasa) {
    return caja(
      Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icono, color: acento, size: 32),
            title: Text(
              nombre,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(banco, style: const TextStyle(color: gris)),
            trailing: const Icon(Icons.chevron_right, color: gris),
          ),
          Row(
            children: [
              dato("Monto total", monto),
              dato("Saldo pendiente", saldo),
              dato("Tasa de interés", tasa),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: 1, // Empieza en "Mis Deudas"
      child: Scaffold(
        backgroundColor: fondo,
        appBar: AppBar(
          backgroundColor: fondo,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "Deudas",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            labelColor: acento,
            unselectedLabelColor: gris,
            indicatorColor: acento,
            tabs: [
              Tab(text: "Registrar"),
              Tab(text: "Mis Deudas"),
              Tab(text: "Registrar Pago"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // PESTAÑA 1: Registrar nueva deuda
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                caja(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titulo("Registrar nueva deuda"),
                      campo("NOMBRE DE LA DEUDA", "Ej. Renta, préstamo, etc.", null, null),
                      campo("MONTO TOTAL", "Ej. \$5,000", null, null),
                      campo("TASA DE INTERÉS ANUAL (%)", "Ej. 12", null, null),
                      campo("PAGO MENSUAL", "Ej. \$500", null, null),
                      campo(
                        "FECHA DE REGISTRO",
                        "Selecciona una fecha",
                        null,
                        Icons.calendar_today,
                      ),
                      boton("Guardar deuda", Icons.save),
                    ],
                  ),
                ),
              ],
            ),

            // PESTAÑA 2: Mis Deudas
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                titulo("Mis Deudas"),
                deuda(
                  "Préstamo personal",
                  "Banco Azteca",
                  Icons.person,
                  "\$5,000",
                  "\$3,200",
                  "12%",
                ),
                deuda(
                  "Tarjeta de crédito",
                  "BBVA",
                  Icons.credit_card,
                  "\$8,000",
                  "\$6,450",
                  "18%",
                ),
                deuda(
                  "Compra a meses",
                  "Liverpool",
                  Icons.shopping_cart,
                  "\$4,500",
                  "\$2,300",
                  "15%",
                ),
                deuda(
                  "Préstamo familiar",
                  "Familiar",
                  Icons.group,
                  "\$2,000",
                  "\$1,200",
                  "0%",
                ),
              ],
            ),

            // PESTAÑA 3: Registrar Pago
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                caja(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titulo("Registrar Pago"),
                      campo(
                        "SELECCIONA LA DEUDA",
                        "Elige una deuda",
                        null,
                        Icons.keyboard_arrow_down,
                      ),
                      campo(
                        "MONTO DEL PAGO",
                        "Ej. \$1,000",
                        Icons.monetization_on,
                        null,
                      ),
                      campo(
                        "FECHA DEL PAGO",
                        "Selecciona la fecha",
                        Icons.calendar_today,
                        Icons.keyboard_arrow_down,
                      ),
                      campo(
                        "MÉTODO DE PAGO",
                        "Selecciona un método",
                        Icons.credit_card,
                        Icons.keyboard_arrow_down,
                      ),
                      campo(
                        "NOTA (OPCIONAL)",
                        "Ej. Pago de la quincena",
                        Icons.edit,
                        null,
                      ),
                      boton("Registrar pago", Icons.credit_card),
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
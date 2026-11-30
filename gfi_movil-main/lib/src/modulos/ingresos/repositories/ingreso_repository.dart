import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gfi_movil/src/modulos/ingresos/models/ingreso_model.dart';
import 'package:http/http.dart' as http;
import 'package:gfi_movil/src/config/api_config.dart';
import 'package:quickalert/quickalert.dart';

class IngresoRepository {
  // Endpoint de la API de ingresos
  // La dirección se toma de ApiConfig (lib/src/config/api_config.dart)
  final String url = ApiConfig.ingresos;

  // Método que permite obtener todos los ingresos por medio de la API
  Future<IngresoModel> getAllIngresos() async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return IngresoModel.fromJson(json.decode(response.body));
    } else {
      throw Exception("Error al obtener los ingresos: ${response.statusCode}");
    }
  }

  // Método que permite eliminar un ingreso por medio de la API
  Future<bool> deleteIngreso(BuildContext context, int id) async {
    bool isEliminado = false;

    await QuickAlert.show(
      context: context,
      type: QuickAlertType.confirm,
      title: "Eliminar ingreso",
      text: "¿Desea eliminar este ingreso?",
      confirmBtnText: "Sí",
      cancelBtnText: "Cancelar",
      confirmBtnColor: Colors.red,
      onConfirmBtnTap: () {
        isEliminado = true;
        Navigator.of(context).pop();
      },
      onCancelBtnTap: () {
        isEliminado = false;
        Navigator.of(context).pop();
      },
    );

    if (!isEliminado) {
      return false;
    }

    try {
      final response = await http.delete(Uri.parse("$url?id_ingreso=$id"));

      if (!context.mounted) {
        return false;
      }

      if (response.statusCode == 200) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.success,
          title: "Eliminación exitosa",
          text: "El ingreso ha sido eliminado correctamente.",
          confirmBtnColor: Colors.green,
        );
        return true;
      } else {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: "Error",
          text: "No se pudo eliminar el ingreso.",
          confirmBtnColor: Colors.red,
        );
        return false;
      }
    } catch (e) {
      if (!context.mounted) {
        return false;
      }

      await QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: "Error",
        text: "Error de conexión: $e",
        confirmBtnColor: Colors.red,
      );
      return false;
    }
  }

  // Método que permite la creación o actualización de datos de un ingreso
  Future<bool> guardarDatos(BuildContext context, Ingreso ingreso) async {
    bool esCreacion = ingreso.idIngreso == null;

    try {
      final response = await (esCreacion
          ? http.post(
              Uri.parse(url),
              headers: {"Content-Type": "application/json"},
              body: jsonEncode(ingreso.toJson()),
            )
          : http.put(
              Uri.parse("$url?id_ingreso=${ingreso.idIngreso}"),
              headers: {"Content-Type": "application/json"},
              body: jsonEncode(ingreso.toJson()),
            ));

      if (!context.mounted) {
        return false;
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.success,
          title: esCreacion ? "Ingreso registrado" : "Ingreso actualizado",
          text: esCreacion
              ? "El ingreso ha sido registrado correctamente."
              : "Los datos del ingreso han sido actualizados correctamente.",
          confirmBtnColor: Colors.green,
        );
        return true;
      } else {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: esCreacion ? "Error al registrar" : "Error al actualizar",
          text: "No se pudo realizar la operación.",
          confirmBtnColor: Colors.red,
        );
        return false;
      }
    } catch (e) {
      if (!context.mounted) {
        return false;
      }

      await QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: "Error",
        text: "Error de conexión: $e",
        confirmBtnColor: Colors.red,
      );
      return false;
    }
  }
}

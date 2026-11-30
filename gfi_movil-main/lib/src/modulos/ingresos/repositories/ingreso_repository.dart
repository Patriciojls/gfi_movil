import 'package:flutter/material.dart';
import 'package:gfi_movil/src/modulos/ingresos/models/ingreso_model.dart';
import 'package:gfi_movil/src/config/api_cliente.dart';
import 'package:quickalert/quickalert.dart';

class IngresoRepository {
  // Las peticiones van a route.php?controller=ingresos (con token JWT, ver ApiCliente)

  // Método que permite obtener todos los ingresos por medio de la API
  Future<IngresoModel> getAllIngresos() async {
    final r = await ApiCliente.enviar('GET', 'ingresos', 'index');
    if (r.ok) {
      return IngresoModel.fromJson(r.cuerpo);
    }
    throw ApiException(r.codigo,
        r.mensaje.isEmpty ? "Error al obtener los ingresos: ${r.codigo}" : r.mensaje);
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
      final r = await ApiCliente.enviar('DELETE', 'ingresos', 'delete', id: id);

      if (!context.mounted) {
        return false;
      }

      if (r.ok) {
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
          text: r.mensaje.isEmpty ? "No se pudo eliminar el ingreso." : r.mensaje,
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
      final r = await (esCreacion
          ? ApiCliente.enviar('POST', 'ingresos', 'create', datos: ingreso.toJson())
          : ApiCliente.enviar('PUT', 'ingresos', 'update',
              id: ingreso.idIngreso, datos: ingreso.toJson()));

      if (!context.mounted) {
        return false;
      }

      if (r.ok) {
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
          text: r.mensaje.isEmpty ? "No se pudo realizar la operación." : r.mensaje,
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

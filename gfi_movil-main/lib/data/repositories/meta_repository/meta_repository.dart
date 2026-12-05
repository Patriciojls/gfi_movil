import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quickalert/quickalert.dart';
import 'package:gfi_movil/config/api_config.dart';
import 'package:gfi_movil/data/models/meta_model/meta_model.dart';

class MetaRepository {
  // Las peticiones van a route.php?controller=metas con el token JWT en los headers

  // Método futuro que permitirá obtener todas las metas de ahorro del usuario por medio de la API
  Future<MetaModel> getAllMetas() async {
    final response = await http.get(
      ApiConfig.url("metas", "index"),
      headers: await ApiConfig.headers(),
    );

    if (response.statusCode == 200) {
      return MetaModel.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      // Token vencido o inválido: se regresa al login
      await ApiConfig.sesionExpirada();
      throw Exception("La sesión expiró.");
    } else {
      throw Exception(ApiConfig.mensaje(response.body, "Error al obtener las metas de ahorro: ${response.statusCode}"));
    }
  }

  // Método futuro que permitirá eliminar una meta por medio de la API
  Future<bool> deleteMeta(BuildContext context, int id) async {
    bool isEliminado = false;

    await QuickAlert.show(
      context: context,
      type: QuickAlertType.confirm,
      title: "Eliminar meta",
      text: "¿Desea eliminar esta meta?",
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
      final response = await http.delete(
        ApiConfig.url("metas", "delete", id),
        headers: await ApiConfig.headers(),
      );

      if (response.statusCode == 401) {
        await ApiConfig.sesionExpirada();
        return false;
      }

      if (!context.mounted) {
        return false;
      }

      if (response.statusCode == 200) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.success,
          title: "Eliminación exitosa",
          text: "La meta ha sido eliminada correctamente.",
          confirmBtnColor: Colors.green,
        );
        return true;
      } else {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: "Error",
          text: ApiConfig.mensaje(response.body, "No se pudo eliminar la meta."),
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
        text: "No se pudo conectar con el servidor.",
        confirmBtnColor: Colors.red,
      );
      return false;
    }
  }

  // Método futuro que permitirá la creación y/o actualización de una meta por medio de la API
  Future<bool> guardarDatos(BuildContext context, Datum meta) async {
    bool esCreacion = meta.idMeta == null;

    try {
      final response = await (esCreacion
          ? http.post(
              ApiConfig.url("metas", "create"),
              headers: await ApiConfig.headers(),
              body: jsonEncode(meta.toJson()),
            )
          : http.put(
              ApiConfig.url("metas", "update", meta.idMeta),
              headers: await ApiConfig.headers(),
              body: jsonEncode(meta.toJson()),
            ));

      if (response.statusCode == 401) {
        await ApiConfig.sesionExpirada();
        return false;
      }

      if (!context.mounted) {
        return false;
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.success,
          title: esCreacion ? "Meta registrada" : "Meta actualizada",
          text: esCreacion
              ? "La meta ha sido registrada correctamente."
              : "Los datos de la meta han sido actualizados correctamente.",
          confirmBtnColor: Colors.green,
        );
        return true;
      }

      // Switch que servirá para detectar el código HTTP cuando no sea 200/201
      switch (response.statusCode) {
        // Cuando los datos enviados no pasan las validaciones de la API
        case 400:
          await QuickAlert.show(
            context: context,
            type: QuickAlertType.warning,
            title: "Datos incorrectos",
            text: ApiConfig.mensaje(response.body, "Verifica que todos los campos sean correctos."),
            confirmBtnText: "Aceptar",
          );
          break;

        // Cuando el registro no existe o no pertenece al usuario
        case 404:
          await QuickAlert.show(
            context: context,
            type: QuickAlertType.warning,
            title: "No encontrado",
            text: ApiConfig.mensaje(response.body, "La meta no existe."),
            confirmBtnText: "Aceptar",
          );
          break;

        // Cuando surja otro código HTTP (por ejemplo 500, error del servidor)
        default:
          await QuickAlert.show(
            context: context,
            type: QuickAlertType.error,
            title: esCreacion ? "Error al registrar" : "Error al actualizar",
            text: ApiConfig.mensaje(response.body, "No se pudo realizar la operación. Código HTTP: ${response.statusCode}"),
            confirmBtnText: "Aceptar",
          );
          break;
      }
      return false;
    } catch (e) {
      if (!context.mounted) {
        return false;
      }

      await QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: "Error",
        text: "No se pudo conectar con el servidor.",
        confirmBtnColor: Colors.red,
      );
      return false;
    }
  }
}

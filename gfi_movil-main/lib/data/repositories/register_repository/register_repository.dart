import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quickalert/quickalert.dart';
import 'package:gfi_movil/config/api_config.dart';
import 'package:gfi_movil/data/models/usuario_model/usuario_model.dart';

class RegisterRepository {
  // Método para registrar al usuario usando el modelo UsuarioModel. Devuelve un Future<bool>
  // para indicar si el registro fue exitoso (true) o fallido (false)
  Future<bool> registroUsuario(BuildContext context, UsuarioModel usuario) async {
    try {
      // Endpoint de registro: route.php?controller=registro&action=create (no lleva token)
      final response = await http.post(
        ApiConfig.url("registro", "create"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode(usuario.toJson()),
      );

      // Convertir la respuesta en formato JSON
      final resultadoJSON = jsonDecode(response.body);

      if (!context.mounted) return false;

      // Saber si la respuesta HTTP es 200 o 201 y que la API indique que el registro se realizó correctamente
      if ((response.statusCode == 200 || response.statusCode == 201) && resultadoJSON['status'] == 'success') {
        // Mostrar la alerta de éxito con quickalert de tipo success
        QuickAlert.show(
          context: context,
          type: QuickAlertType.success,
          title: "Registro exitoso",
          text: resultadoJSON['message'] ?? "El usuario ha sido registrado satisfactoriamente.",
          confirmBtnText: "Aceptar",
          confirmBtnColor: Colors.green,
          onConfirmBtnTap: () {
            Navigator.pushNamedAndRemoveUntil(context, "/login_screen", (Route<dynamic> route) => false);
          },
        );
        return true;
      }

      // Switch que servirá para detectar cuál de las peticiones HTTP cuando no sea 200/201
      switch (response.statusCode) {
        // Cuando se intente registrar el mismo correo (duplicidad)
        case 409:
          QuickAlert.show(
            context: context,
            type: QuickAlertType.warning,
            title: "Correo ya registrado",
            text: resultadoJSON['message'] ?? "El correo electrónico ya se encuentra registrado.",
            confirmBtnText: "Aceptar",
          );
          break;

        // Cuando la solicitud sea incorrecta por los datos ingresados
        case 400:
          QuickAlert.show(
            context: context,
            type: QuickAlertType.warning,
            title: "Datos incorrectos",
            text: resultadoJSON['message'] ?? "Verifica que todos los campos sean correctos.",
            confirmBtnText: "Aceptar",
          );
          break;

        // Cuando surja un error interno del servidor
        case 500:
          QuickAlert.show(
            context: context,
            type: QuickAlertType.error,
            title: "Error del servidor",
            text: resultadoJSON['message'] ?? "Ocurrió un problema al realizar el registro.",
            confirmBtnText: "Aceptar",
          );
          break;

        // Cuando surja otro código HTTP que no sea de los anteriores
        default:
          QuickAlert.show(
            context: context,
            type: QuickAlertType.error,
            title: "Error de registro",
            text: resultadoJSON['message'] ?? "No se pudo registrar al usuario. Código HTTP: ${response.statusCode}",
            confirmBtnText: "Aceptar",
          );
          break;
      }
      return false;
    } catch (e) {
      if (!context.mounted) return false;
      QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: "Error detectado",
        text: "Ocurrió un problema al comunicarse con el servidor.",
        confirmBtnText: "Aceptar",
      );
      return false;
    }
  }
}

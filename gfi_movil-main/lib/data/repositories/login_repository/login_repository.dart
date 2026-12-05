import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quickalert/quickalert.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gfi_movil/config/api_config.dart';

class LoginRepository {
  // Esta variable controlará la carga de datos del SpinKit
  bool isLoading = false;

  // Función de tipo futura (Future) para el login del usuario
  Future loginUsuario({
    required BuildContext context,
    required GlobalKey<FormState> formKeyLogin,
    required TextEditingController correoController,
    required TextEditingController passwordController,
    required Function(bool) setLoading}) async {

    if (formKeyLogin.currentState!.validate()) {
      setLoading(true);
      // Endpoint de la API de inicio de sesión: route.php?controller=login&action=login
      final urlLogin = ApiConfig.url("login", "login");

      try {
        // Uso del método POST del HTTP para el consumo de la API del login
        final response = await http.post(
          urlLogin,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "correo": correoController.text.trim(),
            "contrasena": passwordController.text,
          }),
        );

        setLoading(false);
        final dataLogin = jsonDecode(response.body);

        if (!context.mounted) return;

        // Verificar el status 200 (OK) cuando la API responda correctamente al login
        if (response.statusCode == 200 && dataLogin['status'] == "success") {
          // Guardar el token JWT y el nombre en el dispositivo con SharedPreferences
          SharedPreferences preferenciasUsuario = await SharedPreferences.getInstance();
          await preferenciasUsuario.setString(ApiConfig.claveToken, dataLogin['token']);
          await preferenciasUsuario.setString(ApiConfig.claveNombre, dataLogin['nombre'] ?? "");

          if (!context.mounted) return;
          Navigator.pushNamedAndRemoveUntil(
            context,
            "/dashboard_screen",
            (Route<dynamic> route) => false,
          );
        } else {
          // Mostrar el mensaje de la API: 400 faltan datos, 401 credenciales incorrectas, 403 cuenta desactivada
          _mostrarAlertaLogin(context, dataLogin['message'] ?? "Las credenciales ingresadas son incorrectas.");
        }
      } catch (e) {
        setLoading(false);
        if (!context.mounted) return;
        _mostrarAlertaLogin(context, "No se pudo conectar con el servidor. Revisa que XAMPP esté encendido.");
      }
    }
  }

  // Método para mostrar el mensaje en dado caso de que surja un error interno o de credenciales incorrectas
  static void _mostrarAlertaLogin(BuildContext context, String message) {
    QuickAlert.show(
      context: context,
      type: QuickAlertType.error,
      title: "Error al iniciar sesión",
      text: message,
      confirmBtnText: "OK",
      confirmBtnColor: Colors.red,
    );
  }
}

import 'dart:convert';

UsuarioModel usuarioModelFromJson(String str) => UsuarioModel.fromJson(json.decode(str));

String usuarioModelToJson(UsuarioModel data) => json.encode(data.toJson());

// Modelo del usuario que se manda a la API de registro (tabla usuario)
class UsuarioModel {
  final String nombre;
  final String correo;
  final String contrasena;

  UsuarioModel({
    required this.nombre,
    required this.correo,
    required this.contrasena,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) => UsuarioModel(
    nombre: json["nombre"]?.toString() ?? "",
    correo: json["correo"]?.toString() ?? "",
    contrasena: json["contrasena"]?.toString() ?? "",
  );

  Map<String, dynamic> toJson() => {
    "nombre": nombre,
    "correo": correo,
    "contrasena": contrasena,
  };
}

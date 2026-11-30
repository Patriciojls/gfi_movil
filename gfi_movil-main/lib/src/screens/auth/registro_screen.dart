import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gfi_movil/src/config/auth_repository.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  // Controladores para capturar lo que el usuario escribe
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _cargando = false;

  // Crea la cuenta en la API (route.php -> registro) y regresa al login
  Future<void> _registrarUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);
    try {
      final mensaje = await AuthRepository().registrar(
        _nombreController.text,
        _correoController.text,
        _passController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje.isEmpty ? '¡Cuenta creada con éxito! Inicia sesión.' : mensaje),
          backgroundColor: const Color(0xFFFF9800),
        ),
      );
      Navigator.of(context).pushReplacementNamed('/login_screen');
    } catch (e) {
      if (!mounted) return;
      setState(() => _cargando = false);
      final mensaje = e.toString().startsWith('ClientException')
          ? 'No se pudo conectar con el servidor. Revisa que XAMPP esté encendido.'
          : e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          // Título
                          Text(
                            "Crear cuenta",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.b612(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFFF9800),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Únete a GFI y toma el control de tus finanzas",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.b612(
                              fontSize: 14,
                              color: const Color(0xFF9E9E9E),
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Campo Nombre
                          _buildTextField(
                            controller: _nombreController,
                            label: 'Nombre completo',
                            icon: Icons.person,
                            validator: (value) => (value == null || value.isEmpty)
                                ? 'Ingrese su nombre' : null,
                          ),
                          const SizedBox(height: 20),

                          // Campo Correo
                          _buildTextField(
                            controller: _correoController,
                            label: 'Correo electrónico',
                            icon: Icons.email,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Ingrese su correo';
                              if (!value.contains('@')) return 'Correo inválido';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Campo Contraseña
                          _buildTextField(
                            controller: _passController,
                            label: 'Contraseña',
                            icon: Icons.lock,
                            isPassword: true,
                            validator: (value) => (value == null || value.length < 6)
                                ? 'Mínimo 6 caracteres' : null,
                          ),
                          const SizedBox(height: 20),

                          // Campo Confirmar Contraseña
                          _buildTextField(
                            controller: _confirmPassController,
                            label: 'Confirmar contraseña',
                            icon: Icons.lock_outline,
                            isPassword: true,
                            validator: (value) {
                              if (value != _passController.text) {
                                return 'Las contraseñas no coinciden';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 30),

                          // Botón de Registrar
                          SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _cargando ? null : _registrarUsuario,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF9800),
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Crear cuenta',
                                style: GoogleFonts.b612(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),

                          // Link para volver al Login
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                '¿Ya tienes cuenta?',
                                style: TextStyle(color: Color(0xFF9E9E9E)),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pushReplacementNamed('/login_screen');
                                },
                                child: const Text(
                                  'Inicia sesión',
                                  style: TextStyle(
                                    color: Color(0xFFFF9800),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Método auxiliar para no repetir el diseño de los campos de texto
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isPassword ? !_isPasswordVisible : false,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF9E9E9E)),
        prefixIcon: Icon(icon, color: const Color(0xFFFF9800)),
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: const Color(0xFF9E9E9E),
          ),
          onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
        )
            : null,
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF9800)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
      validator: validator,
    );
  }

  @override
  void dispose() {
    // Liberar memoria de los controladores
    _nombreController.dispose();
    _correoController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }
}
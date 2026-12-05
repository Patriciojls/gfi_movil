# GFI Móvil — Gestión Financiera Integral

Aplicación móvil en **Flutter** para que freelancers y microemprendedores lleven el control de su dinero. Tiene cinco módulos conectados a una API REST en **PHP + MySQL**, protegida con **JWT**:

| Módulo | Qué hace |
|---|---|
| **Ingresos** | Registrar, consultar, editar y eliminar el dinero que entra |
| **Egresos** | Registrar los gastos, con un resumen del mes, el promedio y el total del año |
| **Deudas** | Llevar el control de las deudas, los pagos mensuales y los meses restantes |
| **Metas de ahorro** | Crear metas y dar seguimiento a su progreso |
| **Reportes** | Guardar reportes por rango de fechas y ver el resumen de ingresos, egresos y balance en gráfica de barras o circular |

Cada usuario inicia sesión y **solo ve y modifica sus propios datos**.

---

## Estructura del repositorio

```
gfi_movil/
├── gfi_movil-main/                 App Flutter
│   └── lib/                        (misma estructura que el proyecto de clase)
│       ├── main.dart               Rutas de la app (home: SplashScreen)
│       ├── config/                 api_config.dart: IP, URL de route.php y token JWT (shared_preferences)
│       ├── data/
│       │   ├── models/             <modulo>_model/: usuario, ingreso, egreso, deuda, meta, reporte
│       │   └── repositories/       <modulo>_repository/: login, register, ingreso, egreso, deuda, meta, reporte
│       └── screens/                <modulo>_screen/: splash, login, register, dashboard, ingreso, egreso,
│                                   deuda, meta, reporte, membresia, testimonios (lista + form + detalle)
├── apis/gfi_api/                   API REST en PHP (se copia a C:\xampp\htdocs)
│   ├── composer.json               firebase/php-jwt + guzzlehttp/guzzle
│   └── app/
│       ├── configs/ConexionBD.php  Conexión PDO a gfi_movil_db
│       ├── models/                 Usuario, Ingreso, Egreso, Deuda, Meta, Reporte (todo el SQL y las validaciones)
│       └── api/
│           ├── route.php           Entrada única: ?controller=...&action=...&id=...
│           ├── TokenJWT.php        Genera y valida el token (dura 1 hora)
│           ├── api_login.php       Login -> devuelve el token
│           ├── api_registro.php    Crear cuenta (sin token)
│           ├── api_ingresos.php  api_egresos.php  api_deudas.php  api_metas.php  api_reportes.php
│           └── controllers/        ClienteApi (Guzzle) + un controlador por módulo
├── bds/gfi_movil_db.sql            Base de datos completa con datos de prueba
└── bds/agregar_reportes.sql        Solo agrega la tabla de reportes a una base existente
```

**Flujo de una petición:**
`App (Flutter)` → `route.php` → `XController` (Guzzle) → `api_modulo.php` (valida el token) → `Modelo` → `MySQL`

---

## Instalación

### Requisitos
- [Flutter](https://docs.flutter.dev/get-started/install) (SDK de Dart 3.x)
- [XAMPP](https://www.apachefriends.org/) (Apache + MySQL)
- [Composer](https://getcomposer.org/)
- En Windows: activar el **Modo de desarrollador** (`start ms-settings:developers`)

### 1. Base de datos
1. Enciende **Apache** y **MySQL** en XAMPP.
2. Abre http://localhost/phpmyadmin, ve a **Importar** (sin seleccionar ninguna base) y elige `bds/gfi_movil_db.sql`.

Usuarios de prueba:

| Correo | Contraseña |
|---|---|
| `demo@gfi.com` | `gfi12345` |
| `prueba@gfi.com` | `prueba123` |

### 2. API
```powershell
Copy-Item -Recurse -Force "apis\gfi_api" "C:\xampp\htdocs\"
cd C:\xampp\htdocs\gfi_api
composer install
```
Debe quedar la carpeta `C:\xampp\htdocs\gfi_api\vendor\`. La carpeta `vendor/` no se sube a GitHub: cada quien la instala con `composer install`.

> Si cambias algo dentro de `apis/gfi_api`, vuelve a copiarlo a `htdocs` (el `vendor` que ya está allí no se borra).
> Si tu Apache no usa el puerto 80, cambia el `base_uri` en `app/api/controllers/ClienteApi.php`.

### 3. App
```powershell
cd gfi_movil-main
flutter pub get
flutter run -d chrome
```
Inicia sesión con un usuario de prueba.

**Dirección del servidor:** se configura en `lib/config/api_config.dart`:

| Dónde pruebas | Valor de `ipServidor` |
|---|---|
| Chrome (Flutter Web) | No importa: usa `localhost` automáticamente |
| Emulador de Android | `10.0.2.2` |
| Celular físico | La IPv4 de tu PC (`ipconfig`). El celular y la PC deben estar en la misma red Wi-Fi |

### Pruebas
```powershell
flutter analyze
flutter test
```

---

## API

Base: `http://localhost/gfi_api/app/api/route.php`

1. **Login:** `POST ?controller=login&action=login` con `{"correo": "demo@gfi.com", "contrasena": "gfi12345"}` → devuelve `token`.
   Para crear una cuenta: `POST ?controller=registro&action=create` con `{"nombre": "...", "correo": "...", "contrasena": "..."}` (no lleva token).
2. En las demás peticiones se manda el encabezado `Authorization: Bearer <token>` (en Postman: pestaña *Authorization* → *Bearer Token*). El token dura **1 hora**.

| Acción | Método | URL (`controller` = ingresos, egresos, deudas, metas o reportes) |
|---|---|---|
| Listar | GET | `?controller=ingresos&action=index` |
| Ver uno | GET | `?controller=ingresos&action=show&id=1` |
| Crear | POST | `?controller=ingresos&action=create` + JSON |
| Actualizar | PUT | `?controller=ingresos&action=update&id=1` + JSON |
| Eliminar | DELETE | `?controller=ingresos&action=delete&id=1` |

Campos del JSON por módulo:

| Módulo | Campos |
|---|---|
| ingresos | `fecha` (AAAA-MM-DD), `categoria`, `descripcion` (opcional), `monto` |
| egresos | `fecha` (AAAA-MM-DD), `categoria`, `descripcion`, `monto` (> 0) |
| deudas | `nombreDeuda`, `montoTotal`, `saldoPendiente`, `tasaInteresAnual`, `pagoMensual`, `mesesRestantes`, `fechaProximoPago` |
| metas | `titulo`, `actual`, `total` (> 0), `fecha` |
| reportes | `titulo`, `tipo` (ingresos, egresos o balance), `fecha_inicio`, `fecha_fin`, `tipo_grafica` (barras o circular), `observaciones`. El `show` incluye `resumen` con los totales calculados |

Respuestas: `{"status": "success" | "error", "message": "...", "data": ...}` con códigos 200, 201, 400, 401, 404, 405 y 500.
El detalle de las pruebas está en [`apis/gfi_api/PRUEBAS_API.md`](apis/gfi_api/PRUEBAS_API.md).

---

## Tecnologías
- **App:** Flutter / Dart, paquete `http`
- **API:** PHP 8 con PDO, `firebase/php-jwt` (JWT) y `guzzlehttp/guzzle`
- **Base de datos:** MySQL / MariaDB (XAMPP)

---

Proyecto Integrador · TSU en Desarrollo de Software Multiplataforma · Universidad Tecnológica de Chetumal

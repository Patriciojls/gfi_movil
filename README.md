# GFI Móvil — Gestión Financiera Integral

Aplicación móvil en **Flutter** para que freelancers y microemprendedores lleven el control de su dinero. Tiene cuatro módulos conectados a una API REST en **PHP + MySQL**:

| Módulo | Qué hace |
|---|---|
| **Ingresos** | Registrar, consultar, editar y eliminar el dinero que entra |
| **Egresos** | Registrar los gastos, con un resumen del mes, el promedio y el total del año |
| **Deudas** | Llevar el control de las deudas, los pagos mensuales y los meses restantes |
| **Metas de ahorro** | Crear metas y dar seguimiento a su progreso |

---

## Estructura del repositorio

```
gfi_movil/
├── gfi_movil-main/            App Flutter (la única que se ejecuta)
│   └── lib/
│       ├── main.dart          Rutas de la app
│       └── src/
│           ├── config/        api_config.dart (IP del servidor) y theme.dart
│           ├── screens/       Splash, login, registro, dashboard, membresía, testimonios
│           └── modulos/
│               ├── ingresos/  models · repositories · screens
│               ├── egresos/
│               ├── deudas/
│               └── metas/
├── apis/gfi_api/              API REST en PHP (se copia a C:\xampp\htdocs)
│   ├── conexion.php           Conexión única a la base de datos (PDO)
│   ├── ingresos/  egresos/  deudas/  metas/
└── bds/gfi_movil_db.sql       Base de datos con las 4 tablas y datos de prueba
```

---

## Instalación

### Requisitos
- [Flutter](https://docs.flutter.dev/get-started/install) (SDK de Dart 3.x)
- [XAMPP](https://www.apachefriends.org/) (Apache + MySQL)
- En Windows: activar el **Modo de desarrollador** (`start ms-settings:developers`)

### 1. Base de datos
1. Enciende **Apache** y **MySQL** en XAMPP.
2. Abre http://localhost/phpmyadmin, ve a la pestaña **Importar** (sin seleccionar ninguna base) y elige `bds/gfi_movil_db.sql`.
3. Se crea la base **`gfi_movil_db`** con las tablas `ingresos`, `egresos`, `deudas` y `metas_ahorro`.

### 2. API
Copia la carpeta `apis/gfi_api` a `C:\xampp\htdocs\`:

```powershell
Copy-Item -Recurse -Force "apis\gfi_api" "C:\xampp\htdocs\"
```

Para comprobar que funciona, abre en el navegador:
- http://localhost/gfi_api/ingresos/api_ingresos.php
- http://localhost/gfi_api/egresos/listar.php
- http://localhost/gfi_api/deudas/leer.php
- http://localhost/gfi_api/metas/metas.php

> Si cambias algo dentro de `apis/gfi_api`, vuelve a copiarlo a `htdocs`.

### 3. App
```powershell
cd gfi_movil-main
flutter pub get
flutter run -d chrome
```

**Dirección del servidor:** se configura en un solo lugar, `lib/src/config/api_config.dart`:

| Dónde pruebas | Valor de `ipServidor` |
|---|---|
| Chrome (Flutter Web) | No importa: usa `localhost` automáticamente |
| Emulador de Android | `10.0.2.2` |
| Celular físico | La IPv4 de tu PC (`ipconfig` en la terminal). El celular y la PC deben estar en la misma red Wi-Fi |

### Pruebas
```powershell
flutter analyze
flutter test
```

---

## Endpoints de la API

Base: `http://localhost/gfi_api`

| Módulo | Método | Endpoint | Descripción |
|---|---|---|---|
| Ingresos | GET | `/ingresos/api_ingresos.php` | Lista todos (o uno con `?id_ingreso=X`) |
| | POST | `/ingresos/api_ingresos.php` | Crea un ingreso |
| | PUT | `/ingresos/api_ingresos.php?id_ingreso=X` | Actualiza un ingreso |
| | DELETE | `/ingresos/api_ingresos.php?id_ingreso=X` | Elimina un ingreso |
| Egresos | GET | `/egresos/listar.php` | Lista todos |
| | GET | `/egresos/ver.php?id=X` | Consulta uno |
| | POST | `/egresos/crear.php` | Crea un egreso |
| | PUT | `/egresos/actualizar.php` | Actualiza (con `id` en el JSON) |
| | DELETE | `/egresos/eliminar.php?id=X` | Elimina un egreso |
| Deudas | GET | `/deudas/leer.php` | Lista todas |
| | POST | `/deudas/crear.php` | Crea una deuda |
| | PUT | `/deudas/actualizar.php` | Actualiza (con `idDeuda` en el JSON) |
| | DELETE | `/deudas/eliminar.php` | Elimina (con `idDeuda` en el JSON) |
| Metas | GET | `/metas/metas.php` | Lista todas |
| | POST | `/metas/metas.php` | Crea una meta |
| | PUT | `/metas/metas.php` | Actualiza (con `id` en el JSON) |
| | DELETE | `/metas/metas.php?id=X` | Elimina una meta |

Todas las peticiones POST y PUT envían el cuerpo en **JSON** (`Content-Type: application/json`).

---

## Tecnologías
- **App:** Flutter / Dart, paquete `http`
- **API:** PHP 8 con PDO (sentencias preparadas)
- **Base de datos:** MySQL / MariaDB (XAMPP)

---

Proyecto Integrador · TSU en Desarrollo de Software Multiplataforma · Universidad Tecnológica de Chetumal

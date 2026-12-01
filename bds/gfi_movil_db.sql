-- =====================================================================
--  GFI - Gestión Financiera Integral
--  Base de datos de la app móvil: gfi_movil_db
--  Importar en phpMyAdmin (pestaña "Importar") o desde la consola MySQL.
--
--  Usuarios de prueba (para el login de la app y Postman):
--    demo@gfi.com    / gfi12345
--    prueba@gfi.com  / prueba123
-- =====================================================================

CREATE DATABASE IF NOT EXISTS gfi_movil_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gfi_movil_db;
SET NAMES utf8mb4;

-- Si se vuelve a importar, se borran las tablas para no duplicar los datos de prueba
DROP TABLE IF EXISTS reportes, ingresos, egresos, deudas, metas_ahorro, usuario;

-- ---------------------------------------------------------------------
-- USUARIOS (login con JWT)
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
  id_usuario      INT AUTO_INCREMENT PRIMARY KEY,
  nombre          VARCHAR(100) NOT NULL,
  correo          VARCHAR(150) NOT NULL UNIQUE,
  password_hash   VARCHAR(255) NOT NULL,
  rol             VARCHAR(20)  NOT NULL DEFAULT 'usuario',
  estado          VARCHAR(20)  NOT NULL DEFAULT 'Activo',
  fecha_registro  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO usuario (id_usuario, nombre, correo, password_hash) VALUES
(1, 'Usuario Demo',   'demo@gfi.com',   '$2y$10$gboalaP5reVo/UELomhlgutpmJv52Z0v8/q7AVDb.zA/Myp7F.89e'),
(2, 'Usuario Prueba', 'prueba@gfi.com', '$2y$10$XkncxdhL7Doq7kHVByh9vu7CCIUm2TzOMrmW4UQTjzn/kUOdJSD4G');

-- ---------------------------------------------------------------------
-- Módulo INGRESOS
-- ---------------------------------------------------------------------
CREATE TABLE ingresos (
  id_ingreso      INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario      INT NOT NULL,
  fecha           DATE NOT NULL,
  categoria       VARCHAR(50) NOT NULL,
  descripcion     VARCHAR(255) NULL,
  monto           DECIMAL(10,2) NOT NULL,
  fecha_registro  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO ingresos (id_usuario, fecha, categoria, descripcion, monto) VALUES
(1, '2026-11-20', 'Sueldo',    'Pago de quincena laboral',               8500.00),
(1, '2026-11-22', 'Freelance', 'Desarrollo de página web para cliente',  3200.50),
(1, '2026-11-24', 'Ventas',    'Venta de equipo tecnológico usado',       650.00),
(2, '2026-11-25', 'Sueldo',    'Ingreso del usuario de prueba',          5000.00);

-- ---------------------------------------------------------------------
-- Módulo EGRESOS
-- ---------------------------------------------------------------------
CREATE TABLE egresos (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario  INT NOT NULL,
  fecha       DATE NOT NULL,
  categoria   VARCHAR(50) NOT NULL,
  descripcion VARCHAR(150) NOT NULL,
  monto       DECIMAL(10,2) NOT NULL,
  created_at  TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO egresos (id_usuario, fecha, categoria, descripcion, monto) VALUES
(1, '2026-11-01', 'Renta',           'Pago mensual',        5500.00),
(1, '2026-11-06', 'Comida',          'Supermercado',        2150.00),
(1, '2026-11-26', 'Entretenimiento', 'Suscripción Netflix',  299.00),
(1, '2026-11-26', 'Servicios',       'Agua y luz',          1200.00),
(2, '2026-11-27', 'Comida',          'Egreso del usuario de prueba', 100.00);

-- ---------------------------------------------------------------------
-- Módulo DEUDAS
-- ---------------------------------------------------------------------
CREATE TABLE deudas (
  idDeuda           INT AUTO_INCREMENT PRIMARY KEY,
  idUsuario         INT NOT NULL,
  nombreDeuda       VARCHAR(100) NOT NULL,
  montoTotal        DECIMAL(10,2) NOT NULL,
  saldoPendiente    DECIMAL(10,2) NOT NULL,
  tasaInteresAnual  DECIMAL(5,2)  NOT NULL,
  pagoMensual       DECIMAL(10,2) NOT NULL,
  mesesRestantes    INT NOT NULL,
  fechaProximoPago  DATE NOT NULL,
  FOREIGN KEY (idUsuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO deudas (idUsuario, nombreDeuda, montoTotal, saldoPendiente, tasaInteresAnual, pagoMensual, mesesRestantes, fechaProximoPago) VALUES
(1, 'Deuda con proveedor de papelería', 5000.00, 5000.00, 12.50, 500.00, 10, '2026-12-15'),
(2, 'Deuda del usuario de prueba',      1000.00, 1000.00, 10.00, 100.00, 10, '2026-12-20');

-- ---------------------------------------------------------------------
-- Módulo METAS DE AHORRO
-- ---------------------------------------------------------------------
CREATE TABLE metas_ahorro (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario  INT NOT NULL,
  titulo      VARCHAR(100) NOT NULL,
  actual      DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total       DECIMAL(10,2) NOT NULL,
  fecha       VARCHAR(20) NOT NULL,
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO metas_ahorro (id_usuario, titulo, actual, total, fecha) VALUES
(1, 'Fondo de emergencia',       1500.00, 10000.00, '2027-06-30'),
(2, 'Meta del usuario de prueba',   0.00,  2000.00, '2027-01-31');

-- ---------------------------------------------------------------------
-- Módulo REPORTES (el resumen se calcula con ingresos y egresos del rango)
-- ---------------------------------------------------------------------
CREATE TABLE reportes (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario      INT NOT NULL,
  titulo          VARCHAR(100) NOT NULL,
  tipo            VARCHAR(10)  NOT NULL,   -- ingresos, egresos o balance
  fecha_inicio    DATE NOT NULL,
  fecha_fin       DATE NOT NULL,
  tipo_grafica    VARCHAR(10)  NOT NULL DEFAULT 'barras',   -- barras o circular
  observaciones   VARCHAR(255) NULL,
  fecha_creacion  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO reportes (id_usuario, titulo, tipo, fecha_inicio, fecha_fin, tipo_grafica, observaciones) VALUES
(1, 'Balance de noviembre',  'balance', '2026-11-01', '2026-11-30', 'barras',   'Resumen general del mes'),
(1, 'Gastos de noviembre',   'egresos', '2026-11-01', '2026-11-30', 'circular', ''),
(2, 'Reporte del usuario de prueba', 'ingresos', '2026-11-01', '2026-11-30', 'barras', '');


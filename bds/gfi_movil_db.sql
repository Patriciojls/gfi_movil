-- =====================================================================
--  GFI - Gestión Financiera Integral
--  Base de datos de la app móvil: gfi_movil_db
--  Importar en phpMyAdmin (pestaña "Importar") o desde la consola MySQL.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS gfi_movil_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gfi_movil_db;
SET NAMES utf8mb4;

-- Si se vuelve a importar, se borran las tablas para no duplicar los datos de prueba
DROP TABLE IF EXISTS ingresos, egresos, deudas, metas_ahorro;

-- ---------------------------------------------------------------------
-- Módulo INGRESOS
-- ---------------------------------------------------------------------
CREATE TABLE ingresos (
  id_ingreso      INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario      INT NULL DEFAULT 1,
  fecha           DATE NOT NULL,
  categoria       VARCHAR(50) NOT NULL,
  descripcion     VARCHAR(255) NULL,
  monto           DECIMAL(10,2) NOT NULL,
  fecha_registro  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO ingresos (id_usuario, fecha, categoria, descripcion, monto) VALUES
(1, '2026-11-20', 'Sueldo',    'Pago de quincena laboral',               8500.00),
(1, '2026-11-22', 'Freelance', 'Desarrollo de página web para cliente',  3200.50),
(1, '2026-11-24', 'Ventas',    'Venta de equipo tecnológico usado',       650.00);

-- ---------------------------------------------------------------------
-- Módulo EGRESOS
-- ---------------------------------------------------------------------
CREATE TABLE egresos (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  fecha       DATE NOT NULL,
  categoria   VARCHAR(50) NOT NULL,
  descripcion VARCHAR(150) NOT NULL,
  monto       DECIMAL(10,2) NOT NULL,
  created_at  TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO egresos (fecha, categoria, descripcion, monto) VALUES
('2026-11-01', 'Renta',           'Pago mensual',        5500.00),
('2026-11-06', 'Comida',          'Supermercado',        2150.00),
('2026-11-26', 'Entretenimiento', 'Suscripción Netflix',  299.00),
('2026-11-26', 'Servicios',       'Agua y luz',          1200.00);

-- ---------------------------------------------------------------------
-- Módulo DEUDAS
-- ---------------------------------------------------------------------
CREATE TABLE deudas (
  idDeuda           INT AUTO_INCREMENT PRIMARY KEY,
  idUsuario         INT NOT NULL DEFAULT 1,
  nombreDeuda       VARCHAR(100) NOT NULL,
  montoTotal        DECIMAL(10,2) NOT NULL,
  saldoPendiente    DECIMAL(10,2) NOT NULL,
  tasaInteresAnual  DECIMAL(5,2)  NOT NULL,
  pagoMensual       DECIMAL(10,2) NOT NULL,
  mesesRestantes    INT NOT NULL,
  fechaProximoPago  DATE NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO deudas (idUsuario, nombreDeuda, montoTotal, saldoPendiente, tasaInteresAnual, pagoMensual, mesesRestantes, fechaProximoPago) VALUES
(1, 'Deuda con proveedor de papelería', 5000.00, 5000.00, 12.50, 500.00, 10, '2026-12-15');

-- ---------------------------------------------------------------------
-- Módulo METAS DE AHORRO
-- ---------------------------------------------------------------------
CREATE TABLE metas_ahorro (
  id      INT AUTO_INCREMENT PRIMARY KEY,
  titulo  VARCHAR(100) NOT NULL,
  actual  DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total   DECIMAL(10,2) NOT NULL,
  fecha   VARCHAR(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO metas_ahorro (titulo, actual, total, fecha) VALUES
('Fondo de emergencia', 1500.00, 10000.00, '2027-06-30');

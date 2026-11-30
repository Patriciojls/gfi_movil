

CREATE DATABASE IF NOT EXISTS gfi_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gfi_db;

-- Estructura de la tabla `ingresos`
CREATE TABLE IF NOT EXISTS ingresos (
    id_ingreso INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NULL DEFAULT 1,
    fecha DATE NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    descripcion VARCHAR(255) NULL,
    monto DECIMAL(10, 2) NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Datos de prueba para verificar los endpoints
INSERT INTO ingresos (id_usuario, fecha, categoria, descripcion, monto) VALUES
(1, '2026-11-20', 'Sueldo', 'Pago de quincena laboral', 8500.00),
(1, '2026-11-22', 'Freelance', 'Desarrollo de página web para cliente', 3200.50),
(1, '2026-11-24', 'Ventas', 'Venta de equipo tecnológico usado', 650.00);

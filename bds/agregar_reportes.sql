-- =====================================================================
--  Agrega SOLO la tabla de reportes a una base gfi_movil_db que ya existe,
--  sin borrar usuarios ni datos. (Si importas gfi_movil_db.sql completo
--  no necesitas este archivo.)
-- =====================================================================
USE gfi_movil_db;
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS reportes (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario      INT NOT NULL,
  titulo          VARCHAR(100) NOT NULL,
  tipo            VARCHAR(10)  NOT NULL,
  fecha_inicio    DATE NOT NULL,
  fecha_fin       DATE NOT NULL,
  tipo_grafica    VARCHAR(10)  NOT NULL DEFAULT 'barras',
  observaciones   VARCHAR(255) NULL,
  fecha_creacion  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

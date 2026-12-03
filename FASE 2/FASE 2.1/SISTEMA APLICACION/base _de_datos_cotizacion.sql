CREATE DATABASE IF NOT EXISTS datastorage_cotizador CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE datastorage_cotizador;

CREATE TABLE IF NOT EXISTS usuarios (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(150) NOT NULL,
 username VARCHAR(100) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL,
 rol ENUM('admin','operador') NOT NULL DEFAULT 'operador',
 activo BOOLEAN NOT NULL DEFAULT TRUE,
 creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS clientes (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(200) NOT NULL,
 creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_clientes_nombre (nombre)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS planes (
 id VARCHAR(64) NOT NULL PRIMARY KEY,
 tipo ENUM('colo','vm') NOT NULL,
 nombre VARCHAR(150) NOT NULL,
 precio DECIMAL(16,2) NOT NULL,
 moneda ENUM('UF','CLP') NOT NULL,
 espacio VARCHAR(200) NOT NULL DEFAULT '',
 potencia VARCHAR(200) NOT NULL DEFAULT '',
 perfil VARCHAR(200) NOT NULL DEFAULT '',
 descripcion TEXT NULL,
 destacado BOOLEAN NOT NULL DEFAULT FALSE,
 activo BOOLEAN NOT NULL DEFAULT TRUE,
 actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT ck_planes_precio CHECK (precio >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cotizaciones (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 cliente_id BIGINT UNSIGNED NOT NULL,
 usuario_id BIGINT UNSIGNED NOT NULL,
 referencia VARCHAR(200) NULL,
 creada_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 estado ENUM('borrador','guardada','anulada') NOT NULL DEFAULT 'guardada',
 CONSTRAINT fk_cotizaciones_cliente FOREIGN KEY (cliente_id) REFERENCES clientes(id),
 CONSTRAINT fk_cotizaciones_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
 INDEX idx_cotizaciones_fecha (creada_en)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cotizacion_items (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 cotizacion_id BIGINT UNSIGNED NOT NULL,
 plan_id VARCHAR(64) NULL,
 tipo ENUM('plan','adicional') NOT NULL,
 nombre VARCHAR(200) NOT NULL,
 moneda ENUM('UF','CLP') NOT NULL,
 periodo ENUM('mensual','unico') NOT NULL DEFAULT 'mensual',
 cantidad INT UNSIGNED NOT NULL DEFAULT 1,
 precio_catalogo DECIMAL(16,2) NOT NULL,
 precio_aplicado DECIMAL(16,2) NOT NULL,
 orden INT UNSIGNED NOT NULL DEFAULT 0,
 CONSTRAINT fk_items_cotizacion FOREIGN KEY (cotizacion_id) REFERENCES cotizaciones(id) ON DELETE CASCADE,
 CONSTRAINT fk_items_plan FOREIGN KEY (plan_id) REFERENCES planes(id) ON DELETE SET NULL,
 CONSTRAINT ck_items_cantidad CHECK (cantidad > 0),
 CONSTRAINT ck_items_precios CHECK (precio_catalogo >= 0 AND precio_aplicado >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS descuentos (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 cotizacion_item_id BIGINT UNSIGNED NOT NULL,
 descripcion VARCHAR(200) NOT NULL DEFAULT '',
 tipo ENUM('porcentaje','monto') NOT NULL,
 valor DECIMAL(16,2) NOT NULL,
 CONSTRAINT fk_descuentos_item FOREIGN KEY (cotizacion_item_id) REFERENCES cotizacion_items(id) ON DELETE CASCADE,
 CONSTRAINT ck_descuentos_valor CHECK (valor >= 0)
) ENGINE=InnoDB;

INSERT INTO planes (id,tipo,nombre,precio,moneda,espacio,potencia,perfil,descripcion,destacado)
VALUES
('starter','colo','STARTER',4.50,'UF','2U','0.25 kW','1 servidor','Primer paso en infraestructura profesional. IP fija incluida.',0),
('basic','colo','BASIC',8.00,'UF','4U','0.50 kW','1–2 servidores','Espacio para uno o dos servidores con margen para crecer.',0),
('quarter','colo','¼ RACK',13.50,'UF','10U','1.25 kW','Integradora pequeña','Infraestructura preparada para operación crítica.',0),
('half','colo','½ RACK',25.00,'UF','21U','2.5 kW','Integradora mediana','Infraestructura consolidada con privacidad parcial.',0),
('full','colo','FULL RACK',45.00,'UF','42U dedicado','4 kW','SLA 99.9% contractual','Rack dedicado, energía dedicada, soporte y manos remotas.',1),
('fulle','colo','FULL RACK E',55.00,'UF','42U dedicado','5 kW+','Alimentación 2N dedicada','Alta densidad con alimentación 2N.',0),
('vmstarter','vm','VM STARTER',59000,'CLP','2 vCPU','8 GB RAM','100 GB SSD','Egress ilimitado. Ideal para desarrollo y staging.',0),
('vmbusiness','vm','VM BUSINESS',99000,'CLP','4 vCPU','16 GB RAM','300 GB SSD','Egress ilimitado. Ideal para web / ERP.',0),
('vm247','vm','VM 24/7',189000,'CLP','8 vCPU','16 GB RAM','500 GB SSD','Egress ilimitado. Producción estable.',1),
('vmenterprise','vm','VM ENTERPRISE',229000,'CLP','8 vCPU','32 GB RAM','500 GB SSD','Egress ilimitado. Alta RAM / aplicación crítica.',0)
ON DUPLICATE KEY UPDATE id=id;

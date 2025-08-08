-- Database: inventario_db

-- DROP DATABASE IF EXISTS inventario_db;
-- Crea la extensión 'uuid-ossp' para generar UUIDs
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Tabla de Usuarios
CREATE TABLE usuarios (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre_usuario VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    contrasena_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(10) DEFAULT 'usuario' NOT NULL, -- 'admin' o 'usuario'
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
ALTER TABLE usuarios ALTER COLUMN rol TYPE VARCHAR(20);


-- Tabla de Categorías
CREATE TABLE categorias (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(50) UNIQUE NOT NULL,
    descripcion TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Productos
CREATE TABLE productos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    sku VARCHAR(50) UNIQUE NOT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    stock INTEGER NOT NULL DEFAULT 0,
    id_categoria UUID REFERENCES categorias(id) ON DELETE SET NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Movimientos de Inventario
CREATE TABLE movimientos_inventario (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    id_producto UUID REFERENCES productos(id) ON DELETE CASCADE NOT NULL,
    tipo_movimiento VARCHAR(10) NOT NULL, -- 'entrada' o 'salida'
    cantidad INTEGER NOT NULL,
    fecha_movimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_usuario UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    observaciones TEXT
);

-- Función para actualizar la fecha_actualizacion automáticamente
CREATE OR REPLACE FUNCTION update_fecha_actualizacion_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.fecha_actualizacion = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers para las tablas
CREATE TRIGGER update_usuarios_fecha_actualizacion
BEFORE UPDATE ON usuarios
FOR EACH ROW
EXECUTE FUNCTION update_fecha_actualizacion_column();

CREATE TRIGGER update_categorias_fecha_actualizacion
BEFORE UPDATE ON categorias
FOR EACH ROW
EXECUTE FUNCTION update_fecha_actualizacion_column();

CREATE TRIGGER update_productos_fecha_actualizacion
BEFORE UPDATE ON productos
FOR EACH ROW
EXECUTE FUNCTION update_fecha_actualizacion_column();

-- Insertar categorías
INSERT INTO categorias (nombre, descripcion) VALUES
('Electrónicos', 'Dispositivos y gadgets electrónicos'),
('Ropa', 'Artículos de vestir y accesorios'),
('Hogar', 'Productos para el hogar y la decoración');

-- Insertar productos asociados a las categorías
INSERT INTO productos (nombre, descripcion, sku, precio, stock, id_categoria)
VALUES
('Smartphone', 'Teléfono inteligente de última generación', 'SM-001', 599.99, 50, (SELECT id FROM categorias WHERE nombre = 'Electrónicos')),
('Laptop', 'Computadora portátil para trabajo', 'LT-001', 999.99, 25, (SELECT id FROM categorias WHERE nombre = 'Electrónicos')),
('Camiseta', 'Camiseta de algodón', 'CAM-001', 19.99, 100, (SELECT id FROM categorias WHERE nombre = 'Ropa'));

-- Insertar un usuario administrador
INSERT INTO usuarios (nombre_usuario, email, contrasena_hash, rol)
VALUES ('admin', 'espinales@gmail.com', 'tu_contrasena_hash', 'admin');

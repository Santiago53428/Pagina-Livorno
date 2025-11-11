DROP DATABASE IF EXISTS livorno;
CREATE DATABASE livorno;
USE livorno;

-- Tabla de usuarios
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    genero ENUM('M', 'F', 'O'),
    direccion TEXT, -- Campo único de dirección en lugar de tabla separada
    contrasena_hash VARCHAR(255) NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE
);

-- Tabla de marcas
CREATE TABLE marcas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    genero ENUM('M', 'F', 'U'),
    descripcion TEXT,
    logo_url VARCHAR(500),
    activa BOOLEAN DEFAULT TRUE
);

-- Tabla de productos (sin categoría)
CREATE TABLE productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10,2) NOT NULL CHECK (precio > 0),
    marca_id INT NOT NULL,
    genero ENUM('M', 'F', 'U'),
    imagen_principal VARCHAR(500),
    activo BOOLEAN DEFAULT TRUE,
    destacado BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (marca_id) REFERENCES marcas(id)
);

-- Tabla del carrito de compras
CREATE TABLE carritos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
    UNIQUE KEY uk_carrito_usuario (usuario_id) -- Un carrito activo por usuario
);

-- Tabla de items del carrito
CREATE TABLE items_carrito (
    id INT AUTO_INCREMENT PRIMARY KEY,
    carrito_id INT NOT NULL,
    producto_id INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2) NOT NULL,
    fecha_agregado TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (carrito_id) REFERENCES carritos(id) ON DELETE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES productos(id)
);

-- Tabla de órdenes/pedidos
CREATE TABLE ordenes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero_orden VARCHAR(50) UNIQUE NOT NULL,
    usuario_id INT NOT NULL,
    fecha_orden TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('pendiente', 'confirmada', 'preparando', 'enviada', 'entregada', 'cancelada') DEFAULT 'pendiente',
    subtotal DECIMAL(10,2) NOT NULL,
    envio DECIMAL(10,2) DEFAULT 0,
    total DECIMAL(10,2) NOT NULL,
    metodo_pago ENUM('tarjeta', 'paypal', 'transferencia', 'efectivo') DEFAULT 'tarjeta',
    estado_pago ENUM('pendiente', 'completado', 'fallido', 'reembolsado') DEFAULT 'pendiente',
    id_transaccion VARCHAR(100),
    notas TEXT,
    productos TEXT, -- Aquí se guardan los productos en formato JSON/Texto
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
);


-- Inserta marcas
INSERT INTO `marcas` (`id`, `nombre`, `genero`, `descripcion`, `logo_url`, `activa`) VALUES (NULL, 'Adidas', 'U', 'Adidas', 'adidas.png', '1'), 
(NULL, 'Ap Crown', 'U', 'Ap Crown', 'ap_crown.webp', '1'), 
(NULL, 'Clemont', 'U', 'Clemont', 'clemont.png', '1'), 
(NULL, 'CalvinKlein', 'U', 'CalvinKlein', 'Calvin_klein.png', '1');

-- Inserta productos
INSERT INTO `productos` (`nombre`, `descripcion`, `precio`, `marca_id`, `genero`, `imagen_principal`, `destacado`)
VALUES (
    'Camisa negra mujer',
    'Camisa negra de mujer, elegante y cómoda para cualquier ocasión.',
    230000,
    2,
    'F',
    'falabella_negra.webp',
    TRUE
), (
    'Camiseta Lacost Negra',
    'Camiseta de algodón orgánico y corte recto, ideal para uso diario.',
    125000,
    1,
    'U',
    'Lacostenegro.webp',
    TRUE
), (
    'Camiseta Lacost Roja',
    'Camiseta de algodón orgánico y corte recto, ideal para uso diario.',
    125000,
    3,
    'U',
    'lacosteroja.webp',
    TRUE
);

-- Agregar usuario admin
INSERT INTO `usuarios` (`id`, `email`, `nombre`, `genero`, `direccion`, `contrasena_hash`, `fecha_registro`, `activo`) VALUES
(1, 'admin@admin.com', 'admin', 'O', 'admin', '$2y$10$Debv1zfunB1sPIMQ7h77MeE4gda3Gavocd3KsY6MohrtLFUBonsO.', '2025-09-30 15:14:53', 1);

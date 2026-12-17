-- PROYECTO CAPSTONE: EDA en PostgreSQL
-- Archivo: estructura.sql (tablas y carga de datos)

CREATE DATABASE capstone_project;

-- Se borran las tablas si existen, para poder re-ejecutar el script
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS clientes;

-- CREACIÓN DE TABLAS

CREATE TABLE clientes (
    id_cliente      INTEGER PRIMARY KEY,
    nombre          VARCHAR(50) NOT NULL,
    apellido        VARCHAR(50) NOT NULL,
    email           VARCHAR(100),
    ciudad          VARCHAR(50),
    fecha_registro  DATE
);

CREATE TABLE productos (
    id_producto  INTEGER PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    categoria    VARCHAR(50)  NOT NULL,
    precio       NUMERIC(12,2) CHECK (precio > 0),   -- admite NULL
    stock        INTEGER
);

CREATE TABLE pedidos (
    id_pedido        INTEGER PRIMARY KEY,
    id_cliente       INTEGER NOT NULL REFERENCES clientes(id_cliente),
    id_producto      INTEGER NOT NULL REFERENCES productos(id_producto),
    fecha_pedido     DATE,                             -- admite NULL
    cantidad         INTEGER NOT NULL CHECK (cantidad > 0),
    precio_unitario  NUMERIC(12,2) CHECK (precio_unitario > 0)  -- admite NULL
);


-- CARGA DE DATOS: clientes (30 registros)

INSERT INTO clientes (id_cliente, nombre, apellido, email, ciudad, fecha_registro) VALUES
(1,  'Lucía',     'Gómez',     'lucia.gomez@mail.com',      'Córdoba',      '2025-03-12'),
(2,  'Martín',    'Pérez',     'martin.perez@mail.com',     'Rosario',      '2025-03-20'),
(3,  'Sofía',     'Rodríguez', 'sofia.rodriguez@mail.com',  'Buenos Aires', '2025-04-02'),
(4,  'Juan',      'Fernández', NULL,                        'Mendoza',      '2025-04-15'),
(5,  'Camila',    'López',     'camila.lopez@mail.com',     'Córdoba',      '2025-05-01'),
(6,  'Mateo',     'Díaz',      'mateo.diaz@mail.com',       NULL,           '2025-05-18'),
(7,  'Valentina', 'Martínez',  'valentina.m@mail.com',      'Salta',        '2025-06-03'),
(8,  'Tomás',     'Sánchez',   'tomas.sanchez@mail.com',    'La Plata',     '2025-06-22'),
(9,  'Julieta',   'Romero',    'julieta.romero@mail.com',   'Córdoba',      '2025-07-09'),
(10, 'Nicolás',   'Sosa',      NULL,                        'Tucumán',      '2025-07-25'),
(11, 'Agustina',  'Torres',    'agustina.torres@mail.com',  'Rosario',      '2025-08-04'),
(12, 'Franco',    'Álvarez',   'franco.alvarez@mail.com',   'Buenos Aires', '2025-08-19'),
(13, 'Milagros',  'Ruiz',      'milagros.ruiz@mail.com',    'Neuquén',      NULL),
(14, 'Santiago',  'Ramírez',   'santiago.r@mail.com',       'Córdoba',      '2025-09-10'),
(15, 'Florencia', 'Flores',    'flor.flores@mail.com',      'Santa Fe',     '2025-09-27'),
(16, 'Joaquín',   'Acosta',    'joaquin.acosta@mail.com',   NULL,           '2025-10-05'),
(17, 'Martina',   'Benítez',   'martina.benitez@mail.com',  'Mendoza',      '2025-10-16'),
(18, 'Lautaro',   'Medina',    'lautaro.medina@mail.com',   'Córdoba',      '2025-10-30'),
(19, 'Abril',     'Herrera',   NULL,                        'Salta',        '2025-11-08'),
(20, 'Facundo',   'Suárez',    'facundo.suarez@mail.com',   'Rosario',      '2025-11-21'),
(21, 'Catalina',  'Aguirre',   'cata.aguirre@mail.com',     'Buenos Aires', '2025-12-02'),
(22, 'Bruno',     'Giménez',   'bruno.gimenez@mail.com',    'La Plata',     '2025-12-14'),
(23, 'Renata',    'Molina',    'renata.molina@mail.com',    'Córdoba',      '2025-12-28'),
(24, 'Ignacio',   'Silva',     'ignacio.silva@mail.com',    'San Juan',     '2026-01-06'),
(25, 'Emilia',    'Castro',    'emilia.castro@mail.com',    'Tucumán',      '2026-01-19'),
(26, 'Benjamín',  'Rojas',     'benja.rojas@mail.com',      'Mendoza',      NULL),
(27, 'Delfina',   'Ortiz',     'delfina.ortiz@mail.com',    'Córdoba',      '2026-02-11'),
(28, 'Thiago',    'Núñez',     'thiago.nunez@mail.com',     'Santa Fe',     '2026-02-24'),
(29, 'Antonella', 'Luna',      'anto.luna@mail.com',        NULL,           '2026-03-07'),
(30, 'Ramiro',    'Juárez',    'ramiro.juarez@mail.com',    'Jujuy',        '2026-03-15');


-- CARGA DE DATOS: productos (30 registros)

INSERT INTO productos (id_producto, nombre, categoria, precio, stock) VALUES
(1,  'Notebook 15 pulgadas',   'Electrónica',  850000.00, 12),
(2,  'Smartphone 128GB',       'Electrónica',  420000.00, 25),
(3,  'Auriculares Bluetooth',  'Electrónica',   45000.00, 60),
(4,  'Monitor 24 pulgadas',    'Electrónica',  210000.00, 18),
(5,  'Teclado mecánico',       'Electrónica',   65000.00, 30),
(6,  'Mouse inalámbrico',      'Electrónica',        NULL, 50),
(7,  'Cafetera eléctrica',     'Hogar',          95000.00, 20),
(8,  'Licuadora',              'Hogar',          70000.00, 22),
(9,  'Aspiradora',             'Hogar',         180000.00, 10),
(10, 'Juego de sábanas',       'Hogar',          40000.00, 35),
(11, 'Lámpara de escritorio',  'Hogar',          28000.00, 40),
(12, 'Set de ollas',           'Hogar',         120000.00, 15),
(13, 'Pelota de fútbol',       'Deportes',       32000.00, 45),
(14, 'Bicicleta rodado 29',    'Deportes',      390000.00,  8),
(15, 'Mancuernas 5kg',         'Deportes',       38000.00, 25),
(16, 'Colchoneta de yoga',     'Deportes',       22000.00, 33),
(17, 'Raqueta de tenis',       'Deportes',      110000.00, 14),
(18, 'Mochila de trekking',    'Deportes',       85000.00, 19),
(19, 'Novela clásica',         'Libros',         15000.00, 70),
(20, 'Manual de SQL',          'Libros',         35000.00, 28),
(21, 'Libro de cocina',        'Libros',         24000.00, 31),
(22, 'Atlas ilustrado',        'Libros',         42000.00, 12),
(23, 'Cuento infantil',        'Libros',         12000.00, 55),
(24, 'Remera de algodón',      'Indumentaria',   18000.00, 80),
(25, 'Pantalón de jean',       'Indumentaria',   48000.00, 42),
(26, 'Campera impermeable',    'Indumentaria',  130000.00, 16),
(27, 'Zapatillas urbanas',     'Indumentaria',   98000.00, 27),
(28, 'Gorra deportiva',        'Indumentaria',   14000.00, 65),
(29, 'Diccionario de bolsillo','Libros',              NULL, 20),
(30, 'Tostadora',              'Hogar',          36000.00, 24);


-- CARGA DE DATOS: pedidos (30 registros)
-- precio_unitario = precio cobrado al momento de la venta

INSERT INTO pedidos (id_pedido, id_cliente, id_producto, fecha_pedido, cantidad, precio_unitario) VALUES
(1,  1,  1,  '2026-01-05', 1, 850000.00),
(2,  2,  3,  '2026-01-11', 2,  45000.00),
(3,  3,  7,  '2026-01-17', 1,  95000.00),
(4,  5,  13, '2026-01-23', 3,  32000.00),
(5,  4,  19, '2026-01-29', 2,       NULL),
(6,  9,  2,  '2026-02-03', 1, 420000.00),
(7,  1,  24, '2026-02-09', 4,  18000.00),
(8,  7,  8,  '2026-02-14', 1,  70000.00),
(9,  12, 14, '2026-02-20', 1, 390000.00),
(10, 3,  20, '2026-02-26', 2,  35000.00),
(11, 14, 4,  '2026-03-04', 2,       NULL),
(12, 2,  9,  '2026-03-10', 1, 180000.00),
(13, 15, 25, '2026-03-15', 2,  48000.00),
(14, 1,  5,  '2026-03-21', 1,  65000.00),
(15, 18, 15, '2026-03-28', 4,  38000.00),
(16, 9,  6,  '2026-04-02', 3,  25000.00),
(17, 20, 10, '2026-04-08', 2,  40000.00),
(18, 3,  26, '2026-04-16', 1, 130000.00),
(19, 21, 21, '2026-04-24', 1,       NULL),
(20, 5,  16, NULL,         2,  22000.00),
(21, 12, 1,  '2026-05-06', 1, 870000.00),
(22, 23, 11, '2026-05-12', 2,  28000.00),
(23, 9,  17, '2026-05-19', 1, 110000.00),
(24, 25, 27, '2026-05-25', 2,       NULL),
(25, 14, 12, '2026-05-30', 1, 120000.00),
(26, 27, 22, '2026-06-03', 1,  42000.00),
(27, 1,  18, '2026-06-09', 1,  85000.00),
(28, 2,  2,  NULL,         1, 420000.00),
(29, 29, 23, '2026-06-18', 3,  12000.00),
(30, 18, 3,  '2026-06-27', 1,  47000.00);


-- 1. EXPLORACIÓN INICIAL

-- 1.1 Cantidad de registros por tabla (deben ser 30)
SELECT 'clientes' AS tabla, COUNT(*) AS registros FROM clientes
UNION ALL
SELECT 'productos', COUNT(*) FROM productos
UNION ALL
SELECT 'pedidos', COUNT(*) FROM pedidos;

-- 1.2 Verificación de los tipos de datos (DATE, NUMERIC, etc.)
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN ('clientes', 'productos', 'pedidos')
ORDER BY table_name, ordinal_position;

-- 2. LIMPIEZA DE DATOS

-- 2.1 Conteo de nulos en columnas críticas
-- COUNT(*) cuenta todas las filas y COUNT(columna) solo las no nulas
SELECT 'productos.precio' AS columna, COUNT(*) - COUNT(precio) AS nulos FROM productos
UNION ALL
SELECT 'pedidos.precio_unitario', COUNT(*) - COUNT(precio_unitario) FROM pedidos
UNION ALL
SELECT 'pedidos.fecha_pedido', COUNT(*) - COUNT(fecha_pedido) FROM pedidos
UNION ALL
SELECT 'clientes.fecha_registro', COUNT(*) - COUNT(fecha_registro) FROM clientes
UNION ALL
SELECT 'clientes.email', COUNT(*) - COUNT(email) FROM clientes
UNION ALL
SELECT 'clientes.ciudad', COUNT(*) - COUNT(ciudad) FROM clientes;

-- 2.2 Datos de clientes: se reemplazan los nulos solo al mostrarlos
SELECT id_cliente,
       nombre || ' ' || apellido                     AS cliente,
       COALESCE(email, 'sin email')                  AS email,
       COALESCE(ciudad, 'sin ciudad')                AS ciudad,
       COALESCE(fecha_registro::TEXT, 'sin fecha')   AS fecha_registro
FROM clientes
WHERE email IS NULL OR ciudad IS NULL OR fecha_registro IS NULL
ORDER BY id_cliente;

-- 2.3 Productos sin precio de lista
-- COALESCE prueba las opciones en orden: precio de lista, último precio
-- cobrado y, si nunca se vendió, promedio de la categoría
SELECT p.id_producto,
       p.nombre,
       p.categoria,
       COALESCE(p.precio,
                (SELECT pe.precio_unitario
                 FROM pedidos pe
                 WHERE pe.id_producto = p.id_producto
                   AND pe.precio_unitario IS NOT NULL
                 ORDER BY pe.fecha_pedido DESC NULLS LAST
                 LIMIT 1),
                (SELECT ROUND(AVG(x.precio), 2)
                 FROM productos x
                 WHERE x.categoria = p.categoria)) AS precio_estimado
FROM productos p
WHERE p.precio IS NULL;

-- 2.4 Vista con los pedidos limpios (no modifica los datos originales)
-- Si falta el precio cobrado, se usa el precio de lista del producto.
-- El 0 final es un último resguardo si faltaran ambos.
CREATE OR REPLACE VIEW v_pedidos_limpios AS
SELECT pe.id_pedido,
       pe.id_cliente,
       pe.id_producto,
       pe.fecha_pedido,
       pe.cantidad,
       COALESCE(pe.precio_unitario, pr.precio, 0)               AS precio_final,
       pe.cantidad * COALESCE(pe.precio_unitario, pr.precio, 0) AS importe
FROM pedidos pe
JOIN productos pr ON pr.id_producto = pe.id_producto;

-- 3. ANÁLISIS

-- 3.1 Top 5 clientes por gasto total (GROUP BY + SUM)
SELECT c.id_cliente,
       c.nombre || ' ' || c.apellido AS cliente,
       COUNT(v.id_pedido)            AS cantidad_pedidos,
       SUM(v.importe)                AS gasto_total
FROM clientes c
JOIN v_pedidos_limpios v ON v.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nombre, c.apellido
ORDER BY gasto_total DESC
LIMIT 5;

-- 3.2 Ventas totales por mes (funciones de fecha)
-- Los pedidos sin fecha se muestran aparte para no perder esas ventas
SELECT COALESCE(TO_CHAR(DATE_TRUNC('month', fecha_pedido), 'YYYY-MM'),
                'Sin fecha')  AS mes,
       COUNT(*)               AS cantidad_pedidos,
       SUM(cantidad)          AS unidades,
       SUM(importe)           AS ventas_totales
FROM v_pedidos_limpios
GROUP BY 1
ORDER BY 1;

-- 3.3 Los 3 productos menos vendidos (en unidades)
-- LEFT JOIN incluye los productos que nunca se vendieron
SELECT p.id_producto,
       p.nombre,
       p.categoria,
       COALESCE(SUM(v.cantidad), 0) AS unidades_vendidas
FROM productos p
LEFT JOIN v_pedidos_limpios v ON v.id_producto = p.id_producto
GROUP BY p.id_producto, p.nombre, p.categoria
ORDER BY unidades_vendidas ASC, p.id_producto
LIMIT 3;

-- 3.4 Ranking de pedidos por categoría según su importe
-- PARTITION BY reinicia el ranking en cada categoría.
-- RANK() da la misma posición a los empates y saltea la siguiente.
SELECT p.categoria,
       RANK() OVER (PARTITION BY p.categoria
                    ORDER BY v.importe DESC) AS posicion,
       v.id_pedido,
       p.nombre AS producto,
       v.importe
FROM v_pedidos_limpios v
JOIN productos p ON p.id_producto = v.id_producto
ORDER BY p.categoria, posicion, v.id_pedido;

-- 3.5 (Complementaria) Ventas por categoría y su porcentaje del total
SELECT p.categoria,
       SUM(v.importe) AS ventas,
       ROUND(100.0 * SUM(v.importe) / SUM(SUM(v.importe)) OVER (), 1) AS porcentaje
FROM v_pedidos_limpios v
JOIN productos p ON p.id_producto = v.id_producto
GROUP BY p.categoria
ORDER BY ventas DESC;


-- CTE 1: ventas_mensuales
-- Obtiene el año, mes, categoria y total de ventas.
-- El importe se calcula utilizando el precio del producto.

WITH ventas_mensuales AS (

    SELECT
        EXTRACT(YEAR FROM v.fecha_venta) AS anio,
        EXTRACT(MONTH FROM v.fecha_venta) AS mes,
        c.nombre AS categoria,

        SUM(p.precio) AS total_ventas

    FROM retail.ventas v

    INNER JOIN retail.productos p
        ON v.id_productos = p.id_productos

    INNER JOIN retail.categorias c
        ON p.id_categoria = c.id_categoria

    GROUP BY
        EXTRACT(YEAR FROM v.fecha_venta),
        EXTRACT(MONTH FROM v.fecha_venta),
        c.nombre
),


-- CTE 2: metricas_ventana
-- Calcula dos metricas utilizando funciones de ventana:
--
-- 1. RANK(): clasifica las categorias mas vendidas
--    dentro de cada mes.
--
-- 2. SUM() OVER(): calcula el acumulado de ventas
--    de cada categoria a traves del tiempo.

metricas_ventana AS (

    SELECT
        anio,
        mes,
        categoria,
        total_ventas,

        -- Ranking de ventas por categoria en cada mes
        RANK() OVER (
            PARTITION BY anio, mes
            ORDER BY total_ventas DESC
        ) AS ranking_categoria,

        -- Total acumulado por categoria a traves del tiempo
        SUM(total_ventas) OVER (
            PARTITION BY categoria
            ORDER BY anio, mes
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS ventas_acumuladas,

        -- Promedio mensual de ventas de cada categoria
        AVG(total_ventas) OVER (
            PARTITION BY categoria
        ) AS promedio_categoria

    FROM ventas_mensuales
)


-- CONSULTA FINAL
-- Muestra las metricas y compara las ventas mensuales
-- contra el promedio de ventas de su misma categoria.
--
-- CASE WHEN:
-- Si las ventas son iguales o superiores al promedio:
--     "Exitoso"
-- Si las ventas son inferiores al promedio:
--     "Bajo el promedio"

SELECT
    anio,
    mes,
    categoria,
    total_ventas,
    ranking_categoria,
    ventas_acumuladas,
    ROUND(promedio_categoria::NUMERIC, 2) AS promedio_categoria,

    CASE
        WHEN total_ventas >= promedio_categoria
            THEN 'Exitoso'

        ELSE 'Bajo el promedio'
    END AS resultado_mensual

FROM metricas_ventana

ORDER BY
    anio,
    mes,
    ranking_categoria;

# Curso SQL CoderHouse

# Proyecto Capstone: Análisis Exploratorio de Datos (EDA) en PostgreSQL

## Descripción del proyecto

Este proyecto consiste en realizar un Análisis Exploratorio de Datos (EDA) utilizando PostgreSQL, simulando el flujo de trabajo de un analista de datos: explorar, limpiar, analizar e interpretar un conjunto de datos para obtener información útil para la toma de decisiones de un negocio.

Los datos utilizados son ficticios y fueron creados específicamente para este proyecto académico.

## Problema de negocio

Una tienda online que comercializa productos de electrónica, artículos para el hogar, deportes, libros e indumentaria necesita conocer el comportamiento de sus ventas durante el primer semestre de 2026.

El objetivo es analizar la información disponible para responder las siguientes preguntas:

1. ¿Cuáles son los cinco clientes que más dinero gastaron?
2. ¿Cómo evolucionaron las ventas mes a mes?
3. ¿Cuáles son los tres productos menos vendidos?
4. ¿Cuáles son los pedidos de mayor importe dentro de cada categoría?

A partir de estas consultas se busca identificar oportunidades de mejora, conocer el comportamiento de los clientes y detectar productos con bajo nivel de ventas.

## Tecnologías utilizadas

- PostgreSQL.
- SQL.
- pgAdmin 4 (herramienta de administración de PostgreSQL).

## Estructura del proyecto

El repositorio está organizado en tres archivos principales:

| Archivo | Descripción |
|---|---|
| `estructura.sql` | Creación de las tablas e inserción de los datos. |
| `analisis.sql` | Exploración, limpieza y consultas de análisis. |
| `README.md` | Documentación del proyecto, resultados y conclusiones. |

## Modelo de datos

El proyecto utiliza tres tablas relacionadas entre sí, con 30 registros cada una.

### Tabla `clientes`

Contiene la información de los clientes registrados en la tienda.

- `id_cliente`: identificador único del cliente (PRIMARY KEY).
- `nombre`: nombre del cliente.
- `apellido`: apellido del cliente.
- `email`: correo electrónico.
- `ciudad`: ciudad de residencia.
- `fecha_registro`: fecha en la que se registró el cliente.

### Tabla `productos`

Almacena la información de los productos comercializados.

- `id_producto`: identificador único del producto (PRIMARY KEY).
- `nombre`: nombre del producto.
- `categoria`: categoría a la que pertenece.
- `precio`: precio de lista del producto.
- `stock`: cantidad disponible en inventario.

### Tabla `pedidos`

Registra las compras realizadas por los clientes.

- `id_pedido`: identificador único del pedido (PRIMARY KEY).
- `id_cliente`: identificador del cliente (FOREIGN KEY).
- `id_producto`: identificador del producto (FOREIGN KEY).
- `fecha_pedido`: fecha en la que se realizó el pedido.
- `cantidad`: unidades compradas.
- `precio_unitario`: precio cobrado por unidad al momento de la venta.

**Relaciones:** cada pedido está asociado a un cliente y a un producto mediante claves foráneas.

Los importes monetarios utilizan el tipo de dato `NUMERIC(12,2)` y las fechas utilizan `DATE`. Los valores monetarios están expresados en pesos argentinos (ARS).

## Cómo ejecutar el proyecto

### 1. Crear la base de datos

El archivo estructura.sql contiene el siguiente comando para crear la base de datos:

```sql
CREATE DATABASE capstone_project;
```

**Importante:** la creación de la base de datos se realiza por separado. El archivo `estructura.sql` debe contener únicamente la creación de las tablas y la inserción de los datos.

### 2. Ejecutar los scripts con pgAdmin 4

1. Abrir pgAdmin 4 y conectarse al servidor PostgreSQL.
2. Crear la base de datos `capstone_project`.
3. Seleccionar la base de datos y abrir el Query Tool.
4. Abrir y ejecutar el archivo `estructura.sql`.
5. Una vez creadas las tablas y cargados los registros, abrir `analisis.sql`.
6. Ejecutar las consultas de análisis de forma individual para visualizar los resultados.

### 3. Ejecutar los scripts desde la terminal

También es posible ejecutar el proyecto utilizando `psql`:

```bash
psql -U postgres -c "CREATE DATABASE capstone_project;"

psql -U postgres -d capstone_project -f estructura.sql

psql -U postgres -d capstone_project -f analisis.sql
```

Reemplazar `postgres` por el usuario correspondiente si se utiliza otro usuario de PostgreSQL.

## Exploración y limpieza de datos

Antes de realizar el análisis, se verificó la cantidad de registros de cada tabla y los tipos de datos utilizados.

Se identificaron valores nulos en distintas columnas:

| Tabla | Columna | Cantidad de nulos |
|---|---|---:|
| clientes | email | 3 |
| clientes | ciudad | 3 |
| clientes | fecha_registro | 2 |
| productos | precio | 2 |
| pedidos | precio_unitario | 4 |
| pedidos | fecha_pedido | 2 |

### Gestión de valores nulos

Para gestionar los valores faltantes en los precios se utilizó la función `COALESCE`.

Se creó una vista llamada `v_pedidos_limpios`, que permite trabajar con los pedidos sin modificar los registros originales.

La lógica aplicada es la siguiente:

1. Se utiliza primero el precio unitario registrado en el pedido.
2. Si ese valor es nulo, se utiliza el precio de lista del producto.
3. Si ambos valores son nulos, se utiliza cero como último valor de respaldo.

Ejemplo:

```sql
COALESCE(pe.precio_unitario, pr.precio, 0) AS precio_final
```

También se utiliza esta lógica para calcular el importe total de cada pedido:

```sql
pe.cantidad * COALESCE(pe.precio_unitario, pr.precio, 0) AS importe
```

En cuanto a las fechas, los pedidos que no tienen una fecha registrada se agrupan bajo la categoría **"Sin fecha"**, evitando perder esas operaciones del análisis general.

Los valores nulos de email, ciudad y fecha de registro de los clientes se identificaron durante la exploración, pero se conservaron en las tablas originales.

## Análisis y hallazgos principales

A partir de las consultas SQL se obtuvieron los siguientes resultados.

### 1. Top 5 clientes por gasto total

Se utilizó `GROUP BY` junto con `SUM()` para calcular cuánto gastó cada cliente y obtener los cinco primeros puestos.

| Cliente | Cantidad de pedidos | Gasto total |
|---|---:|---:|
| Franco Álvarez | 2 | $1.260.000 |
| Lucía Gómez | 4 | $1.072.000 |
| Martín Pérez | 3 | $690.000 |
| Julieta Romero | 3 | $605.000 |
| Santiago Ramírez | 2 | $540.000 |

**Interpretación:**

Los cinco clientes con mayor gasto concentran aproximadamente el 77 % de las ventas totales.

Esto representa una concentración importante de los ingresos en un grupo reducido de compradores. Además, de los 30 clientes registrados, solamente 17 realizaron al menos una compra.

Sería conveniente implementar estrategias de fidelización para mantener a los clientes más activos y desarrollar acciones comerciales para incentivar a quienes todavía no realizaron compras.

### 2. Ventas totales por mes

Se utilizaron funciones de fecha como `DATE_TRUNC()` y `TO_CHAR()` para agrupar las ventas según el mes en el que se realizaron.

| Mes | Cantidad de pedidos | Ventas totales |
|---|---:|---:|
| Enero | 5 | $1.161.000 |
| Febrero | 5 | $1.022.000 |
| Marzo | 5 | $913.000 |
| Abril | 4 | $309.000 |
| Mayo | 5 | $1.352.000 |
| Junio | 4 | $210.000 |
| Sin fecha | 2 | $464.000 |

**Interpretación:**

Mayo fue el mes con mayores ventas, alcanzando un total de $1.352.000. Sin embargo, este resultado está fuertemente influenciado por la venta de una notebook de $870.000.

Por otro lado, abril y junio registraron los niveles más bajos de ventas entre los meses analizados.

También se identificaron dos pedidos sin fecha registrada, que representan aproximadamente el 8,5 % de las ventas totales.

Es importante mejorar la carga de información y establecer la fecha del pedido como un dato obligatorio para facilitar futuros análisis temporales.

### 3. Los tres productos menos vendidos

Se utilizó `LEFT JOIN` para incluir todos los productos, incluso aquellos que no registraron ventas.

Mediante `SUM()` y `COALESCE()` se calcularon las unidades vendidas, asignando cero a los productos sin movimientos.

| Producto | Categoría | Unidades vendidas |
|---|---|---:|
| Gorra deportiva | Indumentaria | 0 |
| Diccionario de bolsillo | Libros | 0 |
| Tostadora | Hogar | 0 |

**Interpretación:**

Los tres productos identificados no registraron ninguna venta durante el período analizado.

Sin embargo, todos cuentan con unidades disponibles en stock.

Se podrían implementar promociones, descuentos o combos para intentar mejorar su rotación antes de realizar nuevas compras de inventario.

Además, el diccionario de bolsillo no tiene un precio de lista registrado, por lo que sería conveniente revisar ese dato.

### 4. Ranking de pedidos por categoría

Se utilizó la función de ventana `RANK()` junto con `PARTITION BY` para generar un ranking de pedidos según su importe, reiniciando las posiciones para cada categoría.

Los resultados de los primeros puestos fueron:

| Categoría | Producto del pedido destacado | Importe del pedido | Ventas de la categoría | Participación |
|---|---|---:|---:|---:|
| Electrónica | Notebook 15 pulgadas | $870.000 | $3.257.000 | 60,0 % |
| Deportes | Bicicleta rodado 29 | $390.000 | $877.000 | 16,1 % |
| Hogar | Aspiradora | $180.000 | $601.000 | 11,1 % |
| Indumentaria | Zapatillas urbanas | $196.000 | $494.000 | 9,1 % |
| Libros | Manual de SQL | $70.000 | $202.000 | 3,7 % |

**Interpretación:**

Electrónica es la categoría con mayor participación en las ventas, representando aproximadamente el 60 % del total.

También se observa que existen pedidos con el mismo importe dentro de una categoría. En esos casos, la función `RANK()` asigna la misma posición a los pedidos empatados y saltea la posición siguiente.

Este análisis permite identificar los productos que generan mayores ingresos dentro de cada categoría y reconocer cuáles tienen mayor peso comercial.

## Conclusiones y recomendaciones

A partir del análisis realizado se pueden destacar las siguientes conclusiones:

- **Fidelizar a los mejores clientes:** implementar beneficios, descuentos o promociones para incentivar las compras recurrentes.
- **Incentivar a nuevos compradores:** desarrollar campañas dirigidas a los 13 clientes que todavía no realizaron ninguna compra.
- **Diversificar las ventas:** reducir la dependencia de la categoría Electrónica impulsando las ventas de Deportes y Hogar.
- **Mejorar la rotación del inventario:** evaluar promociones para los productos que no registraron ventas.
- **Mejorar la calidad de los datos:** establecer como obligatorios los campos críticos, especialmente el precio y la fecha de cada pedido.

## Limitaciones del análisis

Es importante tener en cuenta que el conjunto de datos utilizado es ficticio y contiene solamente 30 registros por tabla.

Por este motivo, los resultados sirven como ejercicio práctico para aplicar técnicas de análisis exploratorio de datos, pero no permiten establecer conclusiones definitivas sobre el comportamiento de un negocio real.

Además, cuando falta el precio unitario de un pedido, se utiliza el precio de lista del producto como alternativa. Esto representa una estimación, ya que el precio efectivamente cobrado podría haber sido diferente.

Finalmente, los pedidos sin fecha registrada no pueden asignarse a un mes específico, aunque sí se incluyen en los resultados generales de ventas.

---

**Proyecto desarrollado con PostgreSQL como práctica de análisis exploratorio de datos (EDA).**

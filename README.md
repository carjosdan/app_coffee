# app_coffee

Este proyecto consiste en un sistema inteligente de gestión y pedidos en tiempo real para cafeterías o restaurantes.
Esto quiere decir que, es el software que conecta de forma inmediata todo lo que ocurre en un local: desde que el cliente pide su café hasta que el encargado de compras sabe qué ingredientes reponer, logrando que el servicio sea rapido y sin errores.

El sistema funciona conectando 4 pantallas diferentes según quién la esté usando:
• Para el Cliente (Kiosco o QR): Una pantalla táctil o un menú en el móvil donde viene las fotos de la comida, personaliza su pedido (por ejemplo, café con leche de almendras) y hace la orden sin hacer filas.
• Para el despachador (Tablet o Móvil): Una pantalla donde viene el mapa de las mesas, sabe qué pedidos están listos para levantar a la mesa, procesa los cobros y recibe avisos cuando la cocina termina un plato.
• Para el Cocinero o Barista (Pantalla de Cocina): Un monitor digital que reemplaza los viejos tickets de papel. Muestra los pedidos en orden de llegada, avisa si un plato se está retrasando con un temporizador y se limpia con un solo toque cuando el pedido está listo.
• Para el Administrador (Panel de Control): Una pantalla inteligente que suma todo lo que se ha vendido en el día para decirle exactamente qué insumos se están agotando (por ejemplo: "Se han gastado 20 litros de leche entera, queda poca").

### Roles de Usuario (Experiencias)
1. **Consumidor:(consumer)** Interfaz tipo kiosco auto-servicio o QR en mesa para ordenar de forma ágil y visual.
2. **Despachador:(staff)** Terminal móvil o tablet para gestionar las mesas, procesar pagos y entregar pedidos listos.
3. **Cocinero / Barista:(kitchen)** Pantalla de KDS (*Kitchen Display System*) estática para ver la cola de producción en tiempo real y marcar platos listos.
4. **Centro de Compras (Analista / Administrador):(analitics)** Panel de control consolidado para revisar insumos vendidos en tiempo real, generar la lista agregada de compras del día y supervisar inventario crítico.

---

## 2. Descripción Detallada de las Funcionalidades

### Capa de Negocio Básica (Común) 
* **Sincronización Local Reactiva:** Actualizaciones de estado instantáneas entre la barra, cocina y el kiosco sin necesidad de recargar la interfaz.
* **Gestión de Estados de un Pedido:** `Creado` 
$lightarrow$ `En Preparación` 
$lightarrow$ `Listo para Entrega` 
$lightarrow$ `Entregado` 
$lightarrow$ `Pagado/Cerrado`.

### Funcionalidades por Experiencia
* **Consumidor:**
  * Catálogo visual segmentado por categorías (Cafés, Repostería, Salados).
  * Personalización básica de producto (Ej: tipo de leche, azúcar).
  * Generación de código QR del pedido / Número de orden en pantalla. 
* **Despachador:**
  * Mapa visual de mesas o listado de órdenes para llevar (*Take Away*).  
  * Notificación visual y auditiva cuando Cocina marca un pedido como "Listo".
  * Pasarela local para marcar pedidos como pagados, ingresando al detalle por mesa (Efectivo/Datafono externo).
* **Cocinero / Barista:**
  * Vista de tarjetas ordenadas por orden cronológico (FIFO).
  * Temporizador de retraso integrado por tarjeta de pedido.
  * Botón único táctil para despachar el producto completo o ítems parciales.
* **Centro de Compras:**
  * Vista consolidada de demanda de materias primas (Ej: "Total Leche Entera requerida según pedidos").
  * Exportación rápida de insumos críticos agotados.

---

## 3. Arquitectura y Estructura en Flutter

### Árbol de Directorios Sugerido (Clean Architecture + Features)
```text
lib/
├── app/
│   ├── config/          # Rutas, temas globales e inyección de dependencias
│   └── constants/       # Colores, strings y assets comunes
├── core/
│   ├── network/         # Cliente HTTP / WebSockets locales
│   └── utils/           # Helper de impresión nativa y formateadores
└── features/
    ├── consumer/        # Capa del Consumidor
    ├── staff/           # Capa del Despachador
    ├── kitchen/         # Capa de la Cocina (KDS)
    └── analytics/       # Capa del Centro de Compras
        ├── data/        # Repositorios, Modelos y DataSources
        ├── domain/      # Entidades y Casos de Uso (Use Cases)
        └── presentation/# Widgets, Screens y Controladores de Estado (Bloc/Riverpod)
```

---

## 4. Pantallas Necesarias y Flujos de Navegación

Definimos formalmente **4 interfaces independientes** que conviven en el mismo binario multi-perfil o se segmentan en el despliegue:

| Código      | Pantalla                         | Rol        | Propósito Principal                                                       |
| :---------- | :------------------------------- | :--------- | :------------------------------------------------------------------------ |
| **SCR-SS**  | Pantalla de configuración inicial | setup    | pantalla donde se configurará por hardware y de manera fija las pantallas de staff, kitchen y analytics. |
| **SCR-00**  | pantalla de splash            | Consumidor | Carga del sistema.           |
| **SCR-01**  | Kiosco Digital / Menú            | Consumidor | Selección visual del producto, carrito y confirmación de orden.           |
| **SCR-02**  | Consola de Despacho y Mesas      | Despachador| Control de estados de entrega, cobros rápidos y asignación física.        |
| **SCR-03**  | Monitor KDS de Cocina            | Cocinero   | Visualización Kanban de comandas en preparación con alertas de tiempo.    |
| **SCR-04**  | Consolidado de Insumos y Compras | Compras    | Lista maestra agregada de productos vendidos para la reposición de stock. |

### Navegación y Enrutamiento (Estructura de Control)
* **Mecanismo:** Utilizaremos `go_router` o `AutoRoute` con **rutas protegidas por perfiles**. Al iniciar la aplicación en el dispositivo local de la tienda, una pantalla de configuración inicial (*Setup Screen*) permite asignar permanentemente el rol de ese terminal (Ej: Kiosco Mesa 1, Tablet Camarero A, Pantalla Cocina Central, PC Oficina Compras).
* **Estructura del Router:**
  * `/setup` -> Configuración local del rol del hardware.
  * `/consumer/menu` -> Vista Kiosco con persistencia de sesión anónima por orden o vista de móvil.
  * `/staff/dashboard` -> Vista dividida (Mesas / Órdenes activas).
  * `/kitchen/kds` -> Interfaz en cuadrícula bloqueada en orientación horizontal.
  * `/analytics/purchases` -> Panel de control de insumos con tablas extensas de datos.

---

## 5. Diseño UX (Experiencia de Usuario)

### Principios UX del MVP Local
* **Cero Fricción Cognitiva:** Menos de 3 clics en cualquier pantalla para completar la acción crítica del rol.
* **Operación de Alto Impacto Táctil:** Botones con áreas de contacto masivas (mínimo de 48x48 dp, 64x64 dp en tablets) pensados para dedos mojados o con guantes (Cocina/Barra).
* **Feedback Inmediato:** Uso de transiciones fluidas de estado y soporte acústico (alertas de sonido) en cocinas ruidosas cuando cae una orden.

### Flujo de Datos UX (Data Journey)
1. **Consumidor** crea orden $lightarrow$ Transmisión local instantánea $lightarrow$ **Cocina** recibe tarjeta parpadeante en verde.
2. **Cocinero** presiona "Preparar" $lightarrow$ **Despachdor** ve estado "En preparación" en su listado.
3. **Cocinero** finaliza $lightarrow$ Suena pitido $lightarrow$ Tarjeta pasa al monitor del **Despachador** en sección "Listo para Servir".

---

## 6. Diseño UI (Estructura y Wireframe Visual)

A continuación se detalla la maquetación exacta en componentes Flutter para simular interfaces limpias, ordenadas y de alto contraste.

### SCR-01: Menú Consumidor (Kiosco)
```text
+-----------------------------------------------------------------------+
|  [Logo Café]                       Categorías: ( Cafés ) [Jugos] [Pan]|
+-----------------------------------------------------------------------+
|  +-----------------------+  +-----------------------+  +------------+ |
|  | [Imagen Cappuccino]   |  | [Imagen Espresso]     |  | [Imagen]   | |
|  | Cappuccino Italiano   |  | Espresso Doble        |  | Croissant  | |
|  | €3.50                 |  | €2.50                 |  | €2.80      | |
|  | [ + Agregar ]         |  | [ + Agregar ]         |  | [ + Add ]  | |
|  +-----------------------+  +-----------------------+  +------------+ |
+-----------------------------------------------------------------------+
|  ITEMS EN CARRITO: 2                              [ CONFIRMAR €6.00 ] |
+-----------------------------------------------------------------------+
```

### SCR-02: Consola de Despacho (Despachador)
```text
+-----------------------------------------------------------------------+
|  Filtros: [ Todos ] [ Pendiente Pago ] [ Por Entregar ]               |
+-----------------------------------------------------------------------+
|  Orden #104 - Mesa 4     |  Orden #105 - Para Llevar              |
|  - 1x Latte Grande (Frío)  |  - 2x Americano                          |
|  - 1x Muffin de Arándanos  |  Estado: LISTO PARA ENTREGA              |
|  Estado: EN PREPARACIÓN    |                                          |
|  [ Ver Detalles ]          |  [ MARCAR ENTREGADO ]  [ COBRAR (€5.00) ]|
+-----------------------------------------------------------------------+
```

### SCR-03: KDS Monitor (Cocina)
```text
+------------------------------------+-----------------------------------+
| ORDEN #104 [Mesa 4]  Hace: 4 min | ORDEN #106 [Llevar]  Hace: 1 min|
+------------------------------------+-----------------------------------+
| [ ] 1x Latte Grande                | [ ] 1x Espresso Cortado           |
|     * Leche de Almendras           | [ ] 1x Tarta de Queso             |
| [ ] 1x Muffin de Arándanos         |                                   |
|                                    |                                   |
| [ INICIAR PREPARACIÓN ]            | [ MARCAR COMO LISTO ]             |
+------------------------------------+-----------------------------------+
```

### SCR-04: Centro de Compras (Lista Consolidada de Pedidos e Insumos)
```text
+-----------------------------------------------------------------------+
| PANEL DE SUMINISTROS Y PEDIDOS TOTALES          [ Exportar CSV / PDF ]|
+-----------------------------------------------------------------------+
| Producto Vendido      | Cantidad Total | Insumo Base Estimado         |
+-----------------------+----------------+------------------------------+
| Cappuccino Italiano   | 45 Unidades    | 6.7 Litros de Leche Entera   |
| Latte Grande          | 30 Unidades    | 9.0 Litros de Leche Almendra |
| Espresso Doble        | 60 Unidades    | 1.2 Kg Grano de Café Blend   |
| Croissant Mantequilla | 20 Unidades    | 20 Unidades congeladas A-01  |
+-----------------------------------------------------------------------+
| ALERTAS DE ABASTO: ¡Grano de Café Blend por debajo del stock mínimo!  |
+-----------------------------------------------------------------------+
```

### UI MÓVIL CONSUMIDOR -> QR
### =====================================================================
### SCR-00: BIENVENIDA / SPLASH SCREEN 
### =====================================================================
```text
+-----------------------------------------------------------------------+
|                                                                       |
|                          [ (o) Icono Perfil ]                         |
|                                                                       |
|                         +-------------------+                         |
|                         |                   |                         |
|                         |    [Imagen de]    |                         |
|                         |  [Taza de Café]   |                         |
|                         |  [con Salpicadura]|                         |
|                         |                   |                         |
|                         +-------------------+                         |
|                                                                       |
|                          Mantente concentrado                         |
|                                                                       |
|             Llena tu taza con la opción que prefieras para            |
|             mantenerte concentrado y despierto. Contamos con          |
|             una variada carta de cafés, incluyendo cafés con          | 
|             leche y capuchinos calientes.                             |
|                                                                       |
|                                                                       |
|                                                                       |
+-----------------------------------------------------------------------+
``` 
### =====================================================================
### SCR-01: CATÁLOGO / MENÚ SCREEN 
### =====================================================================
```text
+-----------------------------------------------------------------------+
| [:: Menú]                                        [ (o) Avatar Usuario]|
|                                                                       |
|  Find the best                                                        |
|  Coffee to your taste                                                 |
|                                                                       |
|  +--------------------------------------------+  +-----------------+  |
|  | [Q] Find your coffee...                    |  | [= Filtros]     |  |
|  +--------------------------------------------+  +-----------------+  |
|                                                                       |
|--Categorías:----------------------------------------------------------|
|                                                                       |
|         ( Espresso ) [ Café c/Leche ] [ Cappuccino ]  [ Cafetería ]   |
|               •                                                       |
|-----------------------------------------------------------------------|
|  +-----------------------+           +-----------------------+        |
|  | [* 4.5]               |           | [* 4.5]               |        |
|  |  +-----------------+  |           |  +-----------------+  |        |
|  |  | [Img Espresso]  |  |           |  | [Img Espresso2] |  |        |
|  |  +-----------------+  |           |  +-----------------+  |        |
|  | Espresso              |           | Espresso              |        |
|  | con Leche avena       |           | con  leche            |        |
|  | €4.20         [ + ]   |           | €4.20         [ + ]   |        |
|  +-----------------------+           +-----------------------+        |
|                                                                       |
|  Special for you                                                      |
|  +-----------------------------------------------------------------+  |
|  | +------------------+   Specially mixed and brewed               |  |
|  | | [Img Promo Café] |   whivh you must try!                      |  |
|  | +------------------+                                            |  |
|  +-----------------------------------------------------------------+  |
|  [H] Home     [<3] Favs     [O] Bolsa     [(o)] Campana     [=] Perfil|
+-----------------------------------------------------------------------+
```
### =====================================================================
### SCR-01: DETALLE DEL PRODUCTO
### =====================================================================
```text
+-----------------------------------------------------------------------+
|  [ < ] Volver                                          [ <3 ] Favorito|
|  +-----------------------------------------------------------------+  |
|  |                                                                 |  |
|  |                    [ Imagen Café de Arriba ]                    |  |
|  |                      ( Corazón Latte Art )                      |  |
|  |                                                                 |  |
|  +-----------------------------------------------------------------+  |
|  Espresso                   (o) Coffee       (o) Chocolate            |
|  con chocolate              Tostado medio                             |
|  [* 4.8 (6,098)]                                                      |
|                                                                       |
|  Descripción                                                          |
|  Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vel         |
|  tincidunt et ullamcorper eu, vivamus semper... Read More             |
|                                                                       |
|  Choice of Chocolate                                                  |
|  ( Chocolate Blanco )    [ Chocolate Leche ]      [ Chocolate negro ] |
|                                                                       |
|  Tamaño                                           Cantidad            |
|  ( S )  [ M ]  [ L ]                              [ - ]  1  [ + ]     |
|                                                                       |
|  Precio                                                               |
|  € 4.20                                          [  comprar ya  ]     |
+-----------------------------------------------------------------------+
```
### =====================================================================
### SCR-01: CARRITO DE COMPRAS 
### =====================================================================
```text
+-----------------------------------------------------------------------+
|  [ < ] Volver                     Carta                    [ Basket ] |
|                                                                       |
|  Items (20)                                                           |
|  +-----------------------------------------------------------------+  |
|  | (v) [Img] Cappucinno con chocolate      Es €10.00               |  |
|  |                                         [ - ]  1  [ + ]         |  |
|  +-----------------------------------------------------------------+  |
|  | (v) [Img] Cappucinno con avena leche    Es €18.00               |  |
|  |                                         [ - ]  2  [ + ]         |  |
|  +-----------------------------------------------------------------+  |
|  | ( ) [Img] Espresso con avena leche      Es €12.00    +--------+ |  |
|  |                                         [ - ] 1 [+]  | [Elim] | |  |
|  +-----------------------------------------------------------------+  |
|  | (v) [Img] Lattee con avena leche        Es €8.00                |  |
|  |                                         [ - ]  1  [ + ]         |  |
|  +-----------------------------------------------------------------+  |
|                                                                       |
|  [I] Inicio   [<3] Favs     [O] Bolsa     [(o)] Campana     [=] Perfil|
+-----------------------------------------------------------------------+
```

---

## 7. Conexiones Externas y Stack Tecnológico Local

Para garantizar la fiabilidad del entorno local sin dependencia de internet, la arquitectura de red se estructurará de la siguiente forma:

1. **Base de Datos y Backend Local:** Servidor embebido centralizado en la tienda física (Raspberry Pi 5 -modelo teórico-) corriendo una instancia de **Local (Docker)** -modelo real- con un servidor y modelo en **MySQL** o un servidor **PocketBase** -teórico posible-, sujeto a la clase práctica.

2. **Estrategia de Conexión en Flutter:**
   * **WebSockets / gRPC:** Conexión bidireccional continua para la actualización en tiempo real del KDS y la terminal del camarero.
   * **Manejo de Estado en Flutter:** `flutter_bloc` acoplado con streams nativos del WebSocket para emitir nuevos estados de UI de manera determinista.

3. **Impresión Térmica Nativa (Protocolo ESC/POS):** Conexión directa desde la app vía red local (TCP/IP a impresoras de ticket Epson/Star Micronics) o Bluetooth para la emisión automática de tickets de producción en la barra/cocina si fuera necesario. 
-Solo para el escenario teórico-


## 8. Diseño y colores

#### POSIBLE PALETA Y TONOS

  **basicos**
```text
• #1C1B1A: Negro carbón / Negro suave
• #FFFFFF: Blanco puro
• #FBFBF7 Alabastro Primario 
• #4E3629 Marrón Secundario
• #388E3C Matcha Éxito
• #53765C Verde Musgo
• #D32F2F Rojo Peligro
• #FF0000 Rojo Favorito
• #F37E33: Naranja calabaza 
```
  **Consola de despacho**
```text
• #796F68 Gris Pardo
• #A16F39: Marrón ocre
• #927057: Marrón terracota suave
• #342B26: Marrón chocolate oscuro
• #E9E3DD: Blanco hueso
• #ECE0D1: Almendra
```
  **Cocina**
```text
• #1B1D29: Azul noche muy oscuro
• #393D4E: Azul pizarra oscuro
• #303445: Azul de la marina oscuro
• #444858: Gris asfalto azulado
• #AFB0BA: Gris plateado claro
• #94B09A: Verde eucalipto
• #CFAC8F: Arena torrada
```
  **Móvil**
```text
• #967259: Marrón avellana
• #38220F: Sepia oscuro
```










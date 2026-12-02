# Casos de Uso
**Proyecto:** Aplicación móvil de pedidos para la Cafetería Universitaria TESE  
**Responsable:** Samantha Guadalupe García García  
**Rol:** Analista de Requerimientos y Procesos  
**Fecha:** 25 de noviembre de 2026  

---

## Actores del sistema

| Actor | Descripción |
|-------|-------------|
| **Usuario (Estudiante)** | Persona que consulta el menú y realiza pedidos desde la app |
| **Administrador** | Personal autorizado que gestiona el menú y los pedidos |
| **Sistema** | La aplicación móvil TESE |

---

## CU-01: Iniciar sesión

| Campo | Descripción |
|-------|-------------|
| **Nombre** | Iniciar sesión |
| **Actor** | Usuario / Administrador |
| **Precondición** | El usuario tiene una cuenta registrada |
| **Flujo principal** | 1. El usuario abre la app. 2. Ingresa su correo y contraseña. 3. Presiona "Iniciar sesión". 4. El sistema valida las credenciales. 5. El sistema redirige a la pantalla principal. |
| **Flujo alternativo** | Si los datos son incorrectos, el sistema muestra un mensaje de error. |
| **Postcondición** | El usuario accede a la pantalla principal de la app. |

---

## CU-02: Consultar menú

| Campo | Descripción |
|-------|-------------|
| **Nombre** | Consultar menú |
| **Actor** | Usuario |
| **Precondición** | El usuario ha iniciado sesión |
| **Flujo principal** | 1. El usuario presiona "Realizar pedido" o "Menú" en la pantalla principal. 2. El sistema muestra las categorías: Bebidas, Alimentos, Extras. 3. El usuario selecciona una categoría. 4. El sistema muestra los productos con nombre, descripción y precio. |
| **Flujo alternativo** | El usuario puede usar la barra de búsqueda para encontrar un producto específico. |
| **Postcondición** | El usuario visualiza los productos disponibles. |

---

## CU-03: Realizar pedido

| Campo | Descripción |
|-------|-------------|
| **Nombre** | Realizar pedido |
| **Actor** | Usuario |
| **Precondición** | El usuario ha consultado el menú |
| **Flujo principal** | 1. El usuario presiona "+" en un producto. 2. El producto se agrega al carrito. 3. El usuario puede aumentar o disminuir cantidades. 4. El usuario presiona "Tu pedido" (carrito). 5. El sistema muestra el resumen con el total. 6. El usuario presiona "Confirmar pedido". 7. El sistema genera un número de pedido. |
| **Flujo alternativo** | Si el carrito está vacío, el sistema muestra un mensaje indicándolo. |
| **Postcondición** | El pedido queda registrado y el sistema muestra el número de pedido. |

---

## CU-04: Rastrear pedido

| Campo | Descripción |
|-------|-------------|
| **Nombre** | Rastrear pedido |
| **Actor** | Usuario |
| **Precondición** | El usuario tiene un pedido activo |
| **Flujo principal** | 1. El usuario presiona "Mi pedido" en la pantalla principal. 2. El sistema muestra el número de pedido y su estado actual. 3. La barra de progreso indica: En cocina → Preparando → Listo. |
| **Flujo alternativo** | Si no hay pedido activo, el sistema muestra el número del último pedido. |
| **Postcondición** | El usuario conoce el estado actual de su pedido. |

---

## CU-05: Recibir notificaciones

| Campo | Descripción |
|-------|-------------|
| **Nombre** | Recibir notificaciones |
| **Actor** | Usuario |
| **Precondición** | El usuario tiene notificaciones activadas |
| **Flujo principal** | 1. El sistema genera una notificación cuando el pedido cambia de estado. 2. El usuario presiona "Notificaciones" en la pantalla principal. 3. El sistema muestra la lista de avisos con fecha y hora. 4. El usuario puede marcar como leídas o eliminar notificaciones. |
| **Flujo alternativo** | El usuario puede deslizar una notificación para eliminarla. |
| **Postcondición** | El usuario está informado sobre el estado de sus pedidos. |

---

## CU-06: Gestionar menú (Administrador)

| Campo | Descripción |
|-------|-------------|
| **Nombre** | Gestionar menú |
| **Actor** | Administrador |
| **Precondición** | El administrador ha iniciado sesión con credenciales de administrador |
| **Flujo principal** | 1. El administrador accede al módulo de administración. 2. El sistema muestra la lista de productos. 3. El administrador puede agregar un producto nuevo, editar uno existente o eliminar uno. 4. El sistema actualiza el menú en tiempo real. |
| **Flujo alternativo** | Si el administrador ingresa datos incompletos, el sistema solicita completarlos. |
| **Postcondición** | El menú queda actualizado y los cambios son visibles para los usuarios. |

---

## CU-07: Ver pantalla fuera de horario

| Campo | Descripción |
|-------|-------------|
| **Nombre** | Ver pantalla fuera de horario |
| **Actor** | Usuario |
| **Precondición** | La hora actual está fuera del horario de atención (7:00 a.m. – 3:00 p.m.) |
| **Flujo principal** | 1. El usuario abre la app fuera del horario. 2. El sistema detecta que la cafetería está cerrada. 3. El sistema muestra la pantalla "La cafetería está cerrada" con el horario de atención. 4. El usuario puede presionar "Avisarme cuando abra" para recibir una notificación. |
| **Postcondición** | El usuario conoce el horario de atención y puede solicitar una notificación de apertura. |

---

*Documento elaborado por Samantha Guadalupe García García — Analista de Requerimientos y Procesos*

# Levantamiento de Requerimientos
**Proyecto:** Aplicación móvil de pedidos para la Cafetería Universitaria TESE  
**Responsable:** Samantha Guadalupe García García  
**Rol:** Analista de Requerimientos y Procesos  
**Fecha:** 25 de noviembre de 2026  
**Docente:** Juan Alberto Flores González  

---

## 1. Descripción general del sistema

La aplicación móvil de la Cafetería TESE permite a los estudiantes y personal universitario consultar el menú, realizar pedidos desde su celular y dar seguimiento al estado de su pedido. El personal de la cafetería puede gestionar los pedidos y el horario de atención desde un módulo de administración.

---

## 2. Requerimientos funcionales

Los requerimientos funcionales describen lo que el sistema debe hacer.

| ID | Requerimiento | Prioridad |
|----|--------------|-----------|
| RF-01 | El sistema debe permitir al usuario iniciar sesión con correo y contraseña | Alta |
| RF-02 | El sistema debe mostrar el menú de productos organizado por categorías (Bebidas, Alimentos, Extras) | Alta |
| RF-03 | El usuario debe poder buscar productos por nombre | Media |
| RF-04 | El usuario debe poder agregar productos al carrito con el botón "+" | Alta |
| RF-05 | El usuario debe poder modificar la cantidad de productos en el carrito | Alta |
| RF-06 | El sistema debe calcular y mostrar el total del pedido automáticamente | Alta |
| RF-07 | El usuario debe poder confirmar su pedido y recibir un número de pedido | Alta |
| RF-08 | El sistema debe mostrar el estado del pedido: En cocina, Preparando, Listo | Alta |
| RF-09 | El sistema debe enviar notificaciones cuando el pedido esté listo | Alta |
| RF-10 | El sistema debe mostrar una pantalla de "Cafetería cerrada" fuera del horario de atención | Media |
| RF-11 | El administrador debe poder iniciar sesión con credenciales especiales | Alta |
| RF-12 | El administrador debe poder agregar, editar y eliminar productos del menú | Alta |
| RF-13 | El administrador debe poder configurar el horario de atención | Media |
| RF-14 | El administrador debe poder ver los pedidos entrantes | Alta |
| RF-15 | El sistema debe contar con un módulo de accesibilidad con alto contraste, texto ajustable y vibración | Media |

---

## 3. Requerimientos no funcionales

Los requerimientos no funcionales describen cómo debe comportarse el sistema.

| ID | Requerimiento | Categoría |
|----|--------------|-----------|
| RNF-01 | La aplicación debe responder en menos de 3 segundos | Rendimiento |
| RNF-02 | La aplicación debe funcionar en dispositivos Android versión 8.0 o superior | Compatibilidad |
| RNF-03 | La interfaz debe ser intuitiva y fácil de usar sin capacitación previa | Usabilidad |
| RNF-04 | El sistema debe ser accesible para personas con discapacidad auditiva o visual | Accesibilidad |
| RNF-05 | Los datos del usuario deben estar protegidos y no compartirse con terceros | Seguridad |
| RNF-06 | El código fuente debe estar versionado en GitHub con commits documentados | Mantenibilidad |
| RNF-07 | La aplicación debe funcionar sin conexión a internet para consultar el menú | Disponibilidad |

---

## 4. Requerimientos de usuario

Estos requerimientos describen lo que el usuario espera del sistema desde su perspectiva.

- Como **estudiante**, quiero poder ver el menú desde mi celular para decidir qué pedir antes de llegar a la cafetería.
- Como **estudiante**, quiero poder hacer mi pedido desde la app para no hacer fila.
- Como **estudiante**, quiero recibir una notificación cuando mi pedido esté listo para no quedarme esperando.
- Como **personal de cafetería**, quiero ver los pedidos en tiempo real para prepararlos en orden.
- Como **administrador**, quiero poder actualizar el menú fácilmente cuando haya cambios de productos o precios.

---

## 5. Restricciones del sistema

- La aplicación se desarrolla en Flutter para plataforma Android.
- El backend utiliza Firebase para autenticación y base de datos.
- El repositorio del proyecto se aloja en GitHub bajo la organización del equipo.
- El horario de atención de la cafetería es de 7:00 a.m. a 3:00 p.m. de lunes a viernes.

---

*Documento elaborado por Samantha Guadalupe García García — Analista de Requerimientos y Procesos*

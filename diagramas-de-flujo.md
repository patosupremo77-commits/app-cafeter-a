# Diagramas de Flujo
**Proyecto:** Aplicación móvil de pedidos para la Cafetería Universitaria TESE  
**Responsable:** Samantha Guadalupe García García  
**Rol:** Analista de Requerimientos y Procesos  
**Fecha:** 25 de noviembre de 2026  

---

## Diagrama 1: Flujo de inicio de sesión

```
        [INICIO]
            |
            v
   ¿La cafetería está       
      en horario?
       /        \
      SÍ        NO
      |          |
      v          v
  Pantalla    Pantalla
   Login    "Cerrada"
      |
      v
  Usuario ingresa
  correo y contraseña
      |
      v
  ¿Credenciales     
   correctas?
   /        \
  SÍ        NO
  |          |
  v          v
Pantalla  Mensaje
Principal  de error
      |
     [FIN]
```

---

## Diagrama 2: Flujo para realizar un pedido

```
        [INICIO]
            |
            v
   Usuario en Pantalla
       Principal
            |
            v
   Presiona "Realizar
      pedido"
            |
            v
   Sistema muestra
   Menú con categorías
   (Bebidas/Alimentos/Extras)
            |
            v
   Usuario selecciona
      productos (+)
            |
            v
   ¿Desea agregar
   más productos?
   /              \
  SÍ              NO
  |                |
  v                v
Continúa       Va al carrito
explorando
  |                |
  +----------------+
            |
            v
   Sistema muestra
   resumen del pedido
   y total
            |
            v
   ¿Confirma el
     pedido?
   /        \
  SÍ        NO
  |          |
  v          v
Sistema    Regresa
genera     al menú
número
de pedido
  |
  v
Pantalla de
confirmación
(#015)
  |
  v
[FIN]
```

---

## Diagrama 3: Flujo de rastreo del pedido

```
        [INICIO]
            |
            v
   Usuario presiona
     "Mi pedido"
            |
            v
   Sistema muestra
   número de pedido
   y estado actual
            |
            v
   Barra de progreso:
   [En cocina]→[Preparando]→[Listo]
            |
            v
   ¿El pedido        
    está listo?
   /        \
  NO        SÍ
  |          |
  v          v
Sistema    Sistema
muestra    muestra
tiempo     notificación
estimado   "¡Listo!"
  |          |
  v          v
Espera    Usuario
           recoge
           pedido
              |
             [FIN]
```

---

## Diagrama 4: Flujo del módulo de administración

```
        [INICIO]
            |
            v
   Administrador
   inicia sesión
            |
            v
   Sistema valida
   credenciales admin
            |
            v
   Pantalla de
   Administración
            |
     ________|________
    |         |       |
    v         v       v
Gestionar  Configurar  Ver
  Menú      Horario  Pedidos
    |
    v
¿Qué acción?
  /   |   \
 /    |    \
v     v     v
Agregar Editar Eliminar
producto producto producto
    \     |     /
     \    |    /
      v   v   v
   Sistema actualiza
   el menú en tiempo real
            |
           [FIN]
```

---

## Diagrama 5: Flujo de notificaciones

```
        [INICIO]
            |
            v
   Sistema detecta
   cambio en pedido
            |
            v
   ¿Alertas visuales
    activadas?
   /        \
  SÍ        NO
  |          |
  v          v
Muestra    Solo
banner    vibración
animado   (si activa)
  |          |
  +----------+
      |
      v
   Usuario presiona
   "Notificaciones"
      |
      v
   Lista de avisos
   ordenados por hora
      |
      v
   ¿El usuario marca
   como leída?
   /        \
  SÍ        NO
  |          |
  v          v
Se marca   Permanece
como leída  sin leer
      |
     [FIN]
```

---

*Documento elaborado por Samantha Guadalupe García García — Analista de Requerimientos y Procesos*

# Marco Teórico
**Proyecto:** Aplicación móvil de pedidos para la Cafetería Universitaria TESE  
**Responsable:** Samantha Guadalupe García García  
**Rol:** Analista de Requerimientos y Procesos  
**Fecha:** 25 de noviembre de 2026  
**Docente:** Juan Alberto Flores González  

---

## 1. Aplicaciones móviles

Una aplicación móvil es un programa de software diseñado para ejecutarse en dispositivos móviles como teléfonos inteligentes y tabletas. Las apps móviles se han convertido en una herramienta fundamental en el comercio y los servicios, ya que permiten a los usuarios realizar transacciones, consultar información y comunicarse de forma rápida y desde cualquier lugar.

Según el tipo de desarrollo, las aplicaciones móviles se clasifican en:

- **Nativas:** Desarrolladas específicamente para un sistema operativo (Android o iOS).
- **Híbridas:** Desarrolladas con tecnologías web pero empaquetadas como apps nativas.
- **Multiplataforma:** Desarrolladas con un solo código que funciona en varios sistemas operativos.

---

## 2. Flutter

Flutter es un framework de código abierto creado por Google que permite desarrollar aplicaciones multiplataforma (Android, iOS, Web y escritorio) desde un único código fuente escrito en el lenguaje Dart. Flutter utiliza widgets propios para construir la interfaz de usuario, lo que garantiza un rendimiento consistente en todas las plataformas.

Entre sus principales ventajas se encuentran:

- Desarrollo rápido gracias a la función de "hot reload".
- Amplia biblioteca de widgets personalizables.
- Alto rendimiento al compilar directamente a código nativo.
- Gran comunidad y soporte activo de Google.

---

## 3. Ingeniería de software

La ingeniería de software es la disciplina que aplica principios de ingeniería al diseño, desarrollo, prueba y mantenimiento del software. Incluye metodologías, herramientas y técnicas para garantizar que el software sea confiable, eficiente y fácil de mantener.

Los procesos clave de la ingeniería de software incluyen:

- **Levantamiento de requerimientos:** Proceso de identificar y documentar las necesidades del cliente y los usuarios del sistema.
- **Diseño del sistema:** Definición de la arquitectura, componentes y flujos del sistema.
- **Desarrollo:** Implementación del código fuente según el diseño.
- **Pruebas:** Verificación de que el sistema cumple con los requerimientos establecidos.
- **Mantenimiento:** Actualización y corrección del sistema después de su entrega.

---

## 4. Requerimientos de software

Los requerimientos de software son descripciones de los servicios que debe proporcionar un sistema y las restricciones bajo las cuales debe operar. Se dividen en:

- **Requerimientos funcionales:** Describen las funciones específicas que el sistema debe realizar. Por ejemplo: "El sistema debe permitir al usuario iniciar sesión con correo y contraseña."
- **Requerimientos no funcionales:** Describen las cualidades del sistema como rendimiento, seguridad y usabilidad. Por ejemplo: "El sistema debe responder en menos de 3 segundos."
- **Requerimientos de usuario:** Expresan las necesidades del usuario en lenguaje natural, sin tecnicismos.

---

## 5. Casos de uso

Un caso de uso es una descripción de cómo un actor (usuario o sistema externo) interactúa con el sistema para lograr un objetivo específico. Los casos de uso son una herramienta fundamental del análisis de sistemas porque permiten visualizar el comportamiento del sistema desde la perspectiva del usuario.

Un caso de uso incluye:

- **Actor:** Quien realiza la acción.
- **Precondición:** Estado del sistema antes de que inicie el caso de uso.
- **Flujo principal:** Secuencia normal de pasos.
- **Flujo alternativo:** Qué ocurre si algo sale diferente.
- **Postcondición:** Estado del sistema después de que termina el caso de uso.

---

## 6. Diagramas de flujo

Un diagrama de flujo es una representación gráfica de un proceso o algoritmo mediante símbolos estandarizados. Se utiliza para visualizar la secuencia de pasos de un proceso, las decisiones que se toman y los caminos posibles.

Los símbolos más utilizados son:

| Símbolo | Significado |
|---------|-------------|
| Óvalo | Inicio o Fin del proceso |
| Rectángulo | Proceso o acción |
| Rombo | Decisión (sí/no) |
| Flecha | Dirección del flujo |
| Paralelogramo | Entrada o salida de datos |

---

## 7. Accesibilidad en aplicaciones móviles

La accesibilidad en aplicaciones móviles se refiere al diseño y desarrollo de interfaces que puedan ser utilizadas por personas con diferentes capacidades, incluyendo aquellas con discapacidad visual, auditiva o motora.

Las pautas de accesibilidad para contenido web y móvil (WCAG) recomiendan:

- **Contraste suficiente** entre el texto y el fondo para facilitar la lectura.
- **Texto escalable** que pueda aumentarse sin perder funcionalidad.
- **Alternativas visuales** a los sonidos para personas con discapacidad auditiva.
- **Retroalimentación táctil** (vibración) como complemento a las alertas visuales.

La aplicación TESE implementa un módulo de accesibilidad con modo de alto contraste, tamaño de texto ajustable, alertas visuales y vibración, pensado especialmente para los estudiantes con discapacidad auditiva de la universidad.

---

## 8. Control de versiones con Git y GitHub

Git es un sistema de control de versiones distribuido que permite registrar los cambios realizados en el código fuente a lo largo del tiempo. GitHub es una plataforma en línea que aloja repositorios Git y facilita la colaboración entre equipos de desarrollo.

Las operaciones básicas de Git son:

- **git add:** Prepara los archivos para ser guardados.
- **git commit:** Guarda una instantánea del estado actual del código con un mensaje descriptivo.
- **git push:** Sube los cambios al repositorio remoto en GitHub.
- **git pull:** Descarga los cambios del repositorio remoto al equipo local.

El uso de GitHub en este proyecto garantiza que todos los integrantes del equipo tengan acceso al código y la documentación actualizados, y permite llevar un historial completo de los avances del proyecto.

---

## Referencias

- Google. (2024). *Flutter documentation*. https://flutter.dev/docs
- Sommerville, I. (2016). *Software Engineering* (10th ed.). Pearson.
- W3C. (2023). *Web Content Accessibility Guidelines (WCAG) 2.2*. https://www.w3.org/TR/WCAG22/
- GitHub. (2024). *GitHub Docs*. https://docs.github.com

---

*Documento elaborado por Samantha Guadalupe García García — Analista de Requerimientos y Procesos*

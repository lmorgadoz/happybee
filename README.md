# HappyBee

Aplicación móvil desarrollada en Flutter para apoyar el hábito de cepillado dental en niños de 7 a 12 años bajo la supervisión de un apoderado.

## Funciones principales
* **Registro e inicio de sesión:** Acceso exclusivo para el apoderado mediante correo y contraseña con Firebase Authentication.
* **Perfiles infantiles:** Creación y edición de perfiles para niños (nombre o apodo, edad entre 7 y 12 años y avatar).
* **Cepillado guiado (2 minutos):** Temporizador dividido en 4 etapas que indica qué zona cepillar y cómo hacerlo.
* **Verificación con cámara:** En un momento aleatorio de la sesión pide tomar una foto real con la cámara del dispositivo como evidencia. Si se rechaza el permiso o no hay cámara, la sesión continúa sin bloquearse.
* **Historial:** Panel donde el apoderado revisa las sesiones completadas, su duración, fecha y la foto de evidencia.

## Tecnologías usadas
* Flutter y Dart
* Firebase Authentication
* Cloud Firestore (Proyecto: `happybeee-212c9`)
* Paquete `camera` para captura fotográfica nativa

## Estructura del código (`lib/`)
* `models/`: Estructuras de datos (`user_model.dart`, `child_model.dart`, `brushing_session_model.dart`).
* `services/`: Conexión con Firebase Auth y Firestore (`auth_service.dart`, `firestore_service.dart`).
* `screens/`: Pantallas de login, formulario de niño, temporizador de cepillado y panel principal.
* `theme/`: Colores y tipografías de la marca (`app_theme.dart`).

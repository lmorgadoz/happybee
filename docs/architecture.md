# Arquitectura del Proyecto

La aplicación sigue una estructura simple separada por responsabilidades dentro de la carpeta `lib/`:

1. **Pantallas (`lib/screens/`):** Manejan la interfaz visual y las interacciones del usuario (login, creación de perfil, cronómetro con cámara y panel del apoderado).
2. **Servicios (`lib/services/`):** Centralizan las consultas a Firebase para no mezclar lógica de base de datos dentro de las pantallas.
3. **Modelos (`lib/models/`):** Convierten los datos entre objetos de Dart y documentos JSON de Firestore.

## Persistencia y seguridad
* **Base de datos:** Se utilizan tres colecciones en Cloud Firestore (`users`, `children` y `brushing_sessions`).
* **Privacidad:** Las reglas de seguridad de Firestore validan que cada apoderado solo pueda leer y escribir sus propios datos y los de sus hijos mediante su `uid`.
* **Evidencia fotográfica sin Storage:** Como activar buckets nuevos en Firebase Storage exige plan de pago, la foto se captura en baja resolución (`ResolutionPreset.low`), se convierte a texto Base64 (Data URI) y se guarda directamente en el campo `evidenciaUrl` de Firestore.
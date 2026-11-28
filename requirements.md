# Requerimientos Funcionales del MVP — HappyBee

## 1. Propósito del Proyecto
Desarrollar un Producto Mínimo Viable (MVP) móvil en Flutter y Firebase para apoyar la formación de hábitos de higiene bucal en niños de 7 a 12 años mediante sesiones guiadas de cepillado, permitiendo a sus apoderados gestionar perfiles y verificar sesiones.

## 2. Alcance Funcional Obligatorio

| ID | Funcionalidad | Descripción y Resultado Verificable |
| :--- | :--- | :--- |
| **RF-01 / RF-02** | Usuarios y autenticación | Registro, inicio de sesión, persistencia de sesión y cierre de sesión mediante Firebase Authentication (correo y contraseña). Alcance limitado exclusivamente al rol `apoderado`. |
| **RF-03** | Perfil infantil | Crear, consultar y actualizar al menos un perfil infantil (niños de 7 a 12 años) asociado al `apoderadoUid` autenticado en Cloud Firestore. |
| **RF-05** | Registro de cepillado | Almacenar en Firestore cada sesión con fecha, hora, duración, estado, `childId`, `apoderadoUid`, `evidenciaUrl` y `estadoEvidencia`, evitando registros duplicados. |
| **RF-06** | Guía interactiva | Experiencia visual guiada con temporizador de aproximadamente 2 minutos (120 segundos). |
| **RF-07** | Técnica de cepillado | Instrucciones visuales del movimiento de barrido y orientación progresiva por zonas dentales. |
| **RF-08** | Evidencia mediante cámara | Captura fotográfica real y aleatoria utilizando la cámara física del dispositivo Android únicamente durante una sesión activa, previo aviso y autorización del usuario. Si se deniega el permiso o falla la cámara, la sesión finaliza y se guarda marcando ausencia de evidencia. |
| **RF-26** | Panel del apoderado | Panel principal donde el apoderado visualiza los perfiles infantiles asociados, métricas básicas de seguimiento e historial de sesiones registradas. |

## 3. Reglas de Seguridad y Restricciones
- Uso exclusivo de servicios reales de Firebase (Authentication, Cloud Firestore y Firebase Storage).
- Aislamiento estricto de datos mediante **Firebase Security Rules** (un apoderado solo accede a sus propios perfiles, sesiones y fotografías).
- Uso exclusivo de datos ficticios para pruebas y demostraciones (sin fotografías ni datos personales reales de menores).

## 4. Fuera de Alcance
Quedan excluidos de este MVP: roles de dentista o acceso independiente del niño, escaneo de alimentos, evaluación nutricional, catálogo de colaciones, citas odontológicas, pagos/suscripciones, notificaciones push, sincronización offline avanzada y versiones Web o iOS.
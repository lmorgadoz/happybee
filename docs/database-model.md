# Modelo de Datos y Persistencia — HappyBee

## Colecciones en Cloud Firestore
1. **`users/{uid}`**: `nombre` (String), `email` (String), `rol` (String: `"apoderado"`).
2. **`children/{childId}`**: `apoderadoUid` (String), `nombre` (String), `edad` (Number: 7-12), `avatar` (String).
3. **`brushing_sessions/{sessionId}`**: `childId` (String), `apoderadoUid` (String), `fecha` (Timestamp), `duracion` (Number en segundos), `estado` (String), `evidenciaUrl` (String nullable), `estadoEvidencia` (String: `"con_evidencia"` | `"sin_evidencia"`).

## Justificación Técnica de Almacenamiento de Evidencia
Debido a que la inicialización de buckets nuevos en Firebase Storage requiere asociar una cuenta de facturación (Plan Blaze), la fotografía real capturada mediante el plugin `camera` en baja resolución (`ResolutionPreset.low`) se codifica en formato Data URI JPEG/Base64 (< 80 KB) y se persiste directamente en el atributo `evidenciaUrl` del documento `brushing_sessions/{sessionId}` en Cloud Firestore. Esto garantiza disponibilidad gratuita, carga inmediata en el panel del apoderado y aislamiento estricto mediante Firestore Security Rules por `apoderadoUid`.
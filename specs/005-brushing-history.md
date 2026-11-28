# SPEC-005: Panel del Apoderado e Historial de Sesiones (RF-26)
- **Identificador:** SPEC-005
- **Nombre:** Visualización de perfiles, métricas básicas e historial
- **Versión:** 1.0
- **Estado:** Aprobado

## 1. Objetivo y Descripción
Proveer una pantalla principal de control para el apoderado donde consulte los perfiles infantiles, indicadores básicos de cumplimiento y el historial cronológico de sesiones de cepillado.

## 2. Actor Involucrado
- **Apoderado** autenticado.

## 3. Precondiciones y Dependencias
- Sesión iniciada (`SPEC-001`) y consultas habilitadas a `children` y `brushing_sessions` en Firestore.

## 4. Flujo Principal y Flujos Alternativos/Error
- **Flujo Principal:** Al ingresar al panel -> se muestran los perfiles infantiles del apoderado, resumen de sesiones totales y sesiones con evidencia -> debajo se despliega el listado ordenado por fecha descendente con fecha, hora, duración, estado y estado de evidencia.
- **Flujo Alternativo (Sin registros):** Si aún no existen sesiones o perfiles, se muestran mensajes guía invitando a crear el perfil o iniciar el primer cepillado.

## 5. Reglas de Negocio y Restricciones
- El historial muestra únicamente registros pertenecientes al `apoderadoUid` autenticado.
- Debe distinguir visualmente entre sesiones con evidencia fotográfica y sesiones sin evidencia.

## 6. Criterios de Aceptación Verificables
- Toda sesión recién finalizada aparece inmediatamente en el panel del apoderado y persiste tras reiniciar la app.
- Un apoderado distinto no puede visualizar ni consultar sesiones de otro usuario.

## 7. Casos de Prueba Relacionados
- `P-05` (Persistencia de datos), `P-10` (Seguridad entre apoderados), `P-11` (Consulta de panel e historial).
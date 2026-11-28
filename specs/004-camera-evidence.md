# SPEC-004: Evidencia Fotográfica con Cámara Real (RF-08)
- **Identificador:** SPEC-004
- **Nombre:** Captura aleatoria con cámara real y manejo de permisos/fallas
- **Versión:** 1.0
- **Estado:** Aprobado

## 1. Objetivo y Descripción
Capturar una fotografía real mediante la cámara física del dispositivo Android en un instante aleatorio durante una sesión de cepillado activa, almacenándola de forma restringida en Firebase Storage.

## 2. Actor Involucrado
- **Apoderado** y menor supervisado durante sesión activa.

## 3. Precondiciones y Dependencias
- Sesión de cepillado activa (`SPEC-003`).
- Plugin `camera` y `permission_handler` configurados en Android.
- Firebase Storage habilitado con Security Rules restringidas por `apoderadoUid`.

## 4. Flujo Principal y Flujos Alternativos/Error
- **Flujo Principal:** En un segundo aleatorio dentro de la sesión activa (entre 25s y 95s) -> la app informa al usuario y solicita permiso de cámara del SO -> usuario acepta -> se activa la cámara real, captura la fotografía -> se sube a `evidences/{apoderadoUid}/{sessionId}.jpg` en Firebase Storage -> se vincula `evidenciaUrl` y `estadoEvidencia: "con_evidencia"` en Firestore.
- **Flujo de Error (Permiso denegado o falla de hardware):** Si el usuario rechaza el permiso o la cámara falla, la app informa que no se obtuvo evidencia, permite continuar la sesión y guarda el registro con `evidenciaUrl: null` y `estadoEvidencia: "sin_evidencia"`.

## 5. Reglas de Negocio y Restricciones
- Prohibido usar imágenes precargadas, capturas de pantalla o simulaciones.
- La captura ocurre exclusivamente durante una sesión activa y tras informar al usuario.
- Solo se capturan imágenes de prueba ficticias/autorizadas durante la evaluación.

## 6. Criterios de Aceptación Verificables
- El archivo JPG aparece en Firebase Storage bajo la carpeta del `apoderadoUid` y su URL queda guardada en Firestore.
- Al denegar el permiso de cámara, la app no se cierra ni pierde la sesión; guarda el registro indicando ausencia de evidencia.

## 7. Casos de Prueba Relacionados
- `P-07` (Captura aleatoria con cámara real tras autorización), `P-08` (Permiso denegado y guardado sin evidencia).
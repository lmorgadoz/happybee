# SPEC-003: Experiencia Guiada y Técnica de Cepillado (RF-05, RF-06, RF-07)
- **Identificador:** SPEC-003
- **Nombre:** Sesión interactiva de cepillado de 2 minutos y registro
- **Versión:** 1.0
- **Estado:** Aprobado

## 1. Objetivo y Descripción
Proveer una guía visual interactiva de 120 segundos (2 minutos) dividida por zonas bucales con instrucciones del movimiento de barrido, registrando el resultado en Firestore al finalizar.

## 2. Actor Involucrado
- **Apoderado** supervisando la sesión del perfil infantil seleccionado.

## 3. Precondiciones y Dependencias
- Apoderado autenticado y al menos un perfil infantil seleccionado (`SPEC-002`).

## 4. Flujo Principal y Flujos Alternativos/Error
- **Flujo Principal:** El usuario inicia la sesión desde el perfil infantil -> arranca temporizador descendente de 120s -> cada 30s cambia la zona dental (muelas superiores, muelas inferiores, dientes frontales, lengua/encías) mostrando instrucción visual de barrido -> al llegar a 0s (o finalizar) guarda la sesión en `brushing_sessions/{sessionId}`.
- **Flujo Alternativo (Cierre anticipado / Doble toque):** Si el usuario presiona finalizar manualmente, guarda la duración real transcurrida; una bandera de estado bloquea pulsaciones repetidas para evitar duplicados.

## 5. Reglas de Negocio y Restricciones
- Duración estándar configurada en 120 segundos.
- Cada sesión registrada debe incluir `childId`, `apoderadoUid`, `fecha`, `duracion`, `estado`, `evidenciaUrl` y `estadoEvidencia`.
- Una única acción de finalización debe generar exactamente un documento en Firestore.

## 6. Criterios de Aceptación Verificables
- El temporizador avanza segundo a segundo y actualiza visualmente la zona y técnica de barrido.
- Al finalizar se crea un único documento en `brushing_sessions` asociado al niño y apoderado.

## 7. Casos de Prueba Relacionados
- `P-06` (Inicio de temporizador y guía visual), `P-09` (Guardado completo de sesión sin duplicados).
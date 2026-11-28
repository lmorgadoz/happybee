# SPEC-002: Gestión de Perfil Infantil (RF-03)
- **Identificador:** SPEC-002
- **Nombre:** Creación, consulta y edición de perfil infantil
- **Versión:** 1.0
- **Estado:** Aprobado

## 1. Objetivo y Descripción
Permitir al apoderado autenticado registrar, visualizar y modificar uno o más perfiles infantiles (rango de 7 a 12 años) vinculados directamente a su identificador de cuenta (`apoderadoUid`).

## 2. Actor Involucrado
- **Apoderado** autenticado.

## 3. Precondiciones y Dependencias
- Sesión activa del apoderado (`SPEC-001`).
- Cloud Firestore operativo con reglas de seguridad activas.

## 4. Flujo Principal y Flujos Alternativos/Error
- **Flujo Principal (Crear/Editar):** El apoderado accede al formulario de perfil -> ingresa nombre ficticio, edad (7 a 12) y selecciona avatar -> guarda -> Firestore persiste en `children/{childId}` con `apoderadoUid`.
- **Flujo Principal (Consultar):** El panel carga en tiempo real los documentos de `children` filtrados por el `uid` del apoderado.
- **Flujo de Error:** Si el nombre está vacío o la edad está fuera del rango 7–12 años, el formulario impide guardar y marca el campo inválido.

## 5. Reglas de Negocio y Restricciones
- Edad válida estricta: entre 7 y 12 años.
- Solo se utilizan nombres y datos ficticios.
- Las Firebase Security Rules bloquean lecturas o escrituras de documentos cuyo `apoderadoUid` no coincida con `request.auth.uid`.

## 6. Criterios de Aceptación Verificables
- El perfil creado o actualizado se refleja inmediatamente en Firestore y sobrevive al reinicio de la app.
- Otro usuario autenticado no puede consultar ni modificar perfiles ajenos.

## 7. Casos de Prueba Relacionados
- `P-04` (Crear y editar perfil infantil), `P-05` (Persistencia al reiniciar), `P-10` (Bloqueo de acceso entre apoderados).
# SPEC-001: Autenticación de Apoderado (RF-01 / RF-02)
- **Identificador:** SPEC-001
- **Nombre:** Gestión de usuarios y autenticación de apoderado
- **Versión:** 1.0
- **Estado:** Aprobado

## 1. Objetivo y Descripción
Permitir que un apoderado cree una cuenta, inicie sesión con correo y contraseña, mantenga su sesión activa al reiniciar la aplicación y cierre sesión de forma segura utilizando Firebase Authentication y Cloud Firestore.

## 2. Actor Involucrado
- **Apoderado:** Usuario adulto responsable de gestionar los perfiles infantiles y supervisar el cepillado.

## 3. Precondiciones y Dependencias
- Conexión activa a Internet.
- Firebase Core y Firebase Authentication configurados en el proyecto Android.
- Proveedor de correo/contraseña habilitado en Firebase Console.

## 4. Flujo Principal y Flujos Alternativos/Error
- **Flujo Principal (Registro):** El apoderado ingresa nombre, correo y contraseña válida -> el sistema crea la cuenta en Firebase Auth -> crea el documento `users/{uid}` en Firestore con `rol: "apoderado"` -> redirige al Panel del Apoderado.
- **Flujo Principal (Login):** El apoderado ingresa credenciales registradas -> Firebase Auth valida -> redirige al Panel del Apoderado.
- **Flujo Alternativo (Persistencia):** Al abrir la app con sesión previa activa, el sistema detecta `authStateChanges()` y omite el login.
- **Flujo de Error:** Si las credenciales son inválidas, el correo ya existe o la contraseña tiene menos de 6 caracteres, se muestra un mensaje comprensible en español sin bloquear la interfaz.

## 5. Reglas de Negocio y Restricciones
- El único rol permitido en el MVP es `apoderado`.
- Un usuario autenticado solo puede leer y escribir su propio documento en `users/{uid}` mediante Firebase Security Rules.

## 6. Criterios de Aceptación Verificables
- El usuario registrado aparece en Firebase Authentication y en la colección `users` de Firestore.
- Al cerrar y volver a abrir la app, la sesión permanece activa hasta ejecutar cierre de sesión.
- Credenciales incorrectas muestran error legible y deniegan el acceso.

## 7. Casos de Prueba Relacionados
- `P-01` (Registro con datos válidos), `P-02` (Inicio de sesión válido), `P-03` (Inicio de sesión inválido), `P-05` (Persistencia al reiniciar app).
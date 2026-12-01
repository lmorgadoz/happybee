@'
# HappyBee

Aplicación móvil en Flutter para apoyar el hábito de cepillado dental en niños de 7 a 12 años, con supervisión y seguimiento para el apoderado.

## Descarga (APK Release)
* **GitHub Release v1.0.0:** https://github.com/lmorgadoz/happybee/releases/tag/v1.0.0

## Qué hace el MVP
* **Cuentas de apoderado (RF-01 / RF-02):** Registro, login y cierre de sesión con Firebase Authentication.
* **Perfil infantil (RF-03):** Crear y editar perfiles de niños (nombre/apodo, edad y avatar) en Cloud Firestore.
* **Sesión guiada de 2 minutos (RF-05 / RF-06 / RF-07):** Temporizador con instrucciones visuales por zonas dentales.
* **Evidencia con cámara real (RF-08):** Foto aleatoria durante la sesión usando la cámara del dispositivo. Si se niega el permiso, la sesión igual se guarda sin evidencia.
* **Panel del apoderado (RF-26):** Historial de sesiones con fecha, duración, estado y foto de respaldo.

## Stack y configuración
* **Tecnologías:** Flutter, Dart, Firebase Authentication, Cloud Firestore (proyecto `happybeee-212c9`) y plugin `camera`.
* **Requisitos:** Flutter SDK 3.x, Android SDK (mínimo API 23) y archivo `google-services.json` configurado en `android/app/`.
* **Instalación:**
  1. `git clone https://github.com/lmorgadoz/happybee.git`
  2. `flutter pub get`
  3. `flutter run` (o instalar directamente el APK desde Releases).

## Ficha comercial (Google Play)
* **Nombre:** HappyBee – Cepillado Infantil Guiado
* **Tagline:** Cepillado guiado de 2 minutos para niños de 7 a 12 años.
* **Descripción breve:** App móvil con temporizador visual por zonas y verificación para fomentar hábitos de higiene bucal infantil.
* **Descripción completa:** HappyBee guía a niños de 7 a 12 años durante los 2 minutos de cepillado mediante instrucciones visuales por zonas, mientras permite al apoderado administrar perfiles infantiles, verificar sesiones con cámara real y revisar el historial diario en Firebase.
* **Público objetivo y propuesta de valor:** Apoderados con hijos de 7 a 12 años que necesitan reforzar la rutina diaria de cepillado con seguimiento simple y privado.
* **Categoría:** Salud y bienestar.
* **Privacidad:** Los datos y capturas se almacenan en Firebase restringidos por el `uid` del apoderado (`apoderadoUid`) mediante reglas de seguridad.
'@ | Set-Content -Path "README.md" -Encoding UTF8

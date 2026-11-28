# Guía de Instalación y Ejecución

## Requisitos previos
* Flutter SDK instalado.
* Un teléfono Android físico con **Depuración USB** activada (recomendado para probar la cámara real) o un emulador Android.
* Archivo `google-services.json` ubicado dentro de `android/app/`.

## Configuración Android aplicada
* `minSdk = 23` configurado en `android/app/build.gradle.kts`.
* Permiso `<uses-permission android:name="android.permission.CAMERA" />` agregado en `android/app/src/main/AndroidManifest.xml`.

## Pasos para ejecutar
1. Abrir la carpeta del proyecto en la terminal.
2. Descargar las dependencias:
   ```bash
   flutter pub get
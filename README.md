# TallerSync Mobile

App Flutter para **clientes** y **mecánicos** del sistema TallerSync. Consume la misma API .NET que el front React (`API-Nueva-JWT`).

> **Guía práctica para correr la app (celular, PowerShell, troubleshooting):** ver [`GUIA-FLUTTER.md`](GUIA-FLUTTER.md)

## Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.16+
- API corriendo (por defecto puerto `65091`)
- Android Studio / VS Code con extensión Flutter (opcional)

## Primer arranque (emulador Android)

### 1. Instalar herramientas (una sola vez)

En esta PC **Flutter y Android Studio no estaban instalados** al momento de crear el proyecto.

1. **Flutter SDK** — opción rápida desde la carpeta del proyecto:
   ```powershell
   cd "g:\TECNICATURA CERVANTES\Tesis Taller Sync\TESIS\taller_sync_mobile"
   powershell -ExecutionPolicy Bypass -File .\scripts\instalar-flutter.ps1
   ```
   O manual: https://docs.flutter.dev/get-started/install/windows

2. **Android Studio** — incluye SDK y emulador:
   https://developer.android.com/studio

   En Android Studio: **More Actions → Virtual Device Manager → Create Device**  
   Recomendado: Pixel 6 + imagen **API 34** (Android 14).

3. Cerrá y reabrí la terminal después de instalar Flutter.

### 2. Levantar API + emulador + app

Terminal 1 — API .NET (Visual Studio, puerto `65091`).

Terminal 2 — emulador y app:
```powershell
cd "g:\TECNICATURA CERVANTES\Tesis Taller Sync\TESIS\taller_sync_mobile"
powershell -ExecutionPolicy Bypass -File .\scripts\run-emulador.ps1
```

El script:
- genera `android/` si falta (`flutter create`)
- habilita HTTP local en el manifest
- ejecuta `flutter pub get` y `flutter run`

### 3. URL en emulador

`lib/config/api_config.dart` ya apunta a **`http://10.0.2.2:65091`**  
(`10.0.2.2` = localhost de tu PC visto desde el emulador Android).

### Arranque manual (alternativa)

```powershell
cd "g:\TECNICATURA CERVANTES\Tesis Taller Sync\TESIS\taller_sync_mobile"
flutter create . --org com.tallersync --project-name taller_sync_mobile
flutter pub get
flutter emulators --launch <id_del_emulador>
flutter run
```

## URL de la API

Editá `lib/config/api_config.dart`:

| Entorno | URL |
|---------|-----|
| Emulador Android | `http://10.0.2.2:65091` |
| Celular físico (misma WiFi) | `http://IP_DE_TU_PC:65091` |
| Windows desktop | `http://localhost:65091` |

## Módulos incluidos

### Cliente
- Login (tab Cliente)
- Mis reparaciones + historial
- Mi perfil

### Mecánico
- Login (tab Taller)
- Lista de reparaciones
- Detalle + cambio de estado
- Vehículos y clientes (consulta)
- Historial global

El rol **Administrador** puede ingresar por el tab Taller; el ABM completo queda en la web.

## Android + HTTP

Si usás `http://` (sin HTTPS), en `android/app/src/main/AndroidManifest.xml` dentro de `<application>`:

```xml
android:usesCleartextTraffic="true"
```

`flutter create` genera ese archivo; agregá el atributo si la app no conecta.

## Estructura

```
lib/
  config/       → URL base de la API
  models/       → Usuario, Reparacion, Historial
  services/     → HTTP + auth (equivalente a authFetch)
  providers/    → Estado de sesión
  screens/      → Pantallas cliente y mecánico
  router/       → Navegación por rol
```

## Próximos pasos sugeridos

1. Probar login cliente y mecánico contra la API local
2. Ajustar `api_config.dart` según emulador o celular
3. Pulir UI / branding del taller
4. (Opcional) Registro de cliente desde la app

# Guía rápida — TallerSync Mobile (Flutter)

Guía personal para correr la app en tu PC + celular **moto g 8**, sin depender del emulador.

---

## Requisitos (checklist)

Antes de cada sesión de prueba:

- [ ] **API .NET** corriendo en Visual Studio (puerto `65091`, URL `http://localhost:65091`)
- [ ] **Celular conectado por USB** al PC
- [ ] **Depuración USB** activada en el moto g 8
- [ ] Pantalla del celular **desbloqueada** (para autorizar USB la primera vez)

---

## Forma recomendada: celular por USB (PowerShell)

Abrí **PowerShell** y ejecutá estos comandos en orden:

```powershell
cd "g:\TECNICATURA CERVANTES\Tesis Taller Sync\TESIS\taller_sync_mobile"

# 1. Redirige el puerto de la API del celular → tu PC
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:65091 tcp:65091

# 2. Verificar que Flutter ve el celular
flutter devices

# 3. Correr la app
flutter run -d ZY227N73F5
```

Si solo tenés el celular conectado, alcanza con `flutter run`.

### Atajos mientras corre

| Tecla | Acción |
|-------|--------|
| `r` | Hot reload (cambios de UI) |
| `R` | Hot restart (reinicio completo; usá esto si cambiaste `api_config.dart`) |
| `q` | Salir |

---

## Configuración de la API (`api_config.dart`)

Archivo: `lib/config/api_config.dart`

**Configuración actual recomendada (celular USB + adb reverse):**

```dart
static const String baseUrl = 'http://localhost:65091';
```

### Tabla de URLs según dónde corrés la app

| Dónde corrés | URL en `baseUrl` | Notas |
|--------------|------------------|-------|
| **Celular USB** (recomendado) | `http://localhost:65091` | Requiere `adb reverse tcp:65091 tcp:65091` |
| Emulador Android | `http://10.0.2.2:65091` | Más lento; no uses `localhost` |
| Windows desktop | `http://localhost:65091` | `flutter run -d windows` |
| Celular WiFi | `http://TU_IP:65091` | Ej: `192.168.1.6` + regla firewall |

### ⚠️ Importante: NO uses `127.0.0.1`

IIS Express (Visual Studio) responde **400 Bad Request** con `127.0.0.1` o la IP de red.
Siempre usá **`localhost`** para la API local.

---

## Comandos útiles del día a día

### Ver dispositivos conectados

```powershell
flutter devices
```

### Abrir la app sin buscar el ícono

La app se llama **`taller_sync_mobile`** en el cajón de apps (icono azul de Flutter).

Desde PowerShell:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:65091 tcp:65091
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" shell am start -n com.tallersync.taller_sync_mobile/.MainActivity
```

### Ver tu IP (solo si probás por WiFi)

```powershell
ipconfig
```

Buscá **Dirección IPv4** del adaptador Wi-Fi (ejemplo: `192.168.1.6`).

### Reinstalar dependencias (si algo falla raro)

```powershell
flutter pub get
flutter clean
flutter pub get
flutter run -d ZY227N73F5
```

---

## Problemas frecuentes y soluciones

### 1. El celular no aparece en `flutter devices`

1. Desbloqueá el celular.
2. Desconectá y reconectá el USB.
3. Elegí **Transferencia de archivos (MTP)** en la notificación USB.
4. Si dice **"not authorized"**: aceptá el popup de depuración USB en el celular.
5. En el celular: **Opciones de desarrollador → Revocar autorizaciones de depuración USB** → reconectá.

### 2. Timeout / "took longer than 15 seconds"

- La app no llega a la API.
- Verificá que la API esté corriendo en Visual Studio.
- Ejecutá de nuevo: `adb reverse tcp:65091 tcp:65091`
- Confirmá que `api_config.dart` use `http://localhost:65091` (no `127.0.0.1` ni IP).

### 3. Error 400 al hacer login

- Casi siempre es URL incorrecta (`127.0.0.1` o IP en vez de `localhost`).
- Cambiá a `http://localhost:65091` y presioná **`R`** en la terminal.

### 4. "Email o contraseña incorrectos"

- La conexión funciona; el usuario/clave no coinciden con la base de datos.
- Probá las mismas credenciales que en la web.

### 5. No veo el ícono en el celular

- Buscá **`taller_sync_mobile`** en el cajón de apps (deslizá hacia arriba).
- O abrila con el comando `adb shell am start` de arriba.
- O volvé a instalar con `flutter run -d ZY227N73F5`.

### 6. Desconecté el USB y dejó de funcionar la API

- Cada vez que reconectás el celular, volvé a correr:
  ```powershell
  adb reverse tcp:65091 tcp:65091
  ```

---

## Emulador (alternativa lenta)

Solo si no tenés el celular a mano:

```powershell
cd "g:\TECNICATURA CERVANTES\Tesis Taller Sync\TESIS\taller_sync_mobile"
powershell -ExecutionPolicy Bypass -File .\scripts\run-emulador.ps1
```

En `api_config.dart` descomentá:

```dart
static const String baseUrl = 'http://10.0.2.2:65091';
```

---

## Celular por WiFi (sin USB, opcional)

1. PC y celular en la **misma WiFi**.
2. Abrí firewall (PowerShell **como administrador**):
   ```powershell
   netsh advfirewall firewall add rule name="TallerSync API" dir=in action=allow protocol=TCP localport=65091
   ```
3. En `api_config.dart`:
   ```dart
   static const String baseUrl = 'http://192.168.1.6:65091';  // tu IPv4 actual
   ```
4. Probá en Chrome del celular: `http://192.168.1.6:65091`
5. `flutter run -d ZY227N73F5` (puede ir por WiFi si el celular está en la misma red).

> Nota: IIS Express puede rechazar requests por IP. Si da 400, volvé al método USB + `adb reverse`.

---

## Debug básico

### Logs en la terminal

Los `print()` y errores aparecen en la misma PowerShell donde corre `flutter run`.

### Breakpoints (opcional, con Cursor/VS Code)

1. Extensión **Flutter** instalada.
2. Breakpoint en un `.dart` (click en el margen).
3. **F5** → elegir dispositivo `ZY227N73F5`.

### DevTools

Con `flutter run` activo, la terminal muestra un link a **Flutter DevTools** (Inspector, Network, Logs).

---

## Flujo completo resumido (copiar y pegar)

```powershell
# Terminal 1: levantá la API en Visual Studio (F5)

# Terminal 2: PowerShell
cd "g:\TECNICATURA CERVANTES\Tesis Taller Sync\TESIS\taller_sync_mobile"
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:65091 tcp:65091
flutter run -d ZY227N73F5
```

---

## Datos de referencia de tu entorno

| Dato | Valor |
|------|-------|
| Celular | moto g 8 |
| ID del dispositivo | `ZY227N73F5` |
| Paquete Android | `com.tallersync.taller_sync_mobile` |
| Nombre en el celular | `taller_sync_mobile` |
| Puerto API | `65091` |
| IP WiFi (puede cambiar) | `192.168.1.6` |
| Carpeta del proyecto | `g:\TECNICATURA CERVANTES\Tesis Taller Sync\TESIS\taller_sync_mobile` |

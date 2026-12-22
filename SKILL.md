---
name: liberar-espacio-mac
description: Revisa por qué un Mac se quedó sin espacio cuando "Datos del sistema" aparece inflado, y recupera el espacio si la causa es el historial de versiones de macOS (.DocumentRevisions-V100), sin perder documentos. Primero diagnostica (solo lectura), después ofrece la solución y la guía paso a paso. Úsala cuando alguien diga "me quedé sin espacio", "Datos del sistema ocupa mucho", "el disco está lleno", "liberar espacio en el Mac" o invoque /liberar-espacio-mac.
---

# Liberar espacio en el Mac (historial de versiones)

## El caso conocido

En los Mac del equipo, "Datos del sistema" crece hasta 100 GB o más. La causa ha sido
`/System/Volumes/Data/.DocumentRevisions-V100`: el lugar donde macOS guarda **versiones
anteriores** de los documentos (Archivo › Volver a › Explorar todas las versiones). Crece con
cada guardado; OneDrive sincronizando en bucle y Adobe trabajando sobre archivos grandes lo
disparan. No se libera solo, ni al reiniciar ni cuando falta espacio.

Borrarlo **no toca los documentos**: cada archivo sigue en su carpeta tal como está guardado.
Solo se pierde la posibilidad de volver a una versión anterior desde la app.

Dos trampas:
- Es una carpeta oculta y protegida. Sin **Acceso total al disco**, `du` y los analizadores
  de disco la saltan en silencio, incluso con `sudo`. Por eso "no se ve" qué ocupa el espacio.
- Los comandos piden la contraseña del Mac (`sudo`). Claude no puede escribirla: la persona
  ejecuta los scripts en la app **Terminal**, y Claude lee el informe.

## Reglas

- Nunca borrar nada antes de diagnosticar y de que la persona lo apruebe.
- Claude **no ejecuta** `limpiar.sh` ni ningún `rm` sobre esa carpeta. Lo ejecuta la persona,
  en Modo Seguro. El script se detiene solo si algo no está en orden.
- Fuera de `.DocumentRevisions-V100` esta skill **no borra nada**. Si el espacio está en otro
  lado, se informa y se sugiere, sin tocar.

## Flujo

### 1. Diagnóstico (solo lectura)

Pídele a la persona que abra **Terminal** (no la terminal de Claude) y pegue:

```
sudo bash ~/.claude/skills/liberar-espacio-mac/scripts/diagnostico.sh
```

Si responde `SIN_ACCESO_TOTAL_AL_DISCO`: Ajustes del Sistema › Privacidad y seguridad ›
Acceso total al disco › activar **Terminal** → cerrar Terminal con Cmd+Q, abrirla de nuevo y
repetir. El análisis de carpetas puede tardar unos minutos.

Luego lee `/tmp/diagnostico-espacio-mac.txt`.

### 2. Decidir si vale la pena

- `VERSIONES_GB` ≥ 10 → es la causa (o parte grande de ella). Ofrecer la limpieza.
- `NO_EXISTE_HISTORIAL` o `VERSIONES_GB` < 10 → no es esto. Decirlo claro y mostrar las carpetas más grandes del
  informe, con una explicación breve de qué es cada una. No borrar nada.
- Instantáneas locales de APFS: si aparecen muchas, mencionarlas. macOS las suelta solo
  cuando le falta espacio.
- La sección "Dentro de ~/Library" muestra qué ocupa la Biblioteca del usuario. Explicar qué
  es cada carpeta grande y quién la puede limpiar con seguridad (la propia app, sus ajustes
  o el usuario), sin borrar nada. Guía rápida:
  - `Caches/…`: cachés; se regeneran, pero mejor vaciarlas desde la app que las crea.
  - `Containers/…` y `Group Containers/…`: datos de apps (Mail, WhatsApp, Office, OneDrive).
    Pueden ser documentos o mensajes: nunca sugerir borrarlos a mano.
  - `Application Support/MobileSync/Backup`: respaldos de iPhone/iPad; se gestionan desde
    Finder › el dispositivo › Administrar respaldos.
  - `CloudStorage/…`: archivos de OneDrive, Google Drive o Dropbox guardados en el Mac.
    Se libera con clic derecho › "Liberar espacio" (quedan solo en línea), nunca borrando:
    borrar ahí borra el archivo en la nube.
  - `Mobile Documents`: iCloud Drive. Se libera con "Optimizar almacenamiento", no borrando.
  - `Application Support/Adobe`, `Caches/Adobe`: cachés de Adobe (Lightroom, Premiere,
    Camera Raw); se vacían desde las preferencias de cada app.

Muestra a la persona cuánto se recuperaría y qué se pierde (solo versiones anteriores).

### 3. Asegurar que no se pierde nada

Antes de limpiar, revisa con la persona:

1. **Documentos guardados**: que guarde todo lo abierto y cierre todas las apps.
   Documentos "Sin título" que nunca se guardaron: guardarlos con nombre primero.
2. **Time Machine**: la línea "Último respaldo" del informe. Si hay uno reciente, decirlo.
   Si no hay, recomendar fuerte un respaldo.
3. **¿Necesita versiones anteriores?** (por ejemplo, para recuperar un texto antiguo de un
   contrato). Si la respuesta es sí o no está segura, que conecte un **disco externo**:
   `limpiar.sh` copia ahí el historial completo, verifica la copia y solo entonces borra.
   El disco necesita espacio libre igual a `VERSIONES_GB` + 1 GB.

Si la persona no acepta perder el historial y no tiene disco externo, no seguir.

### 4. Limpieza en Modo Seguro

En Modo Seguro el sistema no escribe en esa carpeta. Indica a la persona:

1. **Mac con Apple Silicon** (M1, M2, …; el informe dice `arm64`): apagar el Mac. Mantener
   pulsado el botón de encendido hasta que aparezca "Cargando opciones de arranque". Elegir
   el disco, mantener **Shift** y hacer clic en "Continuar en modo seguro".
   **Mac Intel** (`x86_64`): reiniciar y mantener **Shift** hasta ver la ventana de inicio.
2. Iniciar sesión (arriba a la derecha dirá "Arranque seguro"), abrir solo **Terminal** y pegar:
   ```
   sudo bash ~/.claude/skills/liberar-espacio-mac/scripts/limpiar.sh
   ```
3. El script muestra el tamaño, ofrece el respaldo a disco externo y pide escribir `BORRAR`.
4. Reiniciar normalmente.

### 5. Verificar

Ya en modo normal, repetir el diagnóstico del paso 1 y comparar el espacio libre.
`VERSIONES_GB` debería quedar cerca de 0.

### 6. Prevenir

- OneDrive: clic derecho en las carpetas grandes › **Liberar espacio** (quedan solo en línea).
- Revisar si OneDrive está en un bucle de sincronización (icono siempre girando).
- El historial vuelve a crecer: repetir el diagnóstico cada unos meses.

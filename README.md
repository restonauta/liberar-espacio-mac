# liberar-espacio-mac

Skill de Claude Code para revisar por qué un Mac se quedó sin espacio ("Datos del sistema" inflado) y recuperarlo cuando la causa es el historial de versiones de macOS (`.DocumentRevisions-V100`), sin tocar los documentos.

## Instalar

En la app Terminal:

```
git clone https://github.com/restonauta/liberar-espacio-mac.git ~/.claude/skills/liberar-espacio-mac
```

Después, en Claude Code, escribe `/liberar-espacio-mac` o di "me quedé sin espacio en el Mac".

## Actualizar

```
git -C ~/.claude/skills/liberar-espacio-mac pull
```

## Qué hace

1. Diagnóstico de solo lectura (`scripts/diagnostico.sh`).
2. Si el historial de versiones ocupa 10 GB o más, ofrece limpiarlo; si no, informa qué ocupa el espacio sin borrar nada.
3. Antes de borrar: documentos guardados, Time Machine y respaldo opcional del historial a un disco externo, con la copia verificada.
4. Limpieza en Modo Seguro (`scripts/limpiar.sh`), que se detiene sola si algo no está en orden y pide escribir `BORRAR`.

Se pierden solo las versiones anteriores de los documentos (Archivo › Volver a), salvo que se respalden en el disco externo.

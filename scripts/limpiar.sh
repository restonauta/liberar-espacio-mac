#!/bin/bash
# Vacía el historial de versiones de macOS (.DocumentRevisions-V100).
# NO toca los documentos: solo borra las versiones anteriores guardadas por el sistema
# (lo que se ve en Archivo > Volver a > Explorar todas las versiones).
#
# Requisitos: Modo Seguro + app Terminal con Acceso total al disco.
# Uso: sudo bash ~/.claude/skills/liberar-espacio-mac/scripts/limpiar.sh

set -u
DIR=""
for d in /System/Volumes/Data/.DocumentRevisions-V100 /.DocumentRevisions-V100; do
  [ -d "$d" ] && { DIR="$d"; break; }
done

alto() { echo; echo "ALTO: $1"; echo "No se borró nada."; exit 1; }

[ "$(id -u)" -eq 0 ] || alto "falta sudo. Ejecuta: sudo bash $0"
[ "$(sysctl -n kern.safeboot 2>/dev/null)" = "1" ] || alto "el Mac no está en Modo Seguro. En modo normal el sistema está escribiendo en esa carpeta."
[ -n "$DIR" ] || alto "este Mac no tiene historial de versiones (.DocumentRevisions-V100)."
ls "$DIR" >/dev/null 2>&1 || alto "la Terminal no tiene Acceso total al disco."

KB=$(du -sk "$DIR" | awk '{print $1}')
GB=$(awk -v k="$KB" 'BEGIN{printf "%.1f", k/1048576}')
echo "Historial de versiones: $GB GB en $DIR"
echo
echo "Qué se pierde: SOLO las versiones anteriores de los documentos."
echo "Qué NO se pierde: los documentos tal como están guardados hoy, en cualquier carpeta."
echo
echo "Respaldo opcional del historial en un disco externo."
echo "Arrastra aquí el disco externo (o escribe su ruta, ej. /Volumes/MiDisco) y Enter."
read -r -p "Deja vacío para no respaldar: " DESTINO
DESTINO="${DESTINO%/}"; DESTINO="${DESTINO%\'}"; DESTINO="${DESTINO#\'}"

if [ -n "$DESTINO" ]; then
  case "$DESTINO" in /Volumes/*) ;; *) alto "el respaldo debe ir a un disco externo (/Volumes/...)." ;; esac
  [ -d "$DESTINO" ] || alto "no existe $DESTINO."
  LIBRE=$(df -k "$DESTINO" | awk 'NR==2{print $4}')
  [ "$LIBRE" -gt $((KB + 1048576)) ] || alto "no cabe: el disco externo tiene menos espacio libre que $GB GB + 1 GB."
  COPIA="$DESTINO/respaldo-versiones-$(date +%Y%m%d-%H%M)"
  echo "Copiando a $COPIA (puede tardar)..."
  ditto "$DIR" "$COPIA" || alto "la copia falló."
  KB_COPIA=$(du -sk "$COPIA" | awk '{print $1}')
  # Tolerancia del 2 % por diferencias de bloque entre discos.
  [ "$KB_COPIA" -ge $((KB * 98 / 100)) ] || alto "la copia quedó incompleta ($KB_COPIA KB de $KB KB)."
  echo "Respaldo verificado: $COPIA"
fi

echo
read -r -p "Para borrar el historial de versiones escribe BORRAR: " OK
[ "$OK" = "BORRAR" ] || alto "no se confirmó."

ANTES=$(df -h "$DIR" | awk 'NR==2{print $4}')
# mindepth 1: vacía el contenido (incluidas carpetas ocultas) y deja la carpeta; macOS la rehace al reiniciar.
find "$DIR" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
DESPUES=$(df -h "$DIR" | awk 'NR==2{print $4}')

echo
echo "Hecho. Espacio libre antes: $ANTES  ·  ahora: $DESPUES"
echo "Reinicia el Mac normalmente (menú Apple > Reiniciar)."

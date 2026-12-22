#!/bin/bash
# Diagnóstico de espacio en macOS. SOLO LEE: no borra ni mueve nada.
# Uso (en la app Terminal, con Acceso total al disco):
#   sudo bash ~/.claude/skills/liberar-espacio-mac/scripts/diagnostico.sh
# Deja el informe en /tmp/diagnostico-espacio-mac.txt

OUT=/tmp/diagnostico-espacio-mac.txt

if [ "$(id -u)" -ne 0 ]; then
  echo "Falta sudo. Ejecuta: sudo bash $0"
  exit 1
fi

# Ubicación según versión de macOS (Catalina o posterior / anteriores).
DIR=""
for d in /System/Volumes/Data/.DocumentRevisions-V100 /.DocumentRevisions-V100; do
  [ -d "$d" ] && { DIR="$d"; break; }
done

# Sin Acceso total al disco, macOS oculta su contenido incluso a root y du la salta en silencio.
if [ -n "$DIR" ] && ! ls "$DIR" >/dev/null 2>&1; then
  echo "SIN_ACCESO_TOTAL_AL_DISCO" | tee "$OUT"
  echo "La Terminal no tiene Acceso total al disco."
  echo "Ajustes del Sistema > Privacidad y seguridad > Acceso total al disco > activar Terminal."
  echo "Luego cierra la Terminal por completo (Cmd+Q), ábrela y vuelve a ejecutar este comando."
  chmod 644 "$OUT"
  exit 2
fi

{
  echo "== Fecha"; date
  echo "== Equipo"; sw_vers -productVersion; uname -m
  echo "== Disco (/)"; df -h /System/Volumes/Data
  echo "== Historial de versiones (.DocumentRevisions-V100)"
  if [ -n "$DIR" ]; then
    echo "UBICACION=$DIR"
    du -sk "$DIR" 2>/dev/null | awk '{printf "VERSIONES_GB=%.1f\n", $1/1048576}'
  else
    echo "NO_EXISTE_HISTORIAL (este Mac no tiene la carpeta: no es la causa)"
    echo "VERSIONES_GB=0"
  fi
  echo "== Último respaldo de Time Machine"
  tmutil latestbackup 2>&1 || true
  echo "== Instantáneas locales APFS"
  tmutil listlocalsnapshots / 2>&1 || true
  echo "== Carpetas más grandes del volumen de datos (top 30)"
  du -xh -d 3 /System/Volumes/Data 2>/dev/null | sort -rh | head -30
  # ~/Library suele ser lo más grande y la lista anterior no lo abre.
  LIB="/Users/${SUDO_USER:-$(stat -f %Su /dev/console)}/Library"
  echo "== Dentro de $LIB (top 25)"
  du -xh -d 3 "$LIB" 2>/dev/null | sort -rh | head -25
} > "$OUT" 2>&1

chmod 644 "$OUT"
cat "$OUT"
echo
echo "Listo. Informe guardado en $OUT"

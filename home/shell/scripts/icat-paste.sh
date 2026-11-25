# icat-paste [nombre[.png]]
# Guarda la imagen del portapapeles en el directorio actual y la muestra con icat.

if ! wl-paste --list-types 2>/dev/null | grep -q '^image/png$'; then
  echo "icat-paste: el portapapeles no tiene una imagen PNG." >&2
  exit 1
fi

name="${1:-img-$(date +%Y%m%d-%H%M%S).png}"
[[ "$name" == *.png ]] || name="$name.png"

if [[ -e "$name" ]]; then
  echo "icat-paste: $name ya existe." >&2
  exit 1
fi

if ! wl-paste --type image/png > "$name"; then
  rm -f "$name"
  echo "icat-paste: no se pudo leer el portapapeles." >&2
  exit 1
fi

echo "$name"

# vista previa solo si estás dentro de kitty
if [[ -n "${KITTY_WINDOW_ID:-}" ]]; then
  kitten icat "$name"
fi

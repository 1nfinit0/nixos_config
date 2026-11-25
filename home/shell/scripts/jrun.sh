if [[ -z "${1:-}" ]]; then
  echo "Uso: jrun <ClasePrincipal.java|ClasePrincipal> [argumentos...]"
  exit 1
fi

target="$1"
shift

if [[ "$target" == *.java ]]; then
  src="$target"

  if [[ ! -f "$src" ]]; then
    echo "No existe: $src"
    exit 1
  fi

  main="${target##*/}"
  main="${main%.java}"
else
  main="$target"
  src=$(find . -name "$main.java" -type f | head -n 1)

  if [[ -z "$src" ]]; then
    echo "No se encontró $main.java"
    exit 1
  fi
fi

# detectar el package automáticamente
package=$(sed -n \
  's/^[[:space:]]*package[[:space:]]\+\([^;]*\);.*$/\1/p' \
  "$src" | head -n 1)

if [[ -n "$package" ]]; then
  fqcn="$package.$main"
else
  fqcn="$main"
fi

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

echo "Compilando..."

if ! javac -d "$tmpdir" $(find . -name "*.java" -type f); then
  echo "Error de compilación."
  exit 1
fi

echo
echo "Ejecutando $fqcn..."
echo

java -cp "$tmpdir" "$fqcn" "$@"

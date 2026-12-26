#!/bin/sh
set -eu
mkdir -p .cache
fetch() {
  file=".cache/$1"
  if [ ! -f "$file" ]; then
    echo "Téléchargement de $1"
    curl -fsSL --retry 3 "$2" -o "$file.part"
    mv "$file.part" "$file"
  fi
  actual=$(openssl dgst -sha256 "$file" | awk '{print $NF}')
  if [ "$actual" != "$3" ]; then
    echo "Archive non conforme : $file. Contrôler sa provenance avant de continuer." >&2
    exit 1
  fi
}
case $1 in
  24.0.5) hash=f95218303432c0f1f8abc7930db8477dac708c76dbd78fe694e027f52ae77444 ;;
  23.0.4) hash=05d3c5582c3df2034ef61e522f185360dedf2bb344ea4efd65454c7889496bc8 ;;
  *) exit 1 ;;
esac
fetch "ddv-core-$1.tar.gz" "https://codeload.github.com/Dolibarr/dolibarr/tar.gz/refs/tags/$1" "$hash"
fetch woosync.tar.gz 'https://git.open-dsi.fr/api/v4/projects/dolibarr-extension%2Fecommerceng/repository/archive.tar.gz?sha=8ffc6fe4be6a771c61c19977124f1fc1af214090' abcb28ee9962f44ab67930d335ee6f7aaabd949e31f46728c330aa579c59e24e

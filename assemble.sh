#!/bin/bash
set -eu
cd "$(dirname "$0")"
test ! -e work/stage || { echo "Use a clean checkout without work/stage"; exit 1; }
mkdir -p work/stage/{ArtCraft,"PDF Tools"}
bash work/build.sh
for name in AniCraft "ArtCraft Launcher" CADCraft "Craft Anything" DeckCraft DesignCraft EffectCraft FilmCraft GridCraft LightCraft MaterialCraft PdfCraft PhotoCraft SoundCraft TextureCraft VectorCraft WordCraft LibreOffice OBS kdenlive; do
  src="/Applications/$name.app"
  dest=work/stage
  [[ "$name" == *Craft* ]] && dest="$dest/ArtCraft"
  if [[ -d "$src" ]]; then ditto "$src" "$dest/$name.app"; else echo "Missing $name"; fi
done
cp Assemble.html "work/stage/PDF Tools/"
curl -fsSL https://registry.npmjs.org/pdf-lib/-/pdf-lib-1.17.1.tgz -o work/pdf.tgz
echo 'a7cc1eaf12e41e612a7be581162a63b18118aefc01e90f6a1f35347b1f324a1c  work/pdf.tgz' | shasum -a 256 -c -
tar -C 'work/stage/PDF Tools' -xf work/pdf.tgz --strip-components 1 package/LICENSE.md package/dist/pdf-lib.min.js
python3 work/guide.py

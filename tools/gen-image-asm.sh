#! /bin/sh
# `image/*.png` から `img2p6screen3 -m 4 -x 160 -y 90` で VRAMデータ作成
# VRAMデータを ZX0で圧縮
# 圧縮された画像データから asm db文ソース作成
#
# png の basename と同じ asm が存在しない場合のみ再作成
# （画像更新時は手動で asm を削除する）

set -eu

IMAGEDIR=${IMAGEDIR:-image}
VRAMDIR=${VRAMDIR:-vram}

IMG2P6SCREEN3=${IMG2P6SCREEN3:-img2screen3}
IMG2P6SCREEN3_OPT=${IMG2P6SCREEN3_OPT:-"-m 4 -x 160 -y 90"}

ZX0=${ZX0:-zx0}
ZX0_OPT=${ZX0_OPT:-"-f"}

BIN2DB=${BIN2DB:-tools/bin2db.sh}

mkdir -p "$VRAMDIR"

# 画像pngファイル一覧取得 (画像ファイルが無い場合でも成功扱い)
set +e
pngs=$(ls -1 "$IMAGEDIR"/*.png 2>/dev/null)
st=$?
set -e
[ $st -eq 0 ] || exit 0

# pngファイル毎に処理
for png in "$IMAGEDIR"/*.png; do
  [ -e "$png" ] || exit 0   # png がなければ終了
  base=$(basename "$png" .png)
  bin="$VRAMDIR/$base.bin"
  zx0bin="$VRAMDIR/$base.bin.zx0"
  asm="$base.asm"

  if [ -f "$asm" ]; then
    # asm があるなら更新しない
    continue
  fi

  ${IMG2P6SCREEN3} ${IMG2P6SCREEN3_OPT} "$png" "$bin"
  ${ZX0} ${ZX0_OPT} "$bin"
  "$BIN2DB" "$zx0bin" > "$asm"
  rm -f "$zx0bin"
done

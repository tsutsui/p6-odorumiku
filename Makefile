# ----------------------------------------------------------------------
# Makefile to build PC-6001 BASIC + Z80 machine code set
# (1) Macroassembler AS で Z80アセンブラソースをアセンブル
# (2) BASIC DATA文での埋め込みローダー部を含む N60-BASICプログラム生成
# (3) エミュレータ用 P6 テープファイルと実機ロード用 wav ファイル生成
# ----------------------------------------------------------------------

# ----------------------------------------------------------------------
# このバージョンは P6 PSG音源ドライバMML演奏テスト用サンプルとして以下も実施
# (0-a) PC-6001 PSG音源ドライバアセンブラソースにパッチ当て
# (0-b) PC-6001 PSG音源ドライバ用MMLソースを p6psgmmlc でコンパイル
# (0-c) 音源ドライバとMMLコンパイルデータを include するための db 文生成
# (0-d) 上記ドライバとデータを include する psgplay.asm を用意
# ----------------------------------------------------------------------

# ----------------------------------------------------------------------
# ビルドプロジェクト設定
# ----------------------------------------------------------------------

# ターゲット および ソースファイル名
TARGET=		odorumiku

# MML ソースファイル
MMLFILE?=	sm40196287_p6drv.mml

MMLDIR?=	./mml
MMLSRC?=	${MMLDIR}/${MMLFILE}

# BASIC プログラムベース (ローダ部 DATA 文以外の更新不要部分)
BAS_BASE=	${TARGET}-base.bas

# ----------------------------------------------------------------------
# 機械語データ配置情報 (現状はアセンブラやBASIC文記述と手動同期必要)
# ----------------------------------------------------------------------

# BASIC プログラム DATA文で埋め込むローダ部分の開始アドレス (16進)
LOADER_ADDR=	8A00

# BASIC プログラムから EXEC文で呼び出す機械語ルーチン部分の開始アドレス (16進)
# 現状は手動で同期必要
PROG_ADDR=	8B00

# 機械語部分 P6テープデータ先頭のヘッダデータバイト数
# 現状は手動で同期必要
P6HDRSIZE=	16

# ----------------------------------------------------------------------
# 必要なツール一式
# ----------------------------------------------------------------------

# Makefile中で使用するコマンド
AWK?=		awk
CAT?=		cat
CP?=		cp
ECHO?=		echo
DD?=		dd
GREP?=		grep
MKDIR?=		mkdir
MV?=		mv
PATCH?=		patch
RM?=		rm

# bin2db.sh と bin2data.sh のテキスト変換スクリプトで使用するコマンド
OD?=		od

CHECK_TOOLS_psgplay=	${AWK} ${CAT} ${CP}
#CHECK_TOOLS_psgplay+=	${ECHO}			# sh(1) ビルトイン
CHECK_TOOLS_psgplay+=	${DD} ${GREP} ${MKDIR} ${MV} ${PATCH} ${RM}

CHECK_TOOLS_psgplay+=	${OD}

# コマンドビルド用
CC?=		cc
#CC?=		clang

# txt2bas07.zip 取得と展開とビルドで使用するコマンド
WGET?=		wget
#WGET?=		ftp
UNZIP?=		unzip

CHECK_TOOLS_txt2bas=	${WGET}	${UNZIP} ${CC}

# p6psgmmlc や p6towav の git clone 用
GIT?=		git

CHECK_TOOLS_p6psgmmlc=	${GIT} ${CC}
CHECK_TOOLS_p6towav=	${GIT} ${CC}

# zx0 の git clone およびビルド用
CHECK_TOOLS_zx0=	${GIT} ${CC}

# ----------------------------------------------------------------------
# 機械語バイナリ→テキスト変換スクリプトとそれらのディレクトリ
# ----------------------------------------------------------------------

TOP=		.
TOOLSDIR=	${TOP}/tools

# bin2db.sh: バイナリから Z80 asm db文列を生成
BIN2DB=		${TOOLSDIR}/bin2db.sh

# bin2data.sh: バイナリから BASIC DATA文列を生成
BIN2DATA=	${TOOLSDIR}/bin2data.sh

# ----------------------------------------------------------------------
# Z80アセンブル用 Macroassembler AS インストール場所とコマンド定義
# http://john.ccac.rwth-aachen.de:8000/as/
# ----------------------------------------------------------------------

# Macroassembler AS
#ASPATH?=	/usr/local/bin
#ASPATH?=	/usr/pkg/bin
ASL=		asl
ASLOPTS=	-cpu z80 -L
P2BIN=		p2bin
PLIST=		plist

CHECK_TOOLS_asl=	${ASL} ${P2BIN} ${PLIST}

# ----------------------------------------------------------------------
# テープP6ファイルおよび wavファイル作成までに使用する外部ツール
# ----------------------------------------------------------------------

## ---------------------------------------------------------------------
## txt2bas: BASICテキストファイルから P6ファイル生成
## http://retropc.net/isio/mysoft/#txt2bas
## ---------------------------------------------------------------------
DOWNLOADDIR=	${TOP}/download
TXT2BASZIP=	txt2bas07.zip
TXT2BASURL=	http://retropc.net/isio/mysoft/
TXT2BASDIR=	${TOP}/txt2bas07
TXT2BAS=	${TXT2BASDIR}/source/txt2bas

## ---------------------------------------------------------------------
## p6psgmmlc: MMLソーステキストから P6 PSGドライバ用データをコンパイル
## ---------------------------------------------------------------------
P6PSGMMLCGITHUB= https://github.com/tsutsui/p6psgmmlc
P6PSGMMLCDIR=	${TOP}/p6psgmmlc
P6PSGMMLC=	${P6PSGMMLCDIR}/p6psgmmlc

## ---------------------------------------------------------------------
## p6towav: P6ファイルから wav ファイルを生成
## ---------------------------------------------------------------------
P6TOWAVGITHUB=	https://github.com/tsutsui/p6towav
P6TOWAVDIR=	${TOP}/p6towav
P6TOWAV=	${P6TOWAVDIR}/p6towav

## ---------------------------------------------------------------------
## zx0: ファイルを zx0 で圧縮
## ---------------------------------------------------------------------
ZX0GITHUB=	https://github.com/einar-saukas/ZX0
ZX0DIR=		${TOP}/ZX0
ZX0=		${ZX0DIR}/src/zx0
ZX0_OPT=	-f

# ----------------------------------------------------------------------
# PC-6001 PSG音源ドライバソース配置場所
# http://park10.wakwak.com/~yosh/p6/manual.html をどうにか持ってくる前提
# ----------------------------------------------------------------------
PSGDRVDIR=	${TOP}/psgdrv
PSGDRVSRCFILE=	psgdrv_asmsrc.TXT
PSGDRVSRC=	${PSGDRVDIR}/${PSGDRVSRCFILE}
PSGDRVPATCH=	${PSGDRVDIR}/${PSGDRVSRCFILE}.diff

# ----------------------------------------------------------------------
# ビルド生成ファイル
# ----------------------------------------------------------------------

# アセンブル結果
OBJ_P=		${TARGET}.p		# asl オブジェクトファイル
OBJ_LST=	${TARGET}.lst		# asl アセンブル後リストファイル
OBJ_BIN=	${TARGET}.bin		# rawバイナリ出力

# ローダ DATA 埋め込み済みの BASIC プログラム出力
BAS_PROG=	${TARGET}.bas

# テープファイル出力ディレクトリ
TAPEDIR=	${TOP}/tape

# テープファイル (.p6)
BAS_P6=		${TAPEDIR}/${TARGET}-bas.p6
DATA_P6=	${TAPEDIR}/${TARGET}-data.p6
ALL_P6=		${TAPEDIR}/${TARGET}.p6

# 実機ロード用 wav ファイル
BAS_WAV=	${TAPEDIR}/${TARGET}-bas.wav
DATA_WAV=	${TAPEDIR}/${TARGET}-data.wav

# ファイル別生成ターゲット定義
P6FILES=	${BAS_P6} ${DATA_P6} ${ALL_P6}
WAVFILES=	${BAS_WAV} ${DATA_WAV}

# ----------------------------------------------------------------------
# アセンブラソースファイル (include文で取り込むものを含む)
# ----------------------------------------------------------------------

ASMSRC=		${TARGET}.asm

ASMINCSRC=	psgdrv.asm
ASMINCSRC+=	psgdata.asm

ASMINCSRC+=	dzx0_fast.asm

# ----------------------------------------------------------------------
# ターゲット定義
# ----------------------------------------------------------------------
.PHONY: all p6files wavfiles

# デフォルトターゲットでは P6テープファイルと wav まで作成
all: p6files wavfiles

# エミュレータ用テープファイル一式 (.p6)
p6files: ${P6FILES}

# 実機ロード用 wav ファイル一式
wavfiles: ${WAVFILES}

# ----------------------------------------------------------------------
# 必要ツール存在チェック
# ----------------------------------------------------------------------

CHECK_TOOLS_SH=								\
	missing="";							\
	for tool in $$TOOLS; do						\
		case "$$tool" in					\
		""|-* )							\
			continue					\
			;;						\
		esac;							\
		if ! command -v "$$tool" > /dev/null 2>&1; then		\
			missing="$$missing $$tool";			\
		fi;							\
	done;								\
	if [ -n "$$missing" ]; then					\
		${ECHO} "$$TARGET のビルドに必要なコマンド"		\
		"$$missing がインストールされていません";		\
		exit 1;							\
	fi

CHECK_TOOLS_all=	${CHECK_TOOLS_psgplay}
CHECK_TOOLS_all+=	${CHECK_TOOLS_asl}
CHECK_TOOLS_all+=	${CHECK_TOOLS_txt2bas}
CHECK_TOOLS_all+=	${CHECK_TOOLS_p6psgmmlc}
CHECK_TOOLS_all+=	${CHECK_TOOLS_p6towav}
CHECK_TOOLS_all+=	${CHECK_TOOLS_zx0}

.PHONY: checktools

checktools:
	@TOOLS='${CHECK_TOOLS_all}' TARGET=psgplay;			\
	    ${CHECK_TOOLS_SH}
	@${ECHO} 'ビルドに必要なコマンドはインストールされています'

# ----------------------------------------------------------------------
# Macroassembler AS でビルドするファイルのサフィックスルール
# ----------------------------------------------------------------------

.SUFFIXES: .asm .p .bin

# アセンブル (オブジェクト生成)
.asm.p:
	@${ECHO} "==> $@ をアセンブル"
	# 必要ツール存在チェック
	@TOOLS='${CHECK_TOOLS_asl}' TARGET=アセンブラバイナリ;		\
	    ${CHECK_TOOLS_SH}
	${ASL} ${ASLOPTS} $<

# rawバイナリ生成
.p.bin:
	@${ECHO} "==> $@ を出力"
	# 必要ツール存在チェック
	@TOOLS='${CHECK_TOOLS_asl}' TARGET=アセンブラバイナリ;		\
	    ${CHECK_TOOLS_SH}
	${P2BIN} $<

# ----------------------------------------------------------------------
# p6psgmmlc を git clone で取得してビルド
# ----------------------------------------------------------------------
${P6PSGMMLC}:
	@${ECHO} "==> $@ を取得してビルド"
	# 必要ツール存在チェック
	@TOOLS='${CHECK_TOOLS_p6psgmmlc}' TARGET=p6psgmmlc;		\
	    ${CHECK_TOOLS_SH}
	${RM} -rf ${P6PSGMMLCDIR}
	# 乱暴に git clone
	${GIT} clone ${P6PSGMMLCGITHUB}
	# ビルド
	(cd ${P6PSGMMLCDIR} && ${MAKE})

DISTCLEANDIR+=	${P6PSGMMLCDIR}

# ----------------------------------------------------------------------
# p6towav を git clone で取得してビルド
# ----------------------------------------------------------------------
${P6TOWAV}:
	@${ECHO} "==> $@ を取得してビルド"
	# 必要ツール存在チェック
	@TOOLS='${CHECK_TOOLS_p6towav}' TARGET=p6towav;			\
	    ${CHECK_TOOLS_SH}
	# 乱暴に git clone
	${RM} -rf ${P6TOWAVDIR}
	# ビルド
	${GIT} clone ${P6TOWAVGITHUB}
	(cd ${P6TOWAVDIR} && ${MAKE})

DISTCLEANDIR+=	${P6TOWAVDIR}

# ----------------------------------------------------------------------
# txt2bas の zip アーカイブを取得してビルド
# ----------------------------------------------------------------------
${TXT2BAS}:
	@${ECHO} "==> $@ を取得してビルド"
	# 必要ツール存在チェック
	@TOOLS='${CHECK_TOOLS_txt2bas}' TARGET=txt2bas;			\
	    ${CHECK_TOOLS_SH}
	# 乱暴に取得展開
	${RM} -rf ${TXT2BASDIR}
	${MKDIR} -p ${DOWNLOADDIR}
	(cd ${DOWNLOADDIR} && ${WGET} ${TXT2BASURL}/${TXT2BASZIP})
	${UNZIP} -o ${DOWNLOADDIR}/${TXT2BASZIP}
	# ビルド
	(cd ${TXT2BASDIR}/source && ${MAKE})

DISTCLEANDIR+=	${DOWNLOADDIR}
DISTCLEANDIR+=	${TXT2BASDIR}

# ----------------------------------------------------------------------
# zx0 を git clone で取得してビルド
# ----------------------------------------------------------------------
${ZX0}:
	@${ECHO} "==> $@ を取得してビルド"
	# 必要ツール存在チェック
	@TOOLS='${CHECK_TOOLS_zx0}' TARGET=zx0;				\
	    ${CHECK_TOOLS_SH}
	# 乱暴に git clone
	${RM} -rf ${ZX0DIR}
	# ビルド
	${GIT} clone ${ZX0GITHUB}
	(cd ${ZX0DIR}/src && ${CC} -O -o zx0 zx0.c optimize.c compress.c memory.c)

DISTCLEANDIR+=	${ZX0DIR}

# ----------------------------------------------------------------------
# PSG driver: オリジナルのPSGドライバソースにパッチを当てる
# ----------------------------------------------------------------------
${PSGDRVSRC}:
	@${ECHO} "${PSGDRVSRCFILE} を取得して ${PSGDRVDIR} にコピーしてください"
	@false

psgdrv.asm: ${PSGDRVSRC} ${PSGDRVPATCH}
	@${ECHO} "==> ${PSGDRVSRC} をパッチして $@ を生成"
	${CP} ${PSGDRVSRC} .
	${PATCH} -p0 < ${PSGDRVPATCH}
	${MV} ${PSGDRVSRCFILE} $@

CLEANFILES+=	psgdrv.asm ${PSGDRVSRCFILE} ${PSGDRVSRCFILE}.orig

# ----------------------------------------------------------------------
# 160x90の画像データを VRAM形式に変換後 ZX0 圧縮して asm文を作成
# ----------------------------------------------------------------------
## ---------------------------------------------------------------------
## img2p6screen3: 画像ファイルから P6 VRAM データを生成
## ---------------------------------------------------------------------
IMG2P6SCREEN3GITHUB=	https://github.com/tsutsui/img2p6screen3
IMG2P6SCREEN3DIR=	${TOP}/img2p6screen3
IMG2P6SCREEN3=		${IMG2P6SCREEN3DIR}/img2p6screen3
IMG2P6SCREEN3_OPT=	-m 4 -x 160 -y 90

## img2p6screen3 の git clone およびビルド用
CHECK_TOOLS_img2p6screen3=	${GIT} ${CC}

## ---------------------------------------------------------------------
## img2p6screen を git clone で取得してビルド
## ---------------------------------------------------------------------
${IMG2P6SCREEN3}:
	@${ECHO} "==> $@ を取得してビルド"
	# 必要ツール存在チェック
	@TOOLS='${CHECK_TOOLS_img2p6screen3}' TARGET=img2p6screen3;	\
	    ${CHECK_TOOLS_SH}
	# 乱暴に git clone
	${RM} -rf ${IMG2P6SCREEN3DIR}
	# ビルド
	${GIT} clone ${IMG2P6SCREEN3GITHUB}
	(cd ${IMG2P6SCREEN3DIR} && ${MAKE})

DISTCLEANDIR+=	${IMG2P6SCREEN3DIR}

## ---------------------------------------------------------------------
## 画像データアセンブラソースファイル
## ---------------------------------------------------------------------

ASMIMGSRC+=	odorumiku01_160x90.asm
ASMIMGSRC+=	odorumiku02_160x90.asm
ASMIMGSRC+=	odorumiku03_160x90.asm
ASMIMGSRC+=	odorumiku04_160x90.asm
ASMIMGSRC+=	odorumiku05_160x90.asm
ASMIMGSRC+=	odorumiku06_160x90.asm
ASMIMGSRC+=	odorumiku07_160x90.asm
ASMIMGSRC+=	odorumiku08_160x90.asm
ASMIMGSRC+=	odorumiku09_160x90.asm
ASMIMGSRC+=	odorumiku10_160x90.asm
ASMIMGSRC+=	odorumiku11_160x90.asm
ASMIMGSRC+=	odorumiku12_160x90.asm
ASMIMGSRC+=	odorumiku13_160x90.asm
ASMIMGSRC+=	odorumiku14_160x90.asm
ASMIMGSRC+=	odorumiku15_160x90.asm
ASMIMGSRC+=	odorumiku16_160x90.asm

ASMINCSRC+=	${ASMIMGSRC}

## ---------------------------------------------------------------------
## 画像データ asm 再生成ルール
## ---------------------------------------------------------------------

## 画像データファイルディレクトリ
##  ${ASMIMGSRC} と同じ basename の png があればそのpng画像から生成する
IMAGEDIR=	${TOP}/image

## VRAMデータ作業ディレクトリ
##  ZX0 圧縮前のVRAMデータを置く作業ディレクトリ
VRAMDIR=	${TOP}/vram

.PHONY: imageasm
${ASMIMGSRC}: imageasm

imageasm: ${IMG2P6SCREEN3}
	@IMAGEDIR="${IMAGEDIR}" VRAMDIR="${VRAMDIR}"			\
	    IMG2P6SCREEN3="${IMG2P6SCREEN3}"				\
	    IMG2P6SCREEN3_OPT="${IMG2P6SCREEN3_OPT}"			\
	    ZX0="${ZX0}" ZX0_OPT="${ZX0_OPT}" BIN2DB="${BIN2DB}"	\
	    sh ${TOOLSDIR}/gen-image-asm.sh

DISTCLEANFILES+=	${ASMIMGSRC}
DISTCLEANDIR+=		${VRAMDIR}

# ----------------------------------------------------------------------
# PSG data: MMLコンパイルして zx0 圧縮して db文 asmファイル生成
# ----------------------------------------------------------------------

psgdata.asm: ${MMLSRC} ${P6PSGMMLC} ${ZX0}
	@${ECHO} "==> MMLファイル ${MMLSRC} をコンパイルして $@ を生成"
	${P6PSGMMLC} ${MMLSRC} psgdata.bin
	${ZX0} ${ZX0_OPT} psgdata.bin
	${BIN2DB} psgdata.bin.zx0 > $@

CLEANFILES+=	psgdata.asm psgdata.bin psgdata.bin.zx0

# ASL generates ${OBJ_LST} and ${OBJ_P}
${OBJ_P}: ${ASMSRC} ${ASMINCSRC} psgdata.asm

CLEANFILES+=	${OBJ_P} ${OBJ_LST}

# ----------------------------------------------------------------------
# BASIC: ローダ本体を DATA 文に変換して埋め込む
# ----------------------------------------------------------------------
# 1. .p のリンクアドレス情報から ${LOADER_ADDR} 部分のサイズを取得
# 2. そのバイト数のバイナリを bin2data で BASIC DATA 文に変換
# 3. BASIC プログラムベース部分に DATA を連結して BASIC プログラム全体を生成
# ----------------------------------------------------------------------

${BAS_PROG}: ${OBJ_BIN} ${BAS_BASE} ${OBJ_P}
	@${ECHO} "==> BASICプログラムテキスト $@ を生成"
	# 必要ツール存在チェック
	@TOOLS='${CHECK_TOOLS_psgplay}' TARGET=psgplay;			\
	    ${CHECK_TOOLS_SH}
	size_hex=$$(${PLIST} ${OBJ_P} | ${GREP} ${LOADER_ADDR} | \
	    ${AWK} '{print $$4}'); \
	size_dec=$$(( 0x$$size_hex )); \
	( ${CAT} ${BAS_BASE}; \
	  ${BIN2DATA} ${OBJ_BIN} $$size_dec ) > $@

CLEANFILES+=	${BAS_PROG}
CLEANFILES+=	${OBJ_BIN}

# ----------------------------------------------------------------------
# BASICプログラムから P6テープファイル生成
# ----------------------------------------------------------------------

${BAS_P6}: ${BAS_PROG} ${TXT2BAS}
	@${ECHO} "==> BASICプログラムP6ファイル $@ を生成"
	${MKDIR} -p ${TAPEDIR}
	${TXT2BAS} ${BAS_PROG} $@

# ----------------------------------------------------------------------
# 機械語部分（ヘッダ含む）から P6テープファイル生成
#   - (先頭のローダー部領域 - テープヘッダ分) をスキップ
# ----------------------------------------------------------------------

${DATA_P6}: ${OBJ_BIN}
	@${ECHO} "==> バイナリデータP6ファイル $@ を生成"
	${MKDIR} -p ${TAPEDIR}
	p6offset=$$(( 0x${PROG_ADDR} - 0x${LOADER_ADDR} - ${P6HDRSIZE} )); \
	    ${DD} if=${OBJ_BIN} of=$@ bs=1 skip=$$p6offset

# ----------------------------------------------------------------------
# BASIC 部分と本体データ部分を連結したエミュレータ用 P6テープファイル
# ----------------------------------------------------------------------

${ALL_P6}: ${BAS_P6} ${DATA_P6}
	@${ECHO} "==> 結合した $@ を生成"
	${CAT} ${BAS_P6} ${DATA_P6} > $@

# ----------------------------------------------------------------------
# p6towav で実機ロード用 wav 生成
# ----------------------------------------------------------------------

${BAS_WAV}: ${BAS_P6} ${P6TOWAV}
	@${ECHO} "==> P6ファイルから $@ を生成"
	${P6TOWAV} ${BAS_P6} $@

${DATA_WAV}: ${DATA_P6} ${P6TOWAV}
	@${ECHO} "==> P6ファイルから $@ を生成"
	${P6TOWAV} ${DATA_P6} $@

# ----------------------------------------------------------------------
# 配布用テープデータzip作成
# ----------------------------------------------------------------------
DISTDIR=	${TOP}/distdir
ZIPDIR=		${DISTDIR}/${TARGET}
TOPDIR!=	pwd
RELEASEZIP=	${TOPDIR}/${TARGET}.zip
ZIP?=		zip
ZIP_OPT?=	-9 -r

releasezip: ${RELEASEZIP}

${RELEASEZIP}: ${ALL_P6} ${WAVFILES} README-tape.md 
	${RM} -rf ${DISTDIR}
	${MKDIR} -p ${ZIPDIR}
	${CP} README-tape.md ${ZIPDIR}
	${CP} ${ALL_P6} ${ZIPDIR}
	${CP} ${WAVFILES} ${ZIPDIR}
	(cd ${DISTDIR} && ${ZIP} ${ZIP_OPT} ${RELEASEZIP} ${TARGET})

DISTCLEAN+=	${RELEASEZIP}
DISTCLEANDIR+=	${DISTDIR}

# ----------------------------------------------------------------------
# clean
# ----------------------------------------------------------------------
.PHONY: clean distclean

clean:
	${RM} -f ${CLEANFILES}
	${RM} -rf ${CLEANDIR}

distclean: clean
	${RM} -f ${DISTCLEANFILES}
	${RM} -rf ${DISTCLEANDIR}

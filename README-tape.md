おどる初音ミクGB feat. PC-6001 プログラム
========================

これはなに?
------

ニコニコ動画に投稿した
[おどる初音ミクGB feat. PC6001VX](https://www.nicovideo.jp/watch/sm45628241)
の実行プログラムテープバイナリとテープ音声wavデータを作成するプログラムを
[`p6psgplay-make`](https://github.com/tsutsui/p6psgplay-make)
を使って改めて作成したものです。

内容物
---

[`p6psgplay-make`](https://github.com/tsutsui/p6psgplay-make) の
`Makefile` をベースに作成した以下のテープファイルが含まれています。

* `odorumiku.p6` :  
    エミュ用テープデータ P6 形式ファイル BASIC部分 および 機械語+データ部分
* `odorumiku-bas.wav` :  
    実機用テープセーブデータ音 wavファイル BASIC部分
* `odorumiku-data.wav` :  
    実機用テープセーブデータ音 wavファイル 機械語+データ部分
* `README-tape.md`
    このファイル

エミュでの動かし方
---------

1.  機種設定および起動時の MODE (機種選択) は PC-6001(32K)を選択 (※1)
2.  `How Many Page?` は **2** を入力
3.  エミュレータのテープファイルとして `odorumiku.p6` を選択 (※2)
4.  `CLOAD` で BASIC プログラムロード
5.  `RUN` で BASIC プログラムを実行 →機械語+データパートのロード開始
6.  ロードが終わって `Push key to start!` の表示が出たら適当なキーを押す
7.  デモスタート! (※3)

---

※1  
[PC6001VX](https://github.com/eighttails/PC6001VX) で機種としてPC-6001を選択した場合は  
「設定」→「環境設定」→「基本」の「拡張カードリッジ」  
で「PC-6006 拡張ROM/RAMカートリッジ」を選択することで32KB仕様になります

※2  
テープファイルの指定方法について、
[PC6001VX](https://github.com/eighttails/PC6001VX) の場合は以下のとおりです

* テープの P6ファイルをデフォルトの `~/.pc6001vx4/tape` 以下に置く
* PC6001VX を起動 → マウス右クリックメニュー → 「TAPE」 → 「挿入」
* 開いたファイル選択ダイアログで P6ファイルを選択して「Open」を押す

※3  
エミュレータと設定によってはオーディオ再生が画面表示より遅れる場合があり、
曲と画面切り替えがズレているように見える場合があります。

---

実機での動かし方 (いったんテープに録音)
---------------------

1.  PCの音声出力端子（ヘッドホン端子等）とデータレコーダーの REC 端子を接続 (※4)
2.  録音用カセットテープを入れてして適当に先頭の録音可能位置にセットして待機
3.  PC側でBASIC部分のセーブデータ音 wav を再生すると同時にデータレコーダー側で録音を開始 (※5)
4.  続いてPC側で機械語+データ部分のセーブデータ音 wav を再生して続けて録音
5.  テープが用意できたらテープが現物になる以外は「エミュでの動かし方」と同じです

---

※4  
たいていの場合 PC側はステレオ、データレコーダー側はモノラルですが、
L側だけの接続でも問題ありません。

※5  
PCのオーディオドライバやプレーヤーによってはデータレコーダーのピーガー音を
ノイズと判断してミュートしてしまうものがあるようです。  
その場合はマニュアルその他を確認してミュート等を無効に設定してください。  
また、各種音響効果はロードに悪影響を及ぼすのですべて無効にしてください。

---

実機での動かし方 (wav直接ロード)
-------------------

1.  PCの音声出力端子と本体に接続したデータレコーダーケーブルの再生端子を接続 (※6)
2.  「エミュでの動かし方」の説明の `CLOAD` まで進めたら PC側でBASIC部分のwav再生を開始 (※7)
3.  `CLOAD` が終わったら PC側のwav再生も終了していることを確認
4.  `RUN` を実行して「カチッ」のリレー音がしたら PC側で機械語+データ部分のwav再生を開始
5.  ロードが終わって `Push key to start!` の表示が出たら適当なキーを押す
6.  デモスタート!

---

※6  
PC側のステレオ端子にデータレコーダーケーブルのモノラル端子を挿すとR側がGNDショート状態になります。  
たいていのヘッドホン端子は地絡を考慮して保護抵抗が入っているので壊れることはないと思いますが
心配な方はステレオプラグ⇔モノラルジャック変換ケーブルを用意してください。

※7  
再生音量については適宜調整してください。  
うまくロードができない場合は、「いったんテープに録音」の※5の注記にあるとおり
PC側のドライバや再生ソフトの設定も確認する必要があります。

---

おどる初音ミクデモを作った話
-----------

[関西オープンフォーラム2025](https://www.k-of.jp/2025/)で
[発表したスライド](https://speakerdeck.com/tsutsui/kof2025)にいくつかのネタは書いています。
それ以外の細かいネタに付いては気が向いたらブログに書くかもしれません。

KOFでのデモでは8フレーム非圧縮データでしたが、このバージョンはZX0圧縮を使って16フレームに拡張したものです。

使用素材
-----------

* 素材動画: [おどる初音ミク　トレスBB素材+内輪ネタ](https://youtu.be/HqisckcdLXo)
  および 素材GIF https://mstdn.maud.io/@giraffe_beer/114670336977720363
  Giraffe Heavy Factory / Giraffe Beer さん
* その親動画: [おどる紲星あかり　BB素材+使用例](https://www.nicovideo.jp/watch/sm40196287)
  さの さん
* さらにその親BGM： [meow bell](https://youtu.be/XjxQew29tCc)
  茶葉のぎか さん

使用ツール他
------

* WaveTone ver.2.73 ackieさん
* 3ML EDITOR v2.0.3 Build 783 ALOEさん
* MML2P6PSGDRV ver 1.0.0 TINY野郎さん (KOFデモバージョン作成時)
* PC-6001mk2/SR/6601/SR PSG音源ドライバ ver1.1c よっしゅさん

* ffmpeg 7.1.1
* [animegif2mono](https://github.com/tsutsui/animegif2mono)
* GIMP 2.10.38

* [txt2bas](http://retropc.net/isio/mysoft/#txt2bas) ver.0.7
* [ZX0](https://github.com/einar-saukas/ZX0)

* [img2p6screen3](https://github.com/tsutsui/img2p6screen3)
* [p6psgmmlc](https://github.com/tsutsui/p6psgmmlc)
* [p6towav](https://github.com/tsutsui/p6towav)

作者について
------

* X (formerly Twitter): @tsutsuii
* Mastodon: @tsutsuii@social.mikutter.hachune.net
* はてなブログ https://tsutsui.hatenablog.com/

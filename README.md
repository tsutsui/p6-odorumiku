おどる初音ミクGB feat. PC-6001 プログラム
========================

これはなに?
------

ニコニコ動画に投稿した
[おどる初音ミクGB feat. PC6001VX](https://www.nicovideo.jp/watch/sm45628241)
の実行プログラムテープバイナリとテープ音声wavデータを作成するプログラムを
[`p6psgplay-make`](https://github.com/tsutsui/p6psgplay-make)
を使って作成できるようにしたものです。

ビルド手順と生成物
------

まずは [`p6psgplay-make`](https://github.com/tsutsui/p6psgplay-make)
のビルドの説明を読んでください。

`git clone` して前述のビルドの準備をして `make` すると、
`tape` ディレクトリ内に以下のファイルが生成されます。

* `odorumiku.p6` :  
    エミュ用テープデータ P6 形式ファイル BASIC部分 および 機械語+データ部分
* `odorumiku-bas.wav` :  
    実機用テープセーブデータ音 wavファイル BASIC部分
* `odorumiku-data.wav` :  
    実機用テープセーブデータ音 wavファイル 機械語+データ部分

以下も途中の生成物として作られますがエミュレータ実行時は特に使う必要はありません。
* `odorumiku-bas.p6` :  
    エミュ用テープデータ P6 形式ファイル BASIC部分
* `odorumiku-data.p6` :  
    エミュ用テープデータ P6 形式ファイル 機械語+データ部分

デモの動かし方
---------
[`README-tape.md`](README-tape.md)を参照してください。

おどる初音ミクデモを作った話
-----------

[関西オープンフォーラム2025](https://www.k-of.jp/2025/)で
[発表したスライド](https://speakerdeck.com/tsutsui/kof2025)にいくつかのネタは書いています。
それ以外の細かいネタに付いては気が向いたらブログに書くかもしれません。

KOFでのデモでは8フレーム非圧縮データでしたが、このバージョンはZX0圧縮を使って16フレームに拡張したものです。

使用素材
-----------

`image` ディレクトリ以下の画像ファイル、および、 `mml` ディレクトリ内の曲データは以下のデータを元にしています。
使用条件は `image` ディレクトリ内の `README` ファイルおよび mmlソースファイル内の記載を確認してください。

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

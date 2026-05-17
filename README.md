# UIAPduino CH32V003 Mac

[ch32fun](https://github.com/cnlohr/ch32fun)とシンプルな `Makefile` のみでMacで[UAIPDuino](https://www.uiap.jp/uiapduino/pro-micro/ch32v003/v1dot4)開発をスタートする環境

[シームレススイッチ](https://www.uiap.jp/uiapduino/pro-micro/ch32v003/v1dot4#seamless-switch)あり

## 動作確認

- UIAPduino Pro Micro CH32V003 V1.4（CH32V003F4U6）
- Macbook M2

## 初回

- `xcode-select --install`
- riscvビルドのためのセットアップ
    - `brew tap riscv-software-src/riscv`
    - `brew install riscv-tools` (時間がかかる)
    - `brew test riscv-tools` (念のためこれが成功するのを確認する)
- `brew install pkg-config libusb`
- `git submodule update --init`
- `make -C external/ch32fun/minichlink`
- VSCodeに`llvm-vs-code-extensions.vscode-clangd`をインストール
- `brew install bear`
- `make clean && bear -- make`
- (VSCode再起動でLSPが動くはず)

## Lチカのための配線

PA1 -> 1kΩ抵抗 -> LEDアノード（長い方） -> LEDカソード -> GND

![](images/blinking.webp)

## 実行コマンド

- ビルド: `make`
- 書き込み: `make flash`
- 掃除: `make clean`

## 書き込みに失敗する場合

- リセットボタンを1度押して書き込みモードになるか確認する
- USBを差し直してリセットボタンを押す
- リセットボタンを押しながら差し直してすぐに離す

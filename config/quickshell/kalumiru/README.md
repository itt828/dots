# kalumiru

## 準備

フォントのダウンロード
https://phosphoricons.com/
からDownload all

Fonts/Regular/Phosphor.ttfをassets/fonts/Phosphor.ttfとしてコピー

```sh
make backend
```
をしてバックエンドのgoをビルド

## 起動

```sh
qs -c kalumiru
```

## 確認

```sh
make check-architecture  # Python 3.9 以上。qs.* と相対パスの静的 import を検査
make check-backend       # Go のテストと vet
qs -c kalumiru ipc call debug-ui openTokens
qs -c kalumiru ipc call debug-ui close
```

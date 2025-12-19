# スタイルファイルディレクトリ

このディレクトリには、論文執筆に必要なLaTeXスタイルファイル（`.sty`）やクラスファイル（`.cls`）を配置します。

## 使用方法

### 1. 会議フォーマットのスタイルファイルを追加

各論文プロジェクトで必要な会議フォーマットのスタイルファイルをこのディレクトリに配置してください。

例：
- ACM形式: `acmart.cls`
- IEEE形式: `IEEEtran.cls`
- Springer形式: `llncs.cls`

### 2. カスタムスタイルファイル

独自のスタイル定義やマクロを含むカスタムスタイルファイルもここに配置できます。

### 3. main.texでの読み込み

`src/main.tex`でドキュメントクラスやパッケージとして読み込みます：

```latex
% クラスファイルの場合
\documentclass[options]{acmart}

% スタイルファイルの場合
\usepackage{mystyle}
```

## 注意事項

- スタイルファイルは各会議や学会の公式サイトからダウンロードしてください
- ライセンスを確認し、再配布が許可されているか確認してください
- バージョン管理する場合は、ファイルのバージョン情報をコメントで記載することを推奨します
- 大きなスタイルファイルパッケージの場合は、`.gitignore`に追加してリポジトリに含めないことも検討してください

## 主要な会議フォーマットの入手先

- **ACM**: https://www.acm.org/publications/proceedings-template
- **IEEE**: https://www.ieee.org/conferences/publishing/templates.html
- **Springer LNCS**: https://www.springer.com/gp/computer-science/lncs/conference-proceedings-guidelines
- **USENIX**: https://www.usenix.org/conferences/author-resources/paper-templates

## ディレクトリ構成例

```
sty/
├── README.md          # このファイル
├── acmart.cls         # ACMクラスファイル
├── ACM-Reference-Format.bst  # ACM参考文献スタイル
└── mystyle.sty        # カスタムスタイルファイル
```


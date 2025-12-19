# LaTeX論文執筆ベーステンプレート

LaTeX論文執筆のためのベーステンプレート。このリポジトリをforkして論文執筆を開始できます。

**特徴**: 日英両対応 | Makefileで簡単ビルド | textlint対応 | 会議フォーマット対応

---

## 📋 目次

1. [初回セットアップ](#1-初回セットアップ)
2. [プロジェクト開始](#2-プロジェクト開始)
3. [使い方](#3-使い方)
4. [トラブルシューティング](#4-トラブルシューティング)

---

## 1. 初回セットアップ

### 1.1 LaTeX環境

**macOS**: [MacTeX](https://www.tug.org/mactex/)をインストール（推奨）  
**Ubuntu/Debian**: `sudo apt-get install texlive-full`  
**Windows**: [TeX Live](https://www.tug.org/texlive/)をインストール

### 1.2 必須パッケージ

```bash
# フォントパッケージ（5-10分）
sudo tlmgr install collection-fontsrecommended collection-fontsextra
```

### 1.3 環境変数（日本語使用時）

```bash
# ~/.zshrc または ~/.bashrc に追加
echo 'export LC_ALL=en_US.UTF-8' >> ~/.zshrc
echo 'export LANG=en_US.UTF-8' >> ~/.zshrc
source ~/.zshrc
```

### 1.4 textlint（オプション）

```bash
# Node.jsインストール（macOS）
brew install node

# textlintインストール
npm install -g textlint textlint-filter-rule-comments \
  textlint-rule-preset-ja-technical-writing \
  textlint-rule-preset-ja-spacing textlint-rule-prh
```

### 1.5 確認

```bash
lualatex --version && pdflatex --version
```

---

## 2. プロジェクト開始

### 2.1 リポジトリのfork

```bash
git clone https://github.com/your-username/your-paper-repo.git
cd your-paper-repo
```

### 2.2 ディレクトリ構成

```
├── main_ja.tex / main_en.tex  # メインファイル（基本編集不要）
├── src_ja/ / src_en/          # ここを編集
│   ├── 00_metadata.tex          # タイトル・著者
│   ├── 00_abstract.tex          # 概要
│   └── 01_introduction.tex      # 本文
├── bib/                       # 参考文献
├── figs/                      # 図表
├── sty/                       # 会議フォーマット
└── out/                       # 生成PDF
```

### 2.3 会議フォーマット追加（必要時）

```bash
# スタイルファイルをsty/に配置
cp nlp2026.cls sty/

# main_ja.texの\documentclassを変更
# \documentclass[lualatex]{nlp2026}
```

**推奨**: 会議のサンプルtexを`main_ja.tex`または`main_en.tex`に置き換える

---

## 3. 使い方

### 📝 執筆

**日本語**: `src_ja/00_metadata.tex`, `00_abstract.tex`, `01_introduction.tex`を編集  
**英語**: `src_en/`内の同様のファイルを編集  
**参考文献**: `bib/references.bib`に追加し、本文で`\cite{key}`

### 🔨 ビルド

```bash
make LANG=ja    # 日本語PDF → out/main_ja.pdf
make LANG=en    # 英語PDF → out/main_en.pdf
```

### ✅ チェック

```bash
make textlint-ja    # 日本語チェック
make cleanall       # 一時ファイル削除
```

### 📌 よく使うコマンド

| コマンド | 説明 |
|---------|------|
| `make LANG=ja` | 日本語PDF生成 |
| `make cleanall` | クリーンアップ |
| `make textlint-ja` | 文章チェック |
| `make help` | ヘルプ |

---

## 4. トラブルシューティング

### 🔧 よくあるエラーと解決法

#### フォントエラー
```
! Font Inconsolatazi4-Regular not loadable
! LaTeX Error: File 'newtxtext.sty' not found.
```
→ `sudo tlmgr install collection-fontsrecommended collection-fontsextra`

#### ロケールエラー（日本語）
```
Unable to read locale data
```
→ `export LC_ALL=en_US.UTF-8 && export LANG=en_US.UTF-8`  
→ または`~/.zshrc`に追記（恒久的）

#### 参考文献エラー
```
LaTeX Warning: Citation 'XXX' undefined.
```
**確認事項:**
1. `bib/references.bib`にエントリが存在するか
2. `\cite{key}`の`key`が一致しているか
3. `\bibliographystyle{jplain}`（日本語）または`{plain}`（英語）が正しいか
4. `make cleanall && make LANG=ja`で再ビルド

#### パッケージエラー
```
! LaTeX Error: File 'XXX.sty' not found.
```
→ `sudo tlmgr install XXX`

#### textlintエラー
```
textlint: command not found
```
→ `npm install -g textlint textlint-filter-rule-comments textlint-rule-preset-ja-technical-writing`

#### PDFが生成されない

**チェックリスト:**
1. `less tmp/main_ja.log`でエラー確認
2. `make cleanall && make LANG=ja`
3. 環境変数確認: `echo $LC_ALL`（空なら設定）
4. フォントインストール確認

#### 一時ファイルが残る
```bash
make cleanall    # または
rm -f *.aux *.log *.bbl *.blg *.out
```

---

## 📚 補足情報

<details>
<summary>📖 Makefileコマンド一覧</summary>

| コマンド | 説明 |
|---------|------|
| `make LANG=ja` | 日本語PDF生成 |
| `make LANG=en` | 英語PDF生成 |
| `make cleanall` | 完全クリーンアップ |
| `make textlint-ja` | 日本語チェック |
| `make diff COMMITHASH=abc123` | 差分PDF生成 |
| `make help` | ヘルプ表示 |

</details>

<details>
<summary>🎨 主要な会議フォーマット</summary>

```latex
% NLP（言語処理学会）
\documentclass[lualatex]{nlp2026}

% ACM
\documentclass[sigconf]{acmart}

% IEEE
\documentclass[conference]{IEEEtran}

% Springer LNCS
\documentclass{llncs}
```

**手順**: スタイルファイル（`.cls`）を`sty/`に配置 → `main_ja.tex`の`\documentclass`を変更 → ビルド

</details>

<details>
<summary>❓ FAQ</summary>

**Q: 日本語と英語を同時に使用できますか？**  
A: はい。`main_ja.tex`と`main_en.tex`を別々にビルドしてください。

**Q: Overleafで使用できますか？**  
A: 可能です。メインファイルとコンパイラを指定してください（Makefileは使用不可）。

**Q: CIで自動ビルドしたい**  
A: GitHub Actions等で`texlive/texlive` Dockerイメージを使用できます。

</details>

---

**参考**: [TeX Live](https://www.tug.org/texlive/) | [textlint](https://textlint.github.io/) | [BibTeX入門](https://www.bibtex.org/)

**ライセンス**: このテンプレート - MIT / 会議フォーマット - 各会議のライセンスに従う

---

**📌 開始前チェック**: `src_ja/00_metadata.tex`でタイトル・著者を編集 → `make LANG=ja`を実行！

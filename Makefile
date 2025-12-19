# LaTeX論文ビルド用Makefile
# 使用方法:
#   日本語: make LANG=ja
#   英語:   make LANG=en

# ディレクトリ設定
TMPDIR=tmp
OUTDIR=out

# 言語設定 (ja: 日本語, en: 英語)
LANG ?= ja

# メインファイル設定（言語に応じて自動選択）
ifeq ($(LANG),ja)
    MAINFILE=main_ja.tex
else
    MAINFILE=main_en.tex
endif
FILENAME = $(basename $(MAINFILE))
PDFNAME = ${FILENAME}.pdf

# Docker設定（オプション）
TEXLIVEIMAGE=texlive/texlive:TL2023-historic
DOCKER=docker run -v $(CURDIR):/work -w /work/tmp ${TEXLIVEIMAGE}

# コンパイラ設定
ifeq ($(LANG),ja)
    # 日本語用
    PDFLATEX=lualatex
    BIBTEX=pbibtex
    SRCDIR=src_ja
else
    # 英語用
    PDFLATEX=pdflatex
    BIBTEX=bibtex
    SRCDIR=src_en
endif

# ツール設定
LATEXPAND=latexpand
LATEXDIFF=latexdiff
COMMITHASH=NULL

.PHONY: all pdf tmp clean cleanall diff textlint-ja textlint-en textlint help

# デフォルトターゲット
all: pdf

# PDF生成
pdf: tmp
	cd ${TMPDIR} && ${PDFLATEX} -interaction=nonstopmode ${MAINFILE} || true
	cd ${TMPDIR} && ${BIBTEX} ${FILENAME} || true
	cd ${TMPDIR} && ${PDFLATEX} -interaction=nonstopmode ${FILENAME} || true
	cd ${TMPDIR} && ${PDFLATEX} -interaction=nonstopmode ${FILENAME} || true
	@if [ -f ${TMPDIR}/${PDFNAME} ]; then \
		cp ${TMPDIR}/${PDFNAME} ${OUTDIR}/; \
		echo "PDF生成完了: ${OUTDIR}/${PDFNAME}"; \
	else \
		echo "エラー: PDFの生成に失敗しました"; \
		exit 1; \
	fi

# tmpディレクトリの準備
tmp:
	mkdir -p ${TMPDIR}
	mkdir -p ${OUTDIR}
	cp ${MAINFILE} ${TMPDIR}/
	cp -r ${SRCDIR} ${TMPDIR}/
	cp -r figs ${TMPDIR}/ 2>/dev/null || true
	cp -r bib ${TMPDIR}/ 2>/dev/null || true
	@if [ -d sty ] && [ "$$(ls -A sty 2>/dev/null | grep -v README.md)" ]; then \
		cp -r sty ${TMPDIR}/; \
	fi

# クリーンアップ（tmpとoutのみ）
clean:
	rm -rf ${TMPDIR}/*
	rm -rf ${OUTDIR}/*
	@echo "クリーンアップ完了"

# 完全クリーンアップ（ルートディレクトリの一時ファイルも削除）
cleanall: clean
	@echo "ルートディレクトリの一時ファイルを削除中..."
	rm -f *.aux *.log *.bbl *.blg *.out *.fls *.fdb_latexmk *.synctex.gz
	@echo "完全クリーンアップ完了"

# 差分PDF生成
diff: tmp
ifndef COMMITHASH
	@echo "使用方法: make diff COMMITHASH=<commit-hash>"
	@echo "例: make diff COMMITHASH=HEAD~1"
	@exit 1
endif
	@if [ "${COMMITHASH}" = "NULL" ]; then \
		echo "使用方法: make diff COMMITHASH=<commit-hash>"; \
		echo "例: make diff COMMITHASH=HEAD~1"; \
		exit 1; \
	fi
	@if ! command -v latexdiff-vc >/dev/null 2>&1; then \
		echo "latexdiff-vcがインストールされていません"; \
		echo "インストール方法: sudo tlmgr install latexdiff"; \
		exit 1; \
	fi
	cd ${TMPDIR} && latexdiff-vc -e utf8 --git --flatten --force -r ${COMMITHASH} ${FILENAME}.tex
	@if command -v gsed >/dev/null 2>&1; then \
		cd ${TMPDIR} && gsed -i 's/\\providecommand{\\DIFadd}\[1\]{{\\protect\\color{blue}\\uwave{#1}}} %DIF PREAMBLE/\\providecommand{\\DIFadd}[1]{{\\protect\\color{blue}#1}} %DIF PREAMBLE/' ${FILENAME}-diff${COMMITHASH}.tex; \
		cd ${TMPDIR} && gsed -i 's/\\providecommand{\\DIFdel}\[1\]{{\\protect\\color{red}\\sout{#1}}}                      %DIF PREAMBLE/\\providecommand{\\DIFdel}[1]{}                      %DIF PREAMBLE/' ${FILENAME}-diff${COMMITHASH}.tex; \
	elif command -v sed >/dev/null 2>&1; then \
		cd ${TMPDIR} && sed -i.bak 's/\\providecommand{\\DIFadd}\[1\]{{\\protect\\color{blue}\\uwave{#1}}} %DIF PREAMBLE/\\providecommand{\\DIFadd}[1]{{\\protect\\color{blue}#1}} %DIF PREAMBLE/' ${FILENAME}-diff${COMMITHASH}.tex; \
		cd ${TMPDIR} && sed -i.bak 's/\\providecommand{\\DIFdel}\[1\]{{\\protect\\color{red}\\sout{#1}}}                      %DIF PREAMBLE/\\providecommand{\\DIFdel}[1]{}                      %DIF PREAMBLE/' ${FILENAME}-diff${COMMITHASH}.tex; \
		cd ${TMPDIR} && rm -f ${FILENAME}-diff${COMMITHASH}.tex.bak; \
	fi
	cd ${TMPDIR} && ${PDFLATEX} -synctex=1 -shell-escape -file-line-error -interaction=nonstopmode ${FILENAME}-diff${COMMITHASH}.tex
	cd ${TMPDIR} && ${BIBTEX} ${FILENAME}-diff${COMMITHASH} || true
	cd ${TMPDIR} && ${PDFLATEX} -synctex=1 -shell-escape -file-line-error -interaction=nonstopmode ${FILENAME}-diff${COMMITHASH}.tex
	cd ${TMPDIR} && ${PDFLATEX} -synctex=1 -shell-escape -file-line-error -interaction=nonstopmode ${FILENAME}-diff${COMMITHASH}.tex
	cp ${TMPDIR}/${FILENAME}-diff${COMMITHASH}.pdf ${OUTDIR}/
	@echo "差分PDF生成完了: ${OUTDIR}/${FILENAME}-diff${COMMITHASH}.pdf"

# Textlint for Japanese
textlint-ja:
	@echo "Running textlint for Japanese files in src_ja/..."
	@if [ -f ./node_modules/.bin/textlint ]; then \
		./node_modules/.bin/textlint --config .textlintrc.ja src_ja/*.tex; \
	elif command -v textlint >/dev/null 2>&1; then \
		textlint --config .textlintrc.ja src_ja/*.tex; \
	else \
		echo "Error: textlint is not installed."; \
		echo "Please install it globally with:"; \
		echo "  npm install -g textlint textlint-filter-rule-comments \\"; \
		echo "    textlint-rule-preset-ja-technical-writing \\"; \
		echo "    textlint-rule-preset-ja-spacing textlint-rule-prh \\"; \
		echo "    textlint-rule-write-good textlint-rule-alex \\"; \
		echo "    textlint-rule-rousseau textlint-rule-no-dead-link \\"; \
		echo "    textlint-rule-terminology"; \
		exit 1; \
	fi

# Textlint for English
textlint-en:
	@echo "Running textlint for English files in src_en/..."
	@if [ -f ./node_modules/.bin/textlint ]; then \
		./node_modules/.bin/textlint --config .textlintrc.en src_en/*.tex; \
	elif command -v textlint >/dev/null 2>&1; then \
		textlint --config .textlintrc.en src_en/*.tex; \
	else \
		echo "Error: textlint is not installed."; \
		echo "Please install it globally with:"; \
		echo "  npm install -g textlint textlint-filter-rule-comments \\"; \
		echo "    textlint-rule-preset-ja-technical-writing \\"; \
		echo "    textlint-rule-preset-ja-spacing textlint-rule-prh \\"; \
		echo "    textlint-rule-write-good textlint-rule-alex \\"; \
		echo "    textlint-rule-rousseau textlint-rule-no-dead-link \\"; \
		echo "    textlint-rule-terminology"; \
		exit 1; \
	fi

# Run both textlint checks
textlint: textlint-ja textlint-en

# ヘルプ
help:
	@echo "LaTeX論文ビルドシステム"
	@echo ""
	@echo "使用可能なターゲット:"
	@echo "  make [pdf]              - PDFを生成（デフォルト）"
	@echo "  make clean              - 一時ファイルと出力ファイルを削除"
	@echo "  make cleanall           - 完全クリーンアップ（ルートの一時ファイルも削除）"
	@echo "  make textlint           - 文章の品質チェック（日英両方）"
	@echo "  make textlint-ja        - 日本語文章のチェック"
	@echo "  make textlint-en        - 英語文章のチェック"
	@echo "  make diff COMMITHASH=x  - 指定コミットとの差分PDFを生成"
	@echo "  make help               - このヘルプを表示"
	@echo ""
	@echo "言語設定:"
	@echo "  LANG=ja (デフォルト)    - 日本語（main_ja.tex、LuaLaTeX使用）"
	@echo "  LANG=en                 - 英語（main_en.tex、pdfLaTeX使用）"
	@echo ""
	@echo "出力先:"
	@echo "  PDF: out/ ディレクトリ"
	@echo ""
	@echo "例:"
	@echo "  make LANG=ja        - 日本語でPDF生成"
	@echo "  make LANG=en        - 英語でPDF生成"
	@echo "  make diff COMMITHASH=HEAD~1 LANG=ja   - 1つ前のコミットとの差分"

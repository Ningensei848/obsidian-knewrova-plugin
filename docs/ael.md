# AEL を使ったプラグイン開発

## 準備

開発環境は macOS、または glibc 版 Linux。Windows では WSL2 の Linux 環境を利用できる。Node.js 24 と pnpm 10.29.1 を想定する。Obsidian の利用者に AEL は不要。

リポジトリ直下で実行する。インストール先はプロジェクトの外に置く。初期仕様は同梱しているため、setup やフックの登録は不要。

```bash
npm install --prefix "$HOME/.local/knewrova-ael" --ignore-scripts --no-audit --no-fund @0xff-ai/ael@0.2.0
export PATH="$HOME/.local/knewrova-ael/node_modules/.bin:$PATH"
ael --version
pnpm install --frozen-lockfile --ignore-scripts
ael check --strict
pnpm test
```

新しいシェルでは上記の export を再実行する。Windows と Linux で同じ node_modules を使い回さない。

## 例　保存期限の表示を修正する

1. `ael contract src/lib/LifeSpan.ts` で依存制約、計算関数のシグネチャとテストを読む。設計理由は `ael inspect decision.single_sync_owner` で確認する。
2. 個別機能は Obsidian API と渡された設定や処理を使う。初期化と設定の集約は main.ts、settings.ts、types.ts に置く。現段階では同期機能を追加していない。
3. `pnpm exec vitest run tests/lib/LifeSpan.test.ts` で年度境界を試し、次の検査を行う。

```bash
ael check --strict
pnpm test
pnpm exec tsc --noEmit --moduleResolution bundler
pnpm run lint
pnpm run build
```

型検査のオプションは Vite の型定義を解決するために指定する。検査結果と実機の動作確認を分けて記録する。

## 検出範囲

| 変更 | 確認方法 |
|---|---|
| 個別機能から初期化層、開発用スクリプト、child_process への直接 import | AEL の arch/forbidden-dep |
| calculateExpiryDate のシグネチャ変更 | drift/signature-changed |
| 登録済みの3つのテストファイルの変更 | drift/verifier-modified。日本語名の一部が自動検出されないためファイル単位で監視 |
| 年度計算のずれ、表示順、貼り付けの挙動 | Vitest を実行。AEL は実行結果を判定しない |
| 実行時に組み立てる依存先、外部プロセスの実効的な制限 | 実装レビューと動作試験が必要 |

## PR でのレビュー

通常の編集ではロックを更新しない。仕様変更を意図した場合のみ、対象のテストを実行してから `ael lock` の変更一覧と `git diff -- .ael tests` を確認する。新たな機能にも所有者と回帰試験を割り当てる。再ロックの理由を PR に書く。

```bash
git fetch origin main
base="$(git merge-base origin/main HEAD)" || exit 1
ael diff --base "$base" --fail-on-breaking
```

PR の CI は提案された仕様で検査するために --yes を使用し、比較元を対象ブランチとの共通祖先に固定する。禁止規則の削除は差分検査で失敗する。テストとロックを同時に変更すると review required のまま成功する場合がある。仕様・ロック・CI の変更はマージ前に人が確認する。この試行ではブランチ保護や自動マージの設定を変更しない。

## 反例を再現する

コミット済みの状態から、使い捨てのコピーで子プロセス依存の検出を試せる。作業中のファイルは変更しない。

```bash
(
  set -eu
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  git clone --quiet --no-local . "$tmp/plugin"
  cd "$tmp/plugin"
  ael check --strict
  printf '\nimport "node:child_process";\n' >> src/lib/LifeSpan.ts
  rc=0
  ael check --strict > "$tmp/check.log" 2>&1 || rc=$?
  cat "$tmp/check.log"
  test "$rc" = 1
  grep -q 'arch/forbidden-dep' "$tmp/check.log"
  grep -q 'decision.single_sync_owner' "$tmp/check.log"
)
```

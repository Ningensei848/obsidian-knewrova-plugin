# プラグイン開発

- 開発用の AEL は v0.2.0。準備は [導入と試験](docs/ael.md) を参照。
- 編集前に `ael contract <対象ファイル>` を読んで、依存禁止と検証対象を確認する。新しいファイルを作る場合は同じ機能の既存ファイルと `ael map` を確認する。
- `src/lib/` の機能には必要な値やコールバックを渡す。初期化層、開発用スクリプト、Node.js の子プロセス起動に直接依存させない。
- 編集後は `ael check --strict`、`pnpm test`、`pnpm run lint`、`pnpm run build` を実行する。型検査は `pnpm exec tsc --noEmit --moduleResolution bundler` を使う。
- 通常の実装変更で警告を消すために検証を弱めたり、再ロックしたりしない。仕様や既存テストを意図して変更する場合は、理由、影響範囲、再ロックの差分を示す。CI の成功を仕様変更の承認と扱わない。

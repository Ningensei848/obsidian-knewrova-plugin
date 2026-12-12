import ael
import ael.impl
import ael.ref

ael.Component("plugin") {
    title = "プラグインの初期化と設定"
    statement = "各機能を組み立て、設定の読み書きとライフサイクルを管理する。"
    uses = [ref.component("directory"), ref.component("lifespan"), ref.component("paste")]
}
impl.Bind(ref.component("plugin")) {
    owns = [impl.glob("src/main.ts"), impl.glob("src/settings.ts"), impl.glob("src/types.ts")]
}
ael.Component("features") {
    title = "Vault の個別機能"
    statement = "Obsidian の API と、初期化時に渡された設定・コールバックを使う。"
    forbids = [
        ael.Forbid(ref.component("plugin")) {
            reason = "機能から初期化層を呼び戻さず、必要な値と処理を注入する。"
        },
        ael.Forbid(ref.component("process")) { per = [ref.decision("single_sync_owner")] },
        ref.component("tooling")
    ]
}
impl.Bind(ref.component("features")) { owns = [impl.glob("src/lib/**")] }

ael.Component("directory") {
    parent = ref.component("features")
    title = "表示名と並び順"
    statement = "ファイルエクスプローラー上の表示名と並び順を変更し、解除時に戻す。"
}
impl.Bind(ref.component("directory")) {
    owns = [impl.glob("src/lib/DirectoryNameOverwrite.ts")]
    verified_by = [impl.file("tests/lib/DirectoryNameOverwrite.test.ts")]
}

ael.Component("lifespan") {
    parent = ref.component("features")
    title = "保存期限の表示"
    statement = "年度の境界を考慮して保存期限を計算し、文書に表示する。"
}
impl.Bind(ref.component("lifespan")) {
    owns = [impl.glob("src/lib/LifeSpan.ts")]
    code = [impl.symbol("LifeSpanFeature::calculateExpiryDate")]
    verified_by = [impl.file("tests/lib/LifeSpan.test.ts")]
}

ael.Component("paste") {
    parent = ref.component("features")
    title = "貼り付け時の置換"
    statement = "設定されたルールに一致した貼り付け文字列を置換する。"
}
impl.Bind(ref.component("paste")) {
    owns = [impl.glob("src/lib/PasteReplacement.ts")]
    verified_by = [impl.file("tests/lib/PasteReplacement.test.ts")]
}

ael.Component("process") {
    external = True
    title = "Node.js のプロセス起動"
    statement = "子プロセスを作成する Node.js 標準モジュール。"
}
impl.Bind(ref.component("process")) { packages = ["child_process", "node:child_process"] }
ael.Decision("single_sync_owner") {
    title = "同期処理の実行主体を一つにする"
    statement = "個別機能は直接プロセスを起動しない。"
    rationale = "機能ごとに Git を実行すると、同期の排他と障害時の復旧を一元管理できない。"
    rejected_alternatives = {
        git_per_feature = "個々のイベントから Git を起動すると既存の同期処理と競合する。"
    }
    governs = [ref.component("features")]
}

ael.Component("tooling") {
    title = "開発用スクリプト"
    statement = "ビルド、開発用 Vault の準備、リリースの補助を行う。"
}
impl.Bind(ref.component("tooling")) { owns = [impl.glob("*.mjs"), impl.glob("scripts/**"), impl.glob("eslint.config.mts"), impl.glob("vitest.config.ts")] }

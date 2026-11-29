# dotfiles

個人の開発環境で使用する設定ファイルと Agent Skills を管理するリポジトリです。
Neovim、WezTerm、Starship、Windows Terminal の設定を中心に、Linux・macOS・Windows の環境差を考慮した設定を置いています。すべての機能が全 OS で動作することを保証するものではありません。

## 構成

| パス | 内容 |
| --- | --- |
| [`nvim/`](nvim/) | Neovim の基本設定、プラグイン、LSP、キーマップ、スニペット |
| [`wezterm/`](wezterm/) | WezTerm の表示、キー・マウス操作、ステータス、イベント |
| [`starship.toml`](starship.toml) | OS・ディレクトリ・Git・言語バージョン・時刻などを表示するプロンプト |
| [`WinTerm/setting.json`](WinTerm/setting.json) | Windows Terminal のプロファイル、フォント、配色、キー操作 |
| [`.tmux.conf`](.tmux.conf) | tmux のペイン操作、vi 形式のコピー操作、ステータス表示、プラグイン（TPM） |
| [`claude/status-line.py`](claude/status-line.py) | Claude Code のステータスライン（モデル・コンテキスト使用率・利用上限）を出力するスクリプト |
| [`agent-skills/`](agent-skills/) | AI エージェント向けの共通ルールと用途別スキル |
| [`scripts/`](scripts/) | Agent Skills をシンボリックリンクで配置するスクリプト |
| [`AGENTS.md`](AGENTS.md) | このリポジトリを編集する AI エージェント向けの作業方針 |
| [`CLAUDE.md`](CLAUDE.md) | Claude 向けの入口。`@AGENTS.md` で共通の作業方針を読み込む |

アプリケーション本体や言語ランタイムをインストールする、一括セットアップスクリプトはありません。必要な設定だけを選んで利用してください。

## 前提となるツール

- **Neovim**: `vim.lsp.config()` / `vim.lsp.enable()` を使用するため、少なくとも 0.11 以降が必要です。プラグイン側がさらに新しいバージョンを要求する場合があります。
  - 初回のプラグイン取得には Git とネットワーク接続が必要です。
  - Telescope のネイティブ拡張のビルドには C コンパイラと、Unix 系では Make、Windows では CMake が必要です。
  - LSP やフォーマッタに応じて Node.js、Python、Go、Rust などを別途用意してください。
  - クリップボード連携には、OS に合ったクリップボードプロバイダが必要です。
- **WezTerm / Starship / Windows Terminal / tmux**: 使用するものを別途インストールしてください。
  - WezTerm は Windows で `pwsh -Login`、Linux で `bash -l` を起動します。
  - tmux のプラグインを使う場合は、TPM の導入とプラグインの取得に Git とネットワーク接続が必要です。
- **フォント**: Starship・Neovim・Windows Terminal のアイコン表示には Nerd Font 対応フォントを用意してください。WezTerm は Nerd Font の記号を同梱しているため、Linux でフォントを指定していなくても多くのアイコンを表示できます。
  - WezTerm の Windows・macOS 向け設定は `Hack Nerd Font` と `源柔ゴシック等幅` を指定しています。
  - Windows Terminal は `HackGen Console NF` を指定しています。
- **Claude Code のステータスライン**: Python 3 が必要です（標準ライブラリのみ使用。構文上の下限は 3.7 で、3.7 での動作は未検証）。
- **Agent Skills の配置**: Python 3（構文上の下限は 3.7。3.7 での動作は未検証）。Windows ではシンボリックリンク作成のため、開発者モードまたは適切な権限も必要です。

## 設定の配置

既存の設定をバックアップしてから配置してください。シンボリックリンクで利用すると、このリポジトリの変更が使用中の環境に直接反映されます。

### Linux / macOS

リポジトリのルートで実行する例です。配置先がすでに存在する場合は、内容を確認して退避してください。以下では強制上書きしません。

```sh
DOTFILES="$(pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$CONFIG_HOME"

ln -s "$DOTFILES/nvim" "$CONFIG_HOME/nvim"
ln -s "$DOTFILES/wezterm" "$CONFIG_HOME/wezterm"
ln -s "$DOTFILES/starship.toml" "$CONFIG_HOME/starship.toml"
ln -s "$DOTFILES/.tmux.conf" "$HOME/.tmux.conf"

mkdir -p "$HOME/.claude"
ln -s "$DOTFILES/claude/status-line.py" "$HOME/.claude/status-line.py"
```

必要な `ln` コマンドだけを実行してください。既存のディレクトリがある場合、`ln` がその中にリンクを作ることもあるため、配置先が存在しないことを事前に確認してください。

Claude Code のステータスラインは、スクリプトを配置したうえで `~/.claude/settings.json` に次の項目を追加して有効にします。`settings.json` は Claude Code や連携アプリが自動で書き換え、端末固有の hooks なども含むため、このリポジトリでは管理せず各端末で編集してください。

```json
"statusLine": {
  "type": "command",
  "command": "python3 ~/.claude/status-line.py"
}
```

Python の実行コマンドが `python3` でない環境では、`command` の先頭を書き換えてください。

Starship は設定ファイルの配置だけでなく、シェル側の初期化も必要です。利用するシェルの設定ファイルに、該当する行を追加してください。

```sh
# Bash: ~/.bashrc
eval "$(starship init bash)"

# Zsh: ~/.zshrc
eval "$(starship init zsh)"
```

### Windows

設定ディレクトリ全体をコピーするか、シンボリックリンクで配置します。

| 元ファイル / ディレクトリ | 標準的な配置先 |
| --- | --- |
| `nvim/` | `$env:LOCALAPPDATA\nvim` |
| `wezterm/` | `$HOME\.config\wezterm` |
| `starship.toml` | `$HOME\.config\starship.toml` |
| `claude/status-line.py` | `$HOME\.claude\status-line.py` |

Claude Code のステータスラインは、`$HOME\.claude\settings.json` の `statusLine` で `command` に Python とスクリプトのパスを指定します（例: `py -3 ~/.claude/status-line.py`）。Claude Code が Windows でこのコマンドをどのシェルで実行するかによって、`~` の展開や Python の呼び出し方（`py -3` / `python`）が変わります。Windows での動作は未検証です。

WezTerm は `wezterm.lua` だけでなく、同じディレクトリにある Lua モジュールも必要です。既存の `$HOME\.wezterm.lua` など、優先される設定がある場合はそちらも確認してください。

PowerShell で Starship を使う場合は、`$PROFILE` に次の行を追加します。

```powershell
Invoke-Expression (&starship init powershell)
```

Windows Terminal は「設定」から現在の JSON 設定ファイルを開き、`WinTerm/setting.json` を参考に必要な項目を反映してください。リポジトリ側のファイル名は **`setting.json`（単数形）** です。プロファイルや GUID は環境依存なので、既存設定への無条件の上書きは避けてください。

## 各設定の概要

### Neovim

`nvim/init.lua` から基本設定・プラグイン・キーマップを読み込みます。プラグインマネージャは lazy.nvim で、未導入なら初回起動時に取得されます。

- `lua/settings.lua`: エディタ、シェル、クリップボードなどの基本設定。
- `lua/keymaps.lua`: 共通操作と VSCode / 通常起動のキーマップ。
- `lua/plugins.lua` と `lua/plugins/`: プラグイン定義。共通の `common.lua`、通常起動用の `nvim.lua`、VSCode 用の `vscode.lua` に分割。
- `lua/configs/`: 各プラグインの詳細設定。
- `lsp/`: 言語サーバーごとの設定。
- `snippets/`: VSCode 形式のスニペット。

通常起動では Telescope、nvim-tree / Oil、nvim-cmp / LuaSnip、LSP、Git 表示、DAP などを利用します。`utils.is_vscode()` が `vim.g.vscode` を確認し、VSCode Neovim 拡張内での動作を判定します。

LSP 設定は Mason のレジストリを更新し、指定された未導入の言語サーバーと、整形・検査に使うツール（stylua、prettier、selene）を自動インストールします。整形は conform.nvim で行い、Lua は stylua、JavaScript・TypeScript・JSON・YAML・Markdown などは prettier を使います。それ以外のファイルタイプは LSP で整形します。`<space>f` でバッファ全体を整形し、ビジュアルモードでは選択範囲だけを整形します。保存時の自動整形は Go（go.nvim の goimports）だけです。初回起動後は `:Lazy`、`:Mason`、`:checkhealth` で状態を確認してください。

なお、`lua/configs/` にファイルが存在するだけでは有効になりません。実際の読み込み元とプラグイン定義を確認してください。LuaSnip の独自スニペットは、設定ディレクトリ（`stdpath("config")`）の `snippets/` から読み込みます。Java は Neovim では扱わず、jdtls は有効にしていません。

### WezTerm

`wezterm/wezterm.lua` が入口です。表示、ステータス、イベント、キーバインド、マウス操作を別モジュールに分けています。

- 配色は `Firefly Traditional`、背景の透過率は `0.7`。
- Leader は **`Ctrl + \`**。続けて `s` で上下分割、`v` で左右分割、`h/j/k/l` でペイン移動。
- Leader に続けて `o` でワークスペース選択、`r` でワークスペース名の変更。
- Leader に続けて `Ctrl + \` で、`Ctrl + \` をそのままアプリ（Neovim など）へ送信。
- デフォルトのキーバインドを無効にし、`keybinds.lua` で操作を定義。
- ステータスに IME / Leader 状態、ディレクトリ、ホスト、日時、バッテリーを表示。

### tmux

この設定の配置先は **`~/.tmux.conf`** です。再読み込み操作がこのパスを参照するため、`~/.config/tmux/tmux.conf` などに配置する場合は `bind r source-file` の参照先も変更してください。

Prefix は既定の **`Ctrl + b`** です。Prefix に続けて `|` で左右分割、`-` で上下分割、`h/j/k/l` でペイン移動、`H/J/K/L` でサイズ変更、`r` で再読み込みします。

マウス操作と vi 形式のコピー操作を有効にし、OSC 52 によるクリップボード連携を設定しています。`tmux-256color` の terminfo と、利用するターミナル側の対応も必要です。

プラグインは [TPM](https://github.com/tmux-plugins/tpm) で管理し、`tmux-resurrect`（セッションの保存・復元）と `tmux-continuum`（定期的な自動保存）を使用します。`@continuum-restore` を有効にしているため、tmux サーバーの起動時に前回保存したセッションを自動で復元します。

TPM は自動では導入しません。`~/.tmux/plugins/tpm` がない場合はプラグインを読み込まずに起動します（エラーにはなりません）。使用する場合は次の手順で導入してください。

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

clone 後に tmux を起動（起動中なら Prefix + `r` で再読み込み）し、Prefix + `I` でプラグインをインストールします。更新は Prefix + `U` です。

### Claude Code

`claude/status-line.py` は、Claude Code が標準入力に渡す JSON から次の形式の 1 行を出力します。

```text
[モデル名:effort] 📁 ディレクトリ名 | 34% context | 5h 12% used/reset 2026-01-01 12:00, 7d 40% used/reset 2026-01-05 09:00
```

- 標準ライブラリだけを使うため、`jq` などの追加ツールは不要です。OS による処理の分岐もありません。
- 利用上限（`rate_limits`）が渡されない場合は、その部分を省略します。リセット時刻はローカル時刻で表示します。
- 入出力は UTF-8 で扱います。Windows の既定の文字コードが UTF-8 でなくても、絵文字や日本語のディレクトリ名を出力できるようにしています。
- JSON が空・不正な場合もエラーにせず、取得できない項目を省いて出力します。
- `settings.json` は管理対象外です。配置方法は「設定の配置」を参照してください。

## Agent Skills

`agent-skills/<スキル名>/SKILL.md` を正本として管理します。用途に応じて `references/`、`assets/`、`agents/` が付属します。

| スキル | 用途 |
| --- | --- |
| `general` | 日本語での応答などの共通ルール |
| `human-led-development` | 人間が重要な判断を担う開発の支援 |
| `development-learning` | 本人が希望した場合の開発を通じた学習支援 |
| `development-tdd` | TDD を選択した開発の支援 |
| `review-design-artifacts` | 設計・仕様・実装計画のレビュー |
| `code-review` | ソースコード変更のレビュー |
| `merge-readiness` | main への取り込み可否の評価 |
| `release-readiness` | リリース準備・公開可否・依頼された公開操作 |
| `work-retrospective` | 作業の振り返りと、ルール化・スキル化・仕組み化の提案 |

### 配置方法

リポジトリのルートで、まず変更予定を確認します。

```sh
# Linux / macOS
sh scripts/setup-agent-skills.sh --dry-run
sh scripts/setup-agent-skills.sh
```

```powershell
# Windows
.\scripts\setup-agent-skills.ps1 --dry-run
.\scripts\setup-agent-skills.ps1
```

Python スクリプトを直接実行することもできます。

```sh
python3 scripts/setup-agent-skills.py --help
python3 scripts/setup-agent-skills.py --source ./agent-skills --target ~/.agents/skills --dry-run
```

- 既定では各スキルを `~/.agents/skills/<スキル名>` にリンクします。利用するエージェントがこの配置先を参照するかは別途確認してください。
- `SKILL.md` を持つ直下のディレクトリだけが対象です。
- 同じ参照先へのリンクがあれば、そのまま維持します。
- 異なる参照先へのリンクは通常エラーになります。`--force` は、この競合するリンクだけを置き換えます。
- 既存の通常ファイルやディレクトリは、`--force` でも削除・上書きしません。
- `--dry-run` はディレクトリやリンクを作成しません。
- 配置先にしか存在しないスキルの削除や、アプリ設定の配置は行いません。

## 編集・確認

編集方針は [`AGENTS.md`](AGENTS.md) を参照してください。リポジトリ共通の自動テストや CI はありません。

### 基本の確認

Linux / macOS では、リポジトリのルートで次のように確認できます。dry-run の配置先は、実環境を変更しないよう一時ディレクトリにします。

```sh
git diff --check
sh -n scripts/setup-agent-skills.sh
python3 scripts/setup-agent-skills.py --help
sh scripts/setup-agent-skills.sh --dry-run --target "$(mktemp -d)/skills"
```

`mktemp -d` 自体は空の一時ディレクトリを作成しますが、dry-run はその中にリンクやディレクトリを作りません。確認後、作成した空の一時ディレクトリは不要なら削除してください。

Windows の PowerShell では、一時領域の未使用パスを指定して確認できます。

```powershell
$Preview = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
.\scripts\setup-agent-skills.ps1 --dry-run --target (Join-Path $Preview "skills")
```

### 対象別の確認

- **Lua**: 整形設定は `nvim/stylua.toml`、静的解析設定は `nvim/selene.toml` と `wezterm/selene.toml` にあります。変更対象だけを確認してください。
  - 例: `stylua --check --config-path nvim/stylua.toml nvim/init.lua`
  - Selene は対象ディレクトリで実行します。Neovim では `nvim/vim.yml` も使用します。既存設定や外部 API に起因する警告と、変更で生じた問題を区別してください。
  - `sh scripts/check-lua.sh`（Windows は `.\scripts\check-lua.ps1`）で、`nvim/` と `wezterm/` 配下の変更した Lua ファイルについて、構文（`nvim --clean --headless` の `loadfile`。プラグインは読み込みません）、StyLua（`nvim/` のみ）、Selene をまとめて確認できます。
    - 引数なしで未コミットの変更、`--base <rev>` で `<rev>` から HEAD までの変更、パス指定でそのファイルを対象にします。
    - StyLua / Selene は PATH になければ Mason の `bin` から探します。見つからない確認は `SKIPPED` と表示し、`--strict` を付けたときだけ失敗として扱います。
    - 変更していない行への指摘も表示されます。上記のとおり、既存の問題と区別してください。
- **Neovim**: 通常起動と、関連する場合は VSCode Neovim 内で変更した機能を確認してください。必要に応じて `:checkhealth` を使用します。通常起動はプラグイン取得や Mason のインストールを起こす場合があります。
  - 通常起動の前に、プラグイン単体の動作を隔離して確認できます。`nvim --clean --headless -l` で、インストール済みのプラグイン（lazy.nvim の取得先）と `nvim/` だけを `runtimepath` に追加し、確認に関係しない依存（which-key など）はスタブに置き換えます。プラグインの取得・インストールは起きません。未取得のプラグインは、一時ディレクトリに `git clone` して、同じように `runtimepath` に追加すると確認できます。lazy.nvim の取得先には置かないでください。

    ```lua
    -- 例: リポジトリのルートで nvim --clean --headless -l <一時ディレクトリ>/check.lua
    vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/oil.nvim")
    vim.opt.rtp:prepend(vim.fn.getcwd() .. "/nvim")
    package.loaded["which-key"] = { add = function() end }

    require("configs.oil")
    vim.cmd("Oil .")
    vim.wait(1000, function() return vim.bo.filetype == "oil" end)
    print(vim.bo.filetype, vim.api.nvim_eval_statusline(vim.wo.winbar, {}).str)
    ```

    lazy.nvim の遅延読み込み（`keys` / `cmd` / `event`）は、インストール済みの lazy.nvim を `runtimepath` に追加し、対象のプラグインを `dir` で指定して確認します。`root` と `lockfile` は一時ディレクトリに向けます。lazy.nvim は状態を `stdpath("state")` に、キャッシュを `stdpath("cache")` に書き込むため、`XDG_STATE_HOME` と `XDG_CACHE_HOME` も一時ディレクトリにして実行してください。

    ```lua
    -- 例: XDG_STATE_HOME=<一時ディレクトリ>/state XDG_CACHE_HOME=<一時ディレクトリ>/cache nvim --clean --headless -l <一時ディレクトリ>/check.lua
    local data = vim.fn.stdpath("data") .. "/lazy"
    vim.opt.rtp:prepend(data .. "/lazy.nvim")
    require("lazy").setup({
      {
        dir = data .. "/treesj",
        name = "treesj",
        keys = { "<space>m" },
        config = function()
          vim.keymap.set("n", "<space>m", function() print("loaded") end)
        end,
      },
    }, {
      root = "<一時ディレクトリ>/lazy-root",
      lockfile = "<一時ディレクトリ>/lazy-lock.json",
      install = { missing = false },
      checker = { enabled = false },
      change_detection = { enabled = false },
      performance = { rtp = { reset = false } },
    })
    vim.api.nvim_feedkeys(vim.keycode("<space>m"), "mx", false)
    ```

    確認用のスクリプトはリポジトリの外（一時ディレクトリなど）に置いてください。端末を経由したキー入力や表示の見え方は確認できないため、必要に応じて通常起動でも確認してください。
- **WezTerm / tmux**: 設定再読み込み時のエラーと対象操作を確認してください。tmux は Prefix + `r` で再読み込みできます。
- **配置スクリプト**: 実適用のテストも一時ディレクトリで行い、新規リンク、同じリンクへの再実行、異なるリンクの競合、`--force`、通常ファイル / ディレクトリの保護、`SKILL.md` がないディレクトリの扱いを確認してください。Windows の権限エラー（WinError 1314）は、開発者モードまたは適切な権限で対処します。
- **Claude Code のステータスライン**: サンプルの JSON を標準入力に渡して出力を確認してください。`rate_limits` がない入力も確認します。
  - 例: `echo '{"model":{"display_name":"Opus"},"workspace":{"current_dir":"/tmp/x"}}' | python3 claude/status-line.py`
- **JSON / TOML / 文書**: 構文、パス、リンク、コマンド例と実装との整合性を確認してください。文書だけの変更でアプリを起動する必要はありません。

`lazy-lock.json`、`.gitconfig`、`.sdkmanrc`、`.DS_Store`、`old` は `.gitignore` の対象です。ローカルに存在するファイルが、必ずしもリポジトリで管理されているとは限りません。認証情報や個別環境の秘密情報は追加しないでください。

## ライセンス

[MIT License](LICENSE)

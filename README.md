# sysdig-mcp-demo

Claude Code（Anthropic公式CLI）からMCP経由でSysdig Secureのデータを自然言語で照会するデモ環境です。

## アーキテクチャ

```
[Claude Code（ターミナル）]
        ↓ MCP（stdio）
[Sysdig MCP Server（Dockerコンテナ）]
        ↓ REST API
[Sysdig Secure（SaaS）]
```

## 前提条件

- Docker Desktop
- Claude Code（`npm install -g @anthropic-ai/claude-code`）
- Sysdig Secure アカウントとAPIトークン

## セットアップ

```bash
# 1. このリポジトリをクローン
git clone https://github.com/keitahigaki-prog/sysdig-mcp-demo.git
cd sysdig-mcp-demo

# 2. .env を作成してAPIトークンを設定
cp .env.example .env
# .env を編集して SYSDIG_MCP_API_TOKEN と SYSDIG_MCP_API_HOST を入力

# 3. セットアップスクリプトを実行（Docker pull + Claude Code設定を自動化）
./scripts/setup.sh

# 4. Claude Code を再起動
claude
```

## ファイル構成

```
sysdig-mcp-demo/
├── README.md
├── .env.example                      # 環境変数テンプレート（トークンは含まない）
├── .gitignore
├── article/
│   └── sysdig-mcp-claude-code.md    # Qiita記事原稿
├── claude-settings/
│   └── settings.json                # Claude Code MCP設定テンプレート
└── scripts/
    └── setup.sh                     # 自動セットアップスクリプト
```

## 使い方

Claude Code 起動後、以下のような質問をそのまま投げられます：

```
直近24時間のRuntimeセキュリティイベントを重大度別に集計して
```

```
Kubernetesクラスターの状態を確認して、異常なPodがあれば教えて
```

```
過去1週間で最もアラートが多かったNamespaceとワークロードのトップ5を出して
```

## 参考リンク

- [Sysdig MCP Server GitHub](https://github.com/sysdiglabs/sysdig-mcp-server)
- [Sysdig MCP Server 公式ドキュメント](https://docs.sysdig.com/en/sysdig-secure/integrations/sysdig-mcp-server/)
- [Claude Code](https://claude.ai/code)

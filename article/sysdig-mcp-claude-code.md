# SysdigのデータをClaude Code（CLI）からMCP経由で直接照会する

## はじめに

Sysdigには優れたダッシュボードがありますが、「特定の条件でイベントをフィルタして集計したい」「複数のリソースを横断的に分析したい」といったアドホックな調査は、UIだけでは限界があります。

本記事では、**Sysdig MCP Server**をDockerで起動し、**Claude Code（Anthropic公式CLI）** から直接Sysdigのデータを自然言語で照会できる環境を構築します。

デモのゴールは3つです：

- SysdigのデータをAI経由で自由に引き出せる
- 標準UIではできない横断分析ができる
- 将来的にカスタムダッシュボード化できる基盤を作る

---

## アーキテクチャ

```
[Claude Code（ターミナル）]
        ↓ MCP（stdio）
[Sysdig MCP Server（Dockerコンテナ）]
        ↓ REST API
[Sysdig Secure（SaaS）]
```

MCPはModel Context Protocolの略で、AIモデルが外部ツールを呼び出すための標準規格です。Claude CodeはMCPクライアントとして動作し、Sysdig MCP ServerがSysdig APIのラッパーとして機能します。

---

## 前提条件

| 項目 | 内容 |
|------|------|
| OS | macOS（本記事はmacOS前提） |
| Docker | Docker Desktop インストール済み |
| Claude Code | `npm install -g @anthropic-ai/claude-code` でインストール済み |
| Sysdig | Sysdig Secure のアカウントとAPIトークン |

---

## 手順

### 1. Sysdig APIトークンの取得

Sysdig Secure にログインし、以下のパスでAPIトークンを取得します。

```
Settings > Sysdig Secure API > APIトークンをコピー
```

また、自分の環境のエンドポイントを確認しておきます。

| リージョン | エンドポイント |
|-----------|--------------|
| US West（us2） | `https://us2.app.sysdig.com` |
| Japan（jp1） | `https://app.jp1.sysdig.com` |
| US East | `https://app.sysdig.com` |

### 2. Docker DesktopでDockerデーモンを起動

Docker Desktopが起動していることを確認します。

```bash
docker ps
```

`CONTAINER ID` のヘッダーが表示されればOKです。

### 3. Sysdig MCP Server イメージをpull

公式イメージは **Docker Hub ではなく GitHub Container Registry（ghcr.io）** にあります。

```bash
docker pull ghcr.io/sysdiglabs/sysdig-mcp-server:latest
```

> **注意**: `sysdiglabs/sysdig-mcp-server`（Docker Hub）は存在しません。`ghcr.io/` プレフィックスが必要です。

### 4. Claude Code のMCP設定を追加

`~/.claude/settings.json` にSysdig MCP Serverの設定を追加します。

```bash
cat ~/.claude/settings.json
```

以下の内容で上書きします（既存の設定がある場合は `mcpServers` キーをマージしてください）：

```json
{
  "mcpServers": {
    "sysdig": {
      "command": "docker",
      "args": [
        "run", "--rm", "-i",
        "-e", "SYSDIG_MCP_API_HOST=https://us2.app.sysdig.com",
        "-e", "SYSDIG_MCP_API_SECURE_TOKEN=<YOUR_API_TOKEN>",
        "-e", "SYSDIG_MCP_TRANSPORT=stdio",
        "ghcr.io/sysdiglabs/sysdig-mcp-server:latest"
      ]
    }
  }
}
```

| 環境変数 | 説明 |
|---------|------|
| `SYSDIG_MCP_API_HOST` | 自分のSysdig SaaSエンドポイント |
| `SYSDIG_MCP_API_SECURE_TOKEN` | 手順1で取得したAPIトークン |
| `SYSDIG_MCP_TRANSPORT` | `stdio`（Claude Code CLIとの接続方式） |

### 5. Claude Code を再起動

設定を反映させるため、Claude Code を再起動します。

```bash
# 現在のセッションを終了して再起動
exit
claude
```

起動時のログに以下が表示されれば接続成功です：

```
MCP sysdig: connected
```

---

## 使ってみる

接続できたら、自然言語でそのまま質問できます。

**セキュリティイベントの照会**
```
直近24時間のRuntimeセキュリティイベントを重大度別に集計して
```

**Kubernetesリソースの確認**
```
Kubernetesクラスターの状態を確認して、異常なPodがあれば教えて
```

**横断分析**
```
過去1週間で最もアラートが多かったNamespaceとワークロードのトップ5を出して
```

```
CriticalとHighのイベントのみ絞り込んで、プロセスツリーも含めて詳細を教えて
```

標準UIのフィルタ操作では難しい横断的な集計や、複数条件の組み合わせを自然言語で指定できるのが最大のメリットです。

---

## 利用可能なツール

Sysdig MCP Serverが提供する主なツールカテゴリは以下のとおりです（APIトークンの権限に応じて動的にフィルタされます）：

| カテゴリ | 内容 |
|---------|------|
| セキュリティイベント | Runtimeポリシーイベントの取得・詳細確認・プロセスツリー |
| Kubernetes監視 | クラスター・ノード・ワークロードの探索、CPUやメモリメトリクス |
| SysQLクエリ | カスタムクエリの実行、自然言語→SysQL変換 |

---

## まとめ

| ステップ | 作業内容 |
|---------|---------|
| 1 | Sysdig APIトークン取得 |
| 2 | Docker Desktop起動確認 |
| 3 | `ghcr.io/sysdiglabs/sysdig-mcp-server:latest` をpull |
| 4 | `~/.claude/settings.json` にMCP設定を追加 |
| 5 | Claude Code再起動 |

30分もかからずに、Sysdig Secure のデータを自然言語で自由に照会できる環境が完成します。次のステップとして、SysQLを活用したカスタムダッシュボードや、複数のMCPサーバーを組み合わせた自動レポート生成なども検討できます。

---

## 参考リンク

- [Sysdig MCP Server GitHub](https://github.com/sysdiglabs/sysdig-mcp-server)
- [Sysdig MCP Server 公式ドキュメント](https://docs.sysdig.com/en/sysdig-secure/integrations/sysdig-mcp-server/)
- [Model Context Protocol (MCP)](https://modelcontextprotocol.io/)
- [Claude Code](https://claude.ai/code)

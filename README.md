# 🚀 AWS Serverless Todo App

完全なサーバーレス・アーキテクチャで構築された Todo 管理アプリケーション

**Live Demo**: https://dbnw32m59xofj.cloudfront.net

## 📋 概要

このプロジェクトは、AWS のサーバーレスサービスを活用した、モダンな Todo 管理アプリケーションです。
インフラは Terraform で管理され、フロントエンドは React で構築されています。

## 🏗️ アーキテクチャ
![AWS Architecture](./images/aws-architecture.png)


## 🧪 API エンドポイント

**Base URL**: `https://5vp7442wti.execute-api.ap-northeast-1.amazonaws.com/prod`

| メソッド | パス | 説明 |
|---------|------|------|
| GET | `/todos` | Todo 一覧を取得 |
| POST | `/todos` | 新しい Todo を作成 |
| PUT | `/todos/{id}` | Todo を更新 |
| DELETE | `/todos/{id}` | Todo を削除 |

### リクエスト例

```bash
# Todo 一覧を取得
curl https://5vp7442wti.execute-api.ap-northeast-1.amazonaws.com/prod/todos

# 新しい Todo を作成
curl -X POST https://5vp7442wti.execute-api.ap-northeast-1.amazonaws.com/prod/todos \
  -H "Content-Type: application/json" \
  -d '{"title":"Buy groceries"}'

# Todo を更新
curl -X PUT https://5vp7442wti.execute-api.ap-northeast-1.amazonaws.com/prod/todos/{id} \
  -H "Content-Type: application/json" \
  -d '{"completed":true}'

# Todo を削除
curl -X DELETE https://5vp7442wti.execute-api.ap-northeast-1.amazonaws.com/prod/todos/{id}
```

## 🎓 学んだこと

- AWS サーバーレスアーキテクチャの設計
- Infrastructure as Code (Terraform)
- REST API の設計と実装
- React での状態管理（useState, useEffect）
- CORS の設定
- CloudFront + S3 での静的サイトホスティング

## 📝 ライセンス

MIT License

## 👤 作成者

**tommy20191201-glitch**

- GitHub: [@tommy20191201-glitch](https://github.com/tommy20191201-glitch)

## 🙏 謝辞

このプロジェクトは、AWS のサーバーレス技術を学ぶために作成されました。

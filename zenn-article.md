---
title: "【AWS初心者】4週間でサーバーレス Todo アプリを作った全記録"
emoji: "🚀"
type: "tech"
topics: ["aws", "terraform", "lambda", "react", "初心者"]
published: true
---

# はじめに

AWS 初心者の私が、4週間でサーバーレス Todo アプリを作成した経験を共有します。

## 完成したアプリ

- **Live Demo**: https://dbnw32m59xofj.cloudfront.net
- **GitHub**: https://github.com/tommy20191201-glitch/aws-serverless-portfolio

# 📊 アーキテクチャ

React (CloudFront + S3) → API Gateway → Lambda × 4 → DynamoDB

# 🛠️ 使用技術

- React, AWS Lambda (Python 3.11), API Gateway, DynamoDB
- Terraform, S3, CloudFront

# 💡 実装の流れ

## Phase 1: 環境構築
IAM 権限エラーを解決してスタート

## Phase 2: バックエンド実装
Lambda 関数 4つ + API Gateway + CORS 対応

## Phase 3: フロントエンド実装
React で Todo UI を作成

## Phase 4: デプロイ
S3 + CloudFront で本番公開

# 💰 コスト: 月額 ¥0-100

# 🎓 学んだこと

- Infrastructure as Code の重要性
- サーバーレスアーキテクチャの設計
- CORS の理解

# 参考リンク

- GitHub: https://github.com/tommy20191201-glitch/aws-serverless-portfolio
- Live Demo: https://dbnw32m59xofj.cloudfront.net

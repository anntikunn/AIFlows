# Dockerfile for running Codex CLI in an isolated container
# ----------------------------------------------------------
# ベースイメージは軽量な Debian 系の Python イメージを使用します。
FROM python:3.12-slim

# 必要なシステムパッケージをインストール（git, Node.js, npm）
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        git \
        nodejs \
        npm && \
    rm -rf /var/lib/apt/lists/*

# Codex CLI のバージョンを指定し、公式 npm パッケージを固定バージョンでインストールします。
ARG CODEX_VERSION=0.180.0
RUN npm install --global --ignore-scripts --no-audit --no-fund --registry=https://registry.npmjs.org/ "@openai/codex@${CODEX_VERSION}" \
    && npm cache clean --force

# 作業ディレクトリを /app に設定（ホスト側のプロジェクトフォルダをここにマウントします）
RUN useradd --create-home --shell /bin/bash codex \
    && mkdir -p /app && chown codex:codex /app
WORKDIR /app
USER codex

# デフォルトは対話シェル。必要に応じてエントリポイントを変更してください。
ENTRYPOINT ["/bin/bash"]

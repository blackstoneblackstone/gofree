# 贡献指南 · Contributing to gofree

欢迎为 `gofree`（macOS 原生菜单栏应用）及官方网站 **[gofree.blackstones.xyz](https://gofree.blackstones.xyz)** 提交 Issue 与 Pull Request！

## 仓库目录与开发验证

### 1. macOS 原生应用（`Sources/`）
- 编译与本地签名：
  ```bash
  ./tools/build.sh
  ```
- 运行隔离环境内置自检（228 项校验，确保提交前全部通过）：
  ```bash
  GOFREE_STORAGE_DIR=/tmp/gofree-selftest GOFREE_DEFAULTS_SUITE=com.yondu.gofree.selftest \
    ./build/Build/Products/Release/gofree.app/Contents/MacOS/gofree --selftest
  ```
- 若新增或删除 Swift 源文件，请确认 `project.yml` / `gofree.xcodeproj/project.pbxproj` 已同步更新。

### 2. 官网落地页（`website/`）
- 本地开发与构建：
  ```bash
  cd website
  npm install
  npm run dev
  npm run build
  ```
- 部署到 Google Cloud Run 与 Cloudflare Worker 代理：
  - Cloud Run 构建脚本：`./website/deploy.sh`
  - Cloudflare Worker 自定义域名配置：`website/cf-proxy/`

## 提交规范
- 保持清晰的 commit message（如 `feat: ...`、`fix: ...`、`docs: ...`）。
- 避免将本地构建产物、缓存（`build/`、`website/node_modules/`、`website/dist/`、`website/cf-proxy/.wrangler/`）或私密密钥提交到仓库。

---

## 贡献者 · Contributors

- **[@blackstoneblackstone](https://github.com/blackstoneblackstone)** — 项目发起者与核心维护者
- **[Google Antigravity](https://github.com/google-antigravity)** — AI 协同工程开发、Stitch / Obsidian 官网设计与云端部署贡献者

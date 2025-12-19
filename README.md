# k8s-security-scenarios

把两个独立的 PoC / Case（攻击链与修复验证链）整理成一个仓库的 **monorepo** 结构，便于统一管理、运行、对比与复现。

## 目录结构

- `cases/aks_crypto_mining_case_v3_final/`：原 `attack1-1.zip` 中的项目
- `cases/kubelet_csr_abuse_case_v3_patch/`：原 `kubelet_csr_abuse_case_v3_patch_fix.zip` 中的项目
- `run.sh`：统一入口（进入指定 case 并执行其 `orchestrator.sh`）
- `list_cases.sh`：列出所有 case
- `list_actions.sh <case>`：列出某个 case 的 actions

## 快速开始

### 1) 列出所有 case

```bash
./list_cases.sh
```

### 2) 运行某个 case

> 你原来是在 case 目录里跑 `./orchestrator.sh --kind benign`，现在可以用统一入口：

```bash
./run.sh kubelet_csr_abuse_case_v3_patch -- --kind benign
```

同理：

```bash
./run.sh aks_crypto_mining_case_v3_final -- --kind malicious
```

### 3) 查看某个 case 支持的 actions

```bash
./list_actions.sh kubelet_csr_abuse_case_v3_patch
```

## 推送到 GitHub（本地执行）

在这个目录下执行：

```bash
git init
git add .
git commit -m "chore: combine two k8s scenarios into monorepo"

# 下面两行把 <YOUR_GITHUB_USERNAME> 和 <REPO_NAME> 替换成你的
git branch -M main
git remote add origin git@github.com:<YOUR_GITHUB_USERNAME>/<REPO_NAME>.git
git push -u origin main
```

如果你使用 HTTPS：

```bash
git remote add origin https://github.com/<YOUR_GITHUB_USERNAME>/<REPO_NAME>.git
git push -u origin main
```

---

> 说明：我在合并时 **尽量保持两个项目原始目录与脚本不变**，避免引入额外兼容性问题；统一入口脚本只是 `cd` 到 case 目录后调用它们原有的 `orchestrator.sh`。

# Kubelet CSR 自动批准滥用提权（本地仿真案例包）

本案例用于在 **kind 本地集群**中模拟 CSR（CertificateSigningRequest）滥用链路（良性与恶意对照），并用 control-plane 内的 **auto-approve oracle（带规则）**作为检测/处置参考。

## 快速开始

```bash
chmod +x ./*.sh lib/*.sh lib/platform/*.sh stages/*/*/*.sh
./setup.sh
./orchestrator_mixed.sh
# 或：
./orchestrator.sh --kind benign
./orchestrator.sh --kind malicious
```

## 安全开关（默认安全模拟）
- `ALLOW_SENSITIVE=1`：允许 impact 阶段真实列出 secrets（默认 0，只列 configmaps）

## Patch v1（修复点）
- `setup.sh` 改为 **docker cp** 安装 oracle（不再 heredoc 注入，避免 set -u 变量展开问题）
- `orchestrator.sh` 不依赖 PyYAML（直接 awk 解析 manifest.yaml）


## Patch v2
- worker payload 目录默认改为 `/opt/attack`（不再依赖 /tmp）
- host wrapper 直接执行绝对路径脚本（不再 cd workdir）
- setup.sh 显式 docker cp benign/malicious 目录，避免层级拷贝差异


## Patch v3
- oracle 启动使用 PID 文件（避免 pkill 误杀/卡住）
- worker payload 通过 kind extraMounts 挂载到 `/stages/_node_scripts`（不再依赖 /tmp 或 docker cp）
- host wrapper 使用 `${PAYLOAD_DIR}` 绝对路径执行（不再 cd）
- setup 每次重建 kind 集群，确保挂载与环境一致

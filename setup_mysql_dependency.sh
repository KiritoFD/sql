#!/usr/bin/env bash
set -euo pipefail

# 用途：在 Ubuntu/Debian 环境安装 MySQL 8.x 依赖（实验三）
# 默认安装 client + server；若 server 在容器环境 postinst 失败，则自动回退到仅 client。
# 执行：bash setup_mysql_dependency.sh

log() { echo "[INFO] $*"; }
warn() { echo "[WARN] $*"; }
ok() { echo "[OK] $*"; }

SOCKET_PATH="/run/mysqld/mysqld.sock"

if command -v mysql >/dev/null 2>&1; then
  ok "mysql 已安装：$(mysql --version)"
else
  log "更新 apt 索引..."
  apt-get update

  log "安装 MySQL client..."
  DEBIAN_FRONTEND=noninteractive apt-get install -y mysql-client
fi

# 尝试安装 server（用于本地完整跑实验）
if dpkg -s mysql-server >/dev/null 2>&1; then
  ok "mysql-server 已安装"
else
  log "尝试安装 MySQL server..."
  set +e
  DEBIAN_FRONTEND=noninteractive apt-get install -y mysql-server
  install_rc=$?
  set -e

  if [[ $install_rc -ne 0 ]]; then
    warn "mysql-server 安装/配置失败（常见于受限容器的 postinst 阶段）。"
    warn "将继续保留可用的 mysql client，你仍可连接外部 MySQL 完成实验。"

    # 尝试修复半安装状态，避免后续 apt 命令被锁死
    set +e
    DEBIAN_FRONTEND=noninteractive dpkg --configure -a
    set -e
  fi
fi

# 验证 client
if command -v mysql >/dev/null 2>&1; then
  ok "客户端可用：$(mysql --version)"
else
  echo "[ERROR] mysql 客户端安装失败" >&2
  exit 1
fi

# 尝试启动 server（若已正确安装）
if dpkg -s mysql-server >/dev/null 2>&1; then
  started=0

  # 容器里常见“有 systemctl 命令但 PID 1 不是 systemd”的情况
  if command -v systemctl >/dev/null 2>&1 && [[ "$(ps -p 1 -o comm=)" == "systemd" ]]; then
    set +e
    systemctl enable --now mysql
    systemctl_rc=$?
    set -e
    [[ $systemctl_rc -eq 0 ]] && started=1
  else
    set +e
    service mysql start
    service_rc=$?
    set -e
    [[ $service_rc -eq 0 ]] && started=1
  fi

  # service/systemctl 失败时，在容器内尝试直接拉起 mysqld
  if [[ $started -eq 0 ]]; then
    warn "常规方式启动失败，尝试容器兼容启动（runuser + mysqld --daemonize）..."
    mkdir -p /run/mysqld
    chown mysql:mysql /run/mysqld

    set +e
    runuser -u mysql -- /usr/sbin/mysqld \
      --datadir=/var/lib/mysql \
      --socket="${SOCKET_PATH}" \
      --pid-file=/run/mysqld/mysqld.pid \
      --daemonize
    fallback_rc=$?
    set -e

    [[ $fallback_rc -eq 0 ]] && started=1
  fi

  # 最终健康检查
  if [[ $started -eq 1 ]] && mysqladmin --socket="${SOCKET_PATH}" -uroot ping >/dev/null 2>&1; then
    ok "MySQL 服务可用（socket: ${SOCKET_PATH}）。"
  else
    warn "检测到 mysql-server 已安装，但服务启动失败。可手动排查：/var/log/mysql/error.log"
  fi
fi

cat <<'EOF'

[下一步建议]
1) 本地服务可用时执行：mysql -u root --socket=/run/mysqld/mysqld.sock
2) 运行实验脚本：mysql -u root --socket=/run/mysqld/mysqld.sock -p < lab3_library.sql
3) 若仅安装了 client：连接远端库执行同一脚本并截图

EOF

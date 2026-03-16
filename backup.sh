#!/bin/bash
# ClawBackup - Daily backup script for OpenClaw configuration
# Description: Backup OpenClaw configuration to GitHub repository

set -euo pipefail

# Configuration
BACKUP_DIR="$HOME/.openclaw/clawbackup"
CLAW_DIR="$HOME/.openclaw"
LOG_DIR="$BACKUP_DIR/logs"
LOG_FILE="$LOG_DIR/backup-$(date +%Y%m%d-%H%M%S).log"

# Create log directory
mkdir -p "$LOG_DIR"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

# Function to send notification to Feishu via OpenClaw
send_feishu() {
    local status="$1"
    local message="$2"
    
    # Create notification message
    local full_message="🗜️ **ClawBackup 每日备份通知**\n状态: $status\n时间: $(date '+%Y-%m-%d %H:%M:%S')\n\n$message"
    
    # Use openclaw to send message if available
    if command -v openclaw &> /dev/null; then
        echo "$full_message" | openclaw message send --channel feishu --target "ou_9e21389a5f1d6620912ba5d2cc4b1156" --message "$full_message" 2>/dev/null || true
    fi
}

log "=== Starting ClawBackup ==="

# Check if git is available
if ! command -v git &> /dev/null; then
    log "ERROR: git not found"
    send_feishu "❌ 失败" "错误: git 命令未找到\n\n**日志文件:** $LOG_FILE"
    exit 1
fi

# Check if we're in a git repo
cd "$BACKUP_DIR"
if ! git rev-parse --is-inside-work-tree &> /dev/null; then
    log "ERROR: Not a git repository"
    send_feishu "❌ 失败" "错误: $BACKUP_DIR 不是一个Git仓库\n\n**日志文件:** $LOG_FILE"
    exit 1
fi

# Pull latest changes
log "Pulling latest changes from remote..."
git pull origin main || {
    log "WARNING: git pull failed, proceeding anyway"
}

# Copy configuration files
log "Copying configuration files from $CLAW_DIR..."

# Backup root config files
BACKUP_FILES=(
    "config.json"
    "openclaw.json"
)

for file in "${BACKUP_FILES[@]}"; do
    src="$CLAW_DIR/$file"
    dst="$BACKUP_DIR/backup/$file"
    if [ -f "$src" ]; then
        mkdir -p "$(dirname "$dst")"
        cp "$src" "$dst"
        log "Copied: $file"
    else
        log "Warning: $src not found, skipping"
    fi
done

# Backup all directories starting with "workspace" (main workspace + all agent workspaces)
for workspace_dir in "$CLAW_DIR"/workspace*; do
    if [ ! -d "$workspace_dir" ]; then
        continue
    fi
    dir_name=$(basename "$workspace_dir")
    dst_dir="$BACKUP_DIR/backup/$dir_name"
    mkdir -p "$dst_dir"
    # Copy entire directory
    cp -r "$workspace_dir"/* "$dst_dir"/ 2>/dev/null || true
    log "Copied workspace directory: $dir_name"
done

# Check git status
log "Checking git status..."
git status >> "$LOG_FILE" 2>&1

# Check if there are changes
if git diff --quiet && git diff --cached --quiet; then
    log "No changes detected since last backup"
    send_feishu "✅ 成功 (无变更)" "每日备份完成，没有检测到配置变更。\n\n**仓库地址:** https://github.com/guowei830919-cyber/ClawBackup\n**日志文件:** $LOG_FILE"
    exit 0
fi

# Commit and push
DATE=$(date '+%Y-%m-%d %H:%M:%S')
log "Committing changes..."
git add .
git commit -m "Daily backup: $DATE" >> "$LOG_FILE" 2>&1

log "Pushing to GitHub..."
git push origin main >> "$LOG_FILE" 2>&1

if [ $? -eq 0 ]; then
    log "Backup completed successfully!"
    send_feishu "✅ 成功" "每日备份已完成，所有配置已成功推送到 GitHub 仓库。\n\n**仓库地址:** https://github.com/guowei830919-cyber/ClawBackup\n**提交信息:** Daily backup: $DATE\n**日志文件:** $LOG_FILE"
    exit 0
else
    log "ERROR: git push failed"
    send_feishu "❌ 失败" "git push 到 GitHub 失败，请检查日志查看详细错误信息。\n\n**日志文件:** $LOG_FILE"
    exit 1
fi

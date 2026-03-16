# OpenClawBackup Skill

Automated daily backup of OpenClaw configuration to GitHub with Feishu notifications.

## Description

This skill sets up automatic daily backup of all OpenClaw configuration (all workspace directories, main config, skills, memory, etc.) to a GitHub repository, and sends notification to Feishu after backup completes.

## Features

- ✅ Automatically backs up **all** `workspace*` directories in `~/.openclaw/`
- ✅ Includes main configuration files (`config.json`, `openclaw.json`)
- ✅ Backups up all skills, memory files, agent configurations
- ✅ Daily scheduled backup via OpenClaw cron
- ✅ Sends backup status notification to Feishu
- ✅ Works with SSH authentication to GitHub

## Usage

### Setup

1. Create an empty repository on GitHub named `ClawBackup`
2. Run the setup:
```bash
openclaw backup setup <your-github-repo-url>
```
3. The skill will:
   - Initialize the local repository
   - Copy all your configuration
   - Push to GitHub
   - Set up daily cron job at 4:00 (Beijing time)

### Manual Backup

```bash
openclaw backup run
```

### Check Backup Status

```bash
openclaw backup status
```

## Files

- `SKILL.md` - This documentation
- `backup.sh` - The backup script template
- `OpenClawBackup.js` - Skill entry point (optional)

## Author

Created via OpenClaw assistant

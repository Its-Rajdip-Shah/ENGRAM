# ENGRAM

ENGRAM connects ChatGPT to an Obsidian vault hosted on a Mac. ChatGPT reaches MCPProxy through an authenticated ngrok HTTPS endpoint. MCPProxy forwards the tools allowed by its ENGRAM profile to Obsidian’s Local REST API with MCP plugin.

**Request path:** ChatGPT → ngrok → MCPProxy → Obsidian

The Mac hosts the vault and runs the connection. Obsidian and MCPProxy listen on loopback. The host needs to be awake, online, and signed in for this setup to serve requests.

## Get started

| What you need to do | Where to start |
| --- | --- |
| Set up or migrate to a new Mac | [Set up on a new Mac](SETUP.md#set-up-on-a-new-mac) |
| Get ENGRAM working after a restart or shutdown | [Resume after restart or shutdown](SETUP.md#resume-after-restart-or-shutdown) |
| Diagnose a failed connection | [Troubleshoot a broken connection](SETUP.md#troubleshoot-a-broken-connection) |
| Back up or recover an existing installation | [Backup and recovery](SETUP.md#backup-and-recovery) |

## Repository contents

| Path | Purpose |
| --- | --- |
| [`.codex-plugin/plugin.json`](.codex-plugin/plugin.json) and [`.app.json`](.app.json) | ENGRAM plugin manifest and linked app reference |
| [`engram-infrastructure/`](engram-infrastructure/) | Version checks, configuration templates, local health check, and backup and restore scripts |
| [`engram-infrastructure/versions.lock`](engram-infrastructure/versions.lock) | Reference versions for the Apple Silicon setup |

The setup scripts check installed versions and stage templates for review. Install the dependencies and activate credentials on the host. Keep the vault, live configuration, endpoint hostname, and credential-bearing backups outside Git.

Setup is complete when ENGRAM can list the vault root from ChatGPT and the same check passes after restarting and signing back in.

# ENGRAM infrastructure

Recovery kit for the Apple Silicon Mac running ENGRAM. ChatGPT authenticates to MCPProxy through the existing ngrok HTTPS endpoint. MCPProxy binds to `127.0.0.1:8080` and calls Obsidian's Local REST API with MCP at `http://127.0.0.1:27123/mcp/`.

Git tracks scripts, template files and reference versions. Keep the vault, real hostnames, live configuration, keys, tokens, OAuth state and snapshots on private storage outside Git. The scripts stage files for review. Activation and credential entry happen locally.

## Rebuild on a Mac

1. Open the vault from your existing vault recovery copy. Install or enable **Local REST API with MCP** in Obsidian and verify the endpoint and port match the reference above. Keep the plugin listener on loopback. Retrieve its API key from Obsidian settings.
2. Install MCPProxy and ngrok from the official sources below. Run `./setup.sh` to compare installed versions with `versions.lock`. The script reports differences and leaves your installed software in place.
3. Run `./configure.sh "$HOME/engram-config-stage"`. In MCPProxy's local UI, create or review the `obsidian` upstream using the staged JSON as a reference. Substitute the Obsidian API key locally. Verify the upstream connects and review the tools before approving the server. Keep the existing ENGRAM OAuth profile and its tool permissions. On a fresh MCPProxy installation rebuild the profile from your existing setup records or configure its permissions deliberately. Verify the OpenAI OAuth integration before starting the tunnel.
4. Authenticate the ngrok agent locally and run `ngrok config check` to find its active config. Edit the staged LaunchAgent plist with the absolute binary path from `command -v ngrok`, the active ngrok config path and the existing HTTPS origin from your ngrok account. XML-escape values if they contain XML special characters. Validate with `plutil -lint`. If the existing Mac is using this endpoint, take its ngrok agent offline before cutover. Use one LaunchAgent for this endpoint. For a fresh install, copy the reviewed plist to `~/Library/LaunchAgents/local.engram.ngrok.plist` and load it with `launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/local.engram.ngrok.plist"`. Preserve an existing working LaunchAgent if recovering in place.
5. Confirm Obsidian and MCPProxy are in macOS Login Items. Run `./healthcheck.sh`, then verify a read-only `obsidian:vault_list` call with `path: ""` from ENGRAM in ChatGPT. If OAuth prompts again, reconnect there. Repeat the check after a logout/login or reboot.

## Snapshot and recover

Pick a destination on encrypted storage outside Git and synced folders. The four input paths below must identify the live config files. MCPProxy defaults to `~/.mcpproxy/mcp_config.json`. Use `ngrok config check` for ngrok and inspect your actual LaunchAgent label and Obsidian plugin data in your existing install.

```bash
./backup.sh /absolute/private/backup-2026-12-10 \
  /absolute/path/to/mcp_config.json \
  /absolute/path/to/ngrok.yml \
  /absolute/path/to/existing-ngrok-agent.plist \
  /absolute/path/to/obsidian-local-rest-api/data.json

./restore.sh /absolute/private/backup-2026-12-10 /absolute/private/recovery-stage
```

Snapshots contain credentials. The scripts restrict file permissions and check SHA-256 checksums. Use encrypted storage for confidentiality and keep the snapshot under your control. After staging a recovery, stop the affected services, keep copies of the previous configuration and review the recovered files for machine-specific paths. Apply files to each application's actual config location and restart in order from Obsidian to MCPProxy to ngrok. Run the health check and read-only ChatGPT test before retiring the previous config.

Keep a separate vault backup. These scripts capture four configuration files. Proxy databases, OS Keychain items, external secret files and ChatGPT's OAuth connection require separate recovery or reauthorization. Preserve a private record of your working ENGRAM OAuth and tool-profile settings.

## Official references

- [MCPProxy releases and installers](https://github.com/smart-mcp-proxy/mcpproxy-go/releases)
- [MCPProxy upstream configuration](https://docs.mcpproxy.app/configuration/upstream-servers/)
- [ngrok agent authentication](https://ngrok.com/docs/gateway/agent/authtokens)
- [Obsidian Local REST API with MCP](https://community.obsidian.md/plugins/obsidian-local-rest-api)

# ENGRAM setup and troubleshooting

This guide covers the Apple Silicon Mac reference setup. Run the commands on the Mac that hosts the vault. The service names, ports, and LaunchAgent label below match the [checked-in templates](engram-infrastructure/config/). Use your actual values if an existing installation differs.

- [Set up on a new Mac](#set-up-on-a-new-mac)
- [Resume after restart or shutdown](#resume-after-restart-or-shutdown)
- [Troubleshoot a broken connection](#troubleshoot-a-broken-connection)
- [Back up and recover](#backup-and-recovery)

## Set up on a new Mac

### 1. Install the dependencies and open the vault

1. Install [Obsidian](https://obsidian.md/download), [MCPProxy](https://github.com/smart-mcp-proxy/mcpproxy-go/releases), and [ngrok](https://ngrok.com/download). Install Git if it is missing.
2. Transfer or sync the vault and open it in Obsidian. Enable [Local REST API with MCP](https://community.obsidian.md/plugins/obsidian-local-rest-api). In the plugin settings, verify the loopback MCP endpoint is `http://127.0.0.1:27123/mcp/` and retrieve the Obsidian API key locally.
3. Clone the repository and prepare the templates.

```bash
git clone https://github.com/Its-Rajdip-Shah/ENGRAM.git "$HOME/ENGRAM"
cd "$HOME/ENGRAM/engram-infrastructure"
./setup.sh
./configure.sh "$HOME/engram-config-stage"
```

`setup.sh` checks the MCPProxy and ngrok versions against [`versions.lock`](engram-infrastructure/versions.lock). A nonzero exit means a binary is missing, the version could not be read, or it differs from the reference. Check the Obsidian plugin version in Obsidian. `configure.sh` needs a fresh destination and writes an upstream JSON example and a LaunchAgent plist. If you already staged the files, reuse them or choose a new directory.

If the old Mac is still available, you can use a [private configuration snapshot](#backup-and-recovery) as a starting point. Review machine-specific paths and authentication settings on the new Mac before applying anything.

### 2. Configure MCPProxy locally

1. Open MCPProxy and confirm `mcpproxy status` shows it running on `127.0.0.1:8080`.
2. In the local MCPProxy UI, add or review the `obsidian` upstream. Use the staged `obsidian-upstream.json` as a reference for the URL, Streamable HTTP transport, and `Authorization` header. Replace the placeholder with the current Obsidian API key locally. Confirm the upstream is connected and review the tools before approving it.
3. Restore the existing ENGRAM OAuth client and profile if available. For a fresh configuration, follow MCPProxy’s [remote sign-in documentation](https://docs.mcpproxy.app/features/remote-oauth/) for the installed version. Set the public origin to your ngrok HTTPS origin, enable authentication, and attach the ChatGPT client to the intended profile. Give the profile only the tools you plan to use. Vault-root listing is enough for the first test. Copy the full connector URL from MCPProxy or your existing app configuration.
4. Run the local checks before starting the tunnel.

```bash
cd "$HOME/ENGRAM/engram-infrastructure"
./healthcheck.sh
```

Read the upstream list and confirm `obsidian` is connected. The script checks the local components and prints the upstream status for review.

### 3. Set up ngrok and login startup

1. [Authenticate the ngrok agent](https://ngrok.com/docs/gateway/agent/authtokens) locally. Run `command -v ngrok` for its executable path and `ngrok config check` for the active config path.
2. In `$HOME/engram-config-stage/local.engram.ngrok.plist`, replace `ABSOLUTE_NGROK_BINARY`, `ABSOLUTE_NGROK_CONFIG`, and `HTTPS_NGROK_ORIGIN` with your values. Use absolute paths and XML-escape edited values where needed. The template forwards to MCPProxy at `127.0.0.1:8080`.
3. For a cutover, stop the old Mac’s agent before taking over its endpoint. On the new Mac, reuse a working agent if one already owns that endpoint. For a fresh LaunchAgent install, run the following after validating the staged settings.

```bash
stage_plist="$HOME/engram-config-stage/local.engram.ngrok.plist"
agent_plist="$HOME/Library/LaunchAgents/local.engram.ngrok.plist"

plutil -lint "$stage_plist" &&
mkdir -p "$HOME/Library/LaunchAgents" &&
test ! -e "$agent_plist" &&
cp "$stage_plist" "$agent_plist" &&
launchctl bootstrap "gui/$(id -u)" "$agent_plist"
```

4. In **System Settings → General → Login Items & Extensions**, confirm Obsidian and MCPProxy are configured to start when you sign in. Use each app’s installer-managed startup entry where applicable. The ngrok LaunchAgent handles startup for ngrok. [Apple login items guide](https://support.apple.com/guide/mac-help/open-items-automatically-when-you-log-in-mh15189/mac)
5. Check that the expected endpoint is online in the ngrok dashboard. Follow MCPProxy’s [remote OAuth setup check](https://docs.mcpproxy.app/features/remote-oauth/) before connecting ChatGPT. Then open a ChatGPT conversation where your ENGRAM app is available. Reconnect OAuth if prompted, using the configured connector URL and the sign-in flow for your client.

### 4. Verify from ChatGPT

Select ENGRAM and ask:

> Use ENGRAM’s Obsidian vault-list tool to list the root of my vault with an empty path. Do not modify any notes.

Look for a successful tool call and a root listing from the intended vault. The reference tool is `obsidian:vault_list` with `path: ""`. Repeat after a restart to verify the startup configuration.

## Resume after restart or shutdown

The host must be powered on, connected to the internet, and signed in to the macOS account that owns the vault and the LaunchAgent. If the Mac has just woken from sleep, give it time to reconnect to the network. ENGRAM is unavailable while the host is shut down. [Apple LaunchAgent documentation](https://developer.apple.com/library/archive/documentation/MacOSX/Conceptual/BPSystemStartup/Chapters/CreatingLaunchdJobs.html)

1. Sign in and confirm Obsidian opened the intended vault. Open it manually if it did not start.
2. Check MCPProxy and ngrok from Terminal:

```bash
mcpproxy status
mcpproxy upstream list
launchctl print "gui/$(id -u)/local.engram.ngrok"
```

3. Check the ngrok dashboard for the expected endpoint, then run the [ChatGPT vault-root test](#4-verify-from-chatgpt). If all checks pass, setup is complete for this session.
4. If anything fails, start with the first failing component below. Fix its login or LaunchAgent entry if the failure repeats after every restart.

## Troubleshoot a broken connection

Work from the vault outward. Test ChatGPT again after the first failed component is healthy.

| Symptom | Check | Recovery |
| --- | --- | --- |
| Obsidian endpoint is unreachable | Confirm Obsidian is open with the intended vault and the plugin is enabled. Check its configured port and MCP route. | Open the correct vault, enable the plugin, and rerun `./healthcheck.sh`. The script expects HTTP 401 or 403 from its unauthenticated Obsidian probe. Other responses warrant checking the route and plugin configuration. |
| MCPProxy is stopped or absent from the port | Run `mcpproxy status`. Compare the listener shown there with `127.0.0.1:8080` in the ngrok template. | Start MCPProxy using the installed app or service. If it fails after every login, check its startup entry. |
| MCPProxy runs but the Obsidian upstream is unhealthy | Run `mcpproxy upstream list`. In the local UI, check the upstream URL, transport, authorization header, and approval status. | Correct the settings locally. If the key changed, update MCPProxy with the current Obsidian key. |
| ngrok endpoint is offline or reports `ERR_NGROK_3200` | Check the network, dashboard, LaunchAgent status, and active ngrok config. | Validate the plist and config paths. If another host holds the same endpoint, stop that agent during cutover. |
| ngrok reports `ERR_NGROK_8012` | The request reached the ngrok agent, but the agent could not connect to its upstream. Check MCPProxy and the forwarding target. | Restore the MCPProxy listener and verify the LaunchAgent forwards to its actual address and port. |
| ChatGPT sign-in fails after the local and tunnel checks pass | Compare the full connector URL with the URL for the intended MCPProxy client. Check that remote OAuth is enabled, the public origin matches, and the profile permits remote access. | Complete the OAuth flow again if prompted. Use the current connector URL if the old one changed. |
| ENGRAM connects, but the list tool is missing or shows the wrong vault | Check the client's tool profile and which vault is open in Obsidian. | Allow the intended vault-list tool in the profile, open the correct vault, and repeat the root listing. |

### Recover the ngrok LaunchAgent

These commands use the label from the repository template. If you already have a different working agent, use its actual label and plist path.

```bash
agent_plist="$HOME/Library/LaunchAgents/local.engram.ngrok.plist"
agent_target="gui/$(id -u)/local.engram.ngrok"

plutil -lint "$agent_plist"
ngrok config check
launchctl print "$agent_target"
```

If the agent is missing from `launchctl` and its plist is valid, load it with `launchctl bootstrap "gui/$(id -u)" "$agent_plist"`. If the agent is already loaded and its settings are correct, use `launchctl kickstart -k "$agent_target"` to restart it. If you edited a loaded plist, use `launchctl bootout "$agent_target"` and then bootstrap the file again so the change is read. Restarting the agent briefly interrupts the connection. Recheck the dashboard afterward.

References for diagnosis: [MCPProxy management commands](https://docs.mcpproxy.app/cli/management-commands/), [ngrok error codes](https://ngrok.com/docs/errors), and [ngrok configuration paths](https://ngrok.com/docs/gateway/agent/config/index).

## Backup and recovery

Use the [backup and restore instructions](engram-infrastructure/README.md#snapshot-and-recover) to capture these live files on the old Mac: MCPProxy config, ngrok config, the ngrok LaunchAgent plist, and the Obsidian plugin settings. Keep the credential-bearing snapshot on encrypted storage outside Git. Save the vault separately.

`restore.sh` verifies the snapshot and stages files for review. Update paths for the new Mac before applying them. Keychain items, proxy databases, external secret files, and ChatGPT authorization may require separate recovery or reauthorization. After restoring, repeat the [ChatGPT vault-root test](#4-verify-from-chatgpt) and the restart check.

# Codex delegation

Start an interactive session:

```sh
codex-delegate
codex-delegate "Implement PPR-123"
codex --profile delegator
```

For an existing session, invoke `$delegator`. Restart Codex after installing agent definitions.
The launcher enables the profile, which configures the main role, native V2 agents, and service MCP servers.
An existing session can read the skill, but only a new profiled session receives the profile's settings.

The main model is GPT-6.1 Sol. Service agents use GPT-6 Luna.
Specified code tasks use Sol. Open tasks and PR repairs use Astra.
Workers start without parent conversation history. Their briefs must contain the required context.

Native agents inherit MCP servers and sandbox permissions.
Each service role follows an instruction to use one service. This is not an enforced permission boundary.
The profile omits service tools from direct exposure. Supported models discover their schemas when needed.
The delegator avoids that discovery. Specialists discover only the tools needed for their task.
The shell remains available to the root and source_fetcher because their descendants need it.
Those roles follow instructions to delegate operational commands.

## Authentication

Codex keeps its own MCP login state. Claude logins are not copied.
Log in only to the services you use:

```sh
codex-delegate mcp login linear
codex-delegate mcp login slack
codex-delegate mcp login sentry
codex-delegate mcp login figma
codex-delegate mcp login mixpanel
```

Slack uses the same public client ID and callback port as the existing Claude agent.
Do not run simultaneous Slack login callbacks on port 3118.
Service agents report authentication failures. They do not copy credentials or claim a successful fetch.
The launcher selects the delegator profile for interactive sessions and MCP commands.

GitHub uses the existing gh login. Browser work uses the installed browser plugin.
Claude's Artifact publishing tool has no direct Codex equivalent in this setup.
The artifact agent reports an unavailable publishing capability instead of substituting another destination.

## Review queue

Task briefs use ~/.claude/skills/delegator/briefs so the existing queue can read them.
A push remains the queue handoff. This setup does not install or reconfigure that queue.
The delegator waits through review only when the user requests continued tracking.

## Files

The chezmoi source contains dot_codex/delegator.config.toml, dot_codex/agents,
dot_codex/skills/delegator, and dot_local/bin/executable_codex-delegate.
Apply only those paths when updating this setup. Keep the base Codex configuration intact.

## settings.json Reference

```
// turns off automatic compaction, both near the context limit and when a large conversation sits idle. /compact still works
"autoCompactEnabled": false

// stops settings from my claude.ai account being synced into claude code
"syncClaudeAiSkills": false

// stops plugins from my claude.ai account being synced into claude code. synced plugins load even though claude.sh disables its own
"syncClaudeAiPlugins": false

// in "env". opts out of the azure plugin and azure mcp server sending usage data to microsoft, which is on by default
"AZURE_MCP_COLLECT_TELEMETRY": "false"

// removed this, not all of my projects want all of these skills
"enabledPlugins": {
  "aws-core@claude-plugins-official": true,
  "azure@claude-plugins-official": true,
  "buildkite@buildkite-skills": true,
  "pulumi@pulumi-agent-skills": true
},

// read both AGENTS.md and CLAUDE.md, if either or both exist
"cc-plugin-agents-md@builtin": {
  "options": { "instructionFiles": "claude-md-and-agents-md" }
}
```

## settings.json Reference

```
// stops settings from my claude.ai account being synced into claude code
"syncClaudeAiSkills": false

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

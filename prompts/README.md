# LLM Prompts — Runtime Copies

These are synced from the Obsidian vault:
`/Users/rafiul/Documents/Social Media Engine/Social Media/_architecture/Prompt Library.md`

The vault is the **canonical source**. This folder holds runtime copies used by n8n HTTP Request nodes.

## Prompt Index

| # | Prompt | Used In | Model |
|---|---|---|---|
| 1 | Trend Analysis | WF1 — Research | deepseek/deepseek-chat |
| 2 | Website Article | WF2 — Content Gen | anthropic/claude-sonnet-4 |
| 3 | Instagram Post | WF2 — Content Gen | deepseek/deepseek-chat |
| 4 | LinkedIn Post | WF2 — Content Gen | deepseek/deepseek-chat |
| 5 | Facebook Post | WF2 — Content Gen | deepseek/deepseek-chat |
| 6 | Edit Regeneration | WF3 — Review Loop | deepseek/deepseek-chat |

## Sync

To update runtime prompts from the vault:
1. Read `_architecture/Prompt Library.md` from vault
2. Copy the relevant section to a file in this directory
3. Update the n8n HTTP Request node body

**Never edit prompts here first. Vault is source of truth.**

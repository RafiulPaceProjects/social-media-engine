# Workflow Exports

This directory contains exported n8n workflow JSON files.
These are committed to git and reviewed with git-appraise.

## Import Instructions

1. Open n8n → Import from File
2. Select the JSON file
3. Map credentials (OpenRouter, Airtable, Telegram)
4. Activate workflow

## Current Workflows

| File | Name | Status | Last Updated |
|---|---|---|---|
| (none yet) | WF1 - Research Pipeline | Not built | — |
| (none yet) | WF2 - Content Generation | Not built | — |
| (none yet) | WF3 - Telegram Bot | Not built | — |

## Export Instructions

In n8n UI:
1. Open the workflow
2. Click the three-dot menu → Download
3. Save to this directory with filename: `WF{N}-{Name}.json`
4. Commit to git

Example:
```
_workflows/WF1-Research-Pipeline.json
_workflows/WF2-Content-Generation.json
_workflows/WF3-Telegram-Bot.json
```

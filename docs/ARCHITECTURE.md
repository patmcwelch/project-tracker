# Architecture Overview

This document explains how the Project Tracker System is structured and how its components interact.

## System Design Philosophy

The system follows **Unix philosophy**:
- **Small, composable tools** - Each script does one thing well
- **Plain text data** - TSV files are human-readable and tool-friendly
- **Zero dependencies** - Works with built-in macOS/Linux tools
- **Opt-in complexity** - Simple workflows are simple; advanced features are optional

## Component Architecture

```
┌─────────────────────────────────────────────────┐
│                   User Layer                    │
│  (CLI commands, Claude Code /knoll skill)       │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│              Command Layer                      │
│  • project-view    • project-update             │
│  • project-tokens  • project-time               │
│  • session-hours   • knoll                      │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│              Helper Layer                       │
│  • session-data   • session-log                 │
│  • area-sync                                    │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│               Data Layer                        │
│  • .project-tracker.tsv  (central tracker)      │
│  • .sessions.tsv         (session logs)         │
│  • STATUS.md             (project docs)         │
└─────────────────────────────────────────────────┘
```

## Core Components

### 1. View/Query Tools

**`project-view`**
- Reads `.project-tracker.tsv`
- Filters by status (active, paused, completed, etc.)
- Formats output as aligned table
- Read-only, no side effects

### 2. Update Tools

**`project-update`**
- Modifies fields in `.project-tracker.tsv`
- Atomic updates (reads, modifies, writes)
- Special commands: `touch`, `add-hours`
- Validates field names and values

**`project-tokens`**
- Parses Claude Code session logs (`~/.claude/projects/*.jsonl`)
- Extracts token usage (input, output, cache)
- Aggregates by project based on `cwd` field
- Updates tracker with `--update` flag

**`project-time`**
- Analyzes git commit history
- Heuristic: commits within 2h = one session
- Provides baseline time estimate
- Fallback for non-Claude-Code projects

### 3. Session Tracking

**`session-hours`**
- Finds most recent Claude Code session log
- Calculates elapsed time from start timestamp
- Rounds to 0.25h increments (15-minute billing blocks)
- Primary time tracking method (v2.0)

**`session-data`** (helper)
- Extracts session metadata:
  - Start time
  - Duration
  - Token usage (input, output, cache)
  - Estimated cost
- Used by `knoll` script

**`session-log`** (helper)
- Appends session data to project's `.sessions.tsv`
- Maintains chronological log
- Used by `knoll` script

### 4. Integration Tools

**`knoll`**
- Orchestrates end-of-session workflow
- Calls: `session-data` → `session-log` → `project-update` → `area-sync`
- Updates project tracker with hours
- Syncs session data to PARA areas
- Can be called directly or via `/knoll` skill

**`area-sync`** (helper)
- Creates/updates symlinks in area folders
- Aggregates session logs to area level
- Implements PARA method integration
- Maintains project-to-area relationships

## Data Flow

### Typical Session Workflow

```
1. User works in Claude Code
   ↓
2. Session log written to ~/.claude/projects/*.jsonl
   ↓
3. User runs: session-hours my-project --update
   ↓
4. session-hours calculates time → updates .project-tracker.tsv
   ↓
5. User runs: project-tokens --update
   ↓
6. project-tokens parses session logs → updates tracker
```

### Knoll Workflow

```
1. User runs: /knoll my-project --area tools
   ↓
2. AI analyzes conversation → generates summary
   ↓
3. knoll script calls session-data
   ↓
4. session-log appends to .sessions.tsv
   ↓
5. project-update adds hours to tracker
   ↓
6. project-tokens syncs token usage
   ↓
7. area-sync updates area aggregates
   ↓
8. (Optional) STATUS.md updated with session notes
```

## File Formats

### .project-tracker.tsv

Tab-separated values with columns:
```
Project | Status | Priority | Started | Deadline | Tags |
Input_Tokens | Output_Tokens | Hours | Last_Active | Notes
```

**Design rationale:**
- TSV avoids comma-escaping issues
- Opens natively in spreadsheet apps
- Shell-friendly (awk, cut work well)
- Single source of truth

### .sessions.tsv

Tab-separated session log:
```
Date | Start | Duration | Input | Output | Cache | Cost | Summary
```

**Design rationale:**
- Chronological append-only log
- Queryable history
- Separate from tracker (detail vs summary)
- Can be aggregated by project or area

## Bash Compatibility

**Challenge:** macOS ships with bash 3.2 (no associative arrays)

**Solutions implemented:**
- `case` statements instead of associative arrays
- Python 3 for complex parsing (JSON, token aggregation)
- Portable shell constructs (POSIX-compliant where possible)
- Tested on bash 3.2+ and zsh

## Extension Points

### Adding New Fields

1. Update `.project-tracker.tsv` header
2. Modify `project-update` to recognize new field
3. Update `project-view` display (optional)
4. Document in QUICK_REFERENCE.md

### Adding New Commands

1. Create script in `bin/`
2. Follow naming: `project-*` or `session-*`
3. Read from `.project-tracker.tsv` or session logs
4. Update documentation

### Integration with Other Tools

- **CI/CD**: Trigger on git commits to auto-update tracker
- **Reporting**: Query `.sessions.tsv` for weekly summaries
- **Export**: Convert TSV to JSON/YAML for other tools
- **Webhooks**: Send updates to Slack, Notion, etc.

## Performance Considerations

- **Token parsing**: O(n) where n = number of sessions (Python caches results)
- **Git analysis**: O(m) where m = number of commits (git log is fast)
- **TSV updates**: Read entire file, modify, write (files are small <100KB)
- **Symlinks**: Instant creation, no file copying

## Security Notes

- Scripts do not execute user input (no `eval`)
- File paths are validated before writing
- No network access (purely local operations)
- Sensitive data (.env, credentials) ignored via .gitignore

## Future Considerations

- **SQLite backend**: For large projects (1000+ entries)
- **Web dashboard**: Interactive visualization of tracker data
- **Git hooks**: Auto-update on commit/push
- **Multi-user**: Shared tracker with merge conflict resolution

---

Last updated: 2026-02-09

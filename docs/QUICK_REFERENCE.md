# Project Tracker - Quick Reference

## Overview
A simple, table-based project tracking system with automated token and time tracking.

## Files
- `.project-tracker.tsv` - Your project data (tab-separated, opens in Excel/Numbers)
- `.project-tracker-README.md` - This guide

## Commands

### Track Session Hours (Recommended)
```bash
session-hours                        # Show billable hours for current session
session-hours <project>              # Preview billing to project
session-hours <project> --update     # Bill hours to project tracker
```

**Preferred method for time tracking.** Calculates precise session duration from Claude Code logs:
- Reads start timestamp from current session's `.jsonl` file
- Calculates elapsed time to the minute
- Rounds up to nearest 0.25 hour increment (15-minute billing blocks)
- Use at the end of each work session for accurate tracking

### View Projects
```bash
project-view              # Show all projects
project-view active       # Filter by status
project-view paused
project-view completed
project-view planned
```

### Update Projects
```bash
# Basic updates
project-update <project> status <Active|Paused|Deployed|Planned|Archived|Cancelled>
project-update <project> priority <High|Medium|Low>
project-update <project> started <YYYY-MM-DD>
project-update <project> deadline <YYYY-MM-DD>
project-update <project> tags <comma,separated,tags>
project-update <project> hours <number>
project-update <project> notes "Your notes here"

# Special commands
project-update <project> touch              # Set Last_Active to today
project-update <project> add-hours 2.5      # Add to existing hours
```

**Status Taxonomy:**
- **Active** - Currently working on
- **Paused** - On hold, may resume
- **Deployed** - Published/live, may receive updates
- **Planned** - Not started yet
- **Archived** - Preserved but inactive (reference only)
- **Cancelled** - Abandoned, no longer pursuing

### Track Tokens (Claude Code Usage)
```bash
project-tokens            # Show token usage by project
project-tokens --update   # Update tracker with token data
```

Parses `~/.claude/projects/` session logs and aggregates:
- Input tokens
- Output tokens
- Cache tokens (for cost awareness)
- Estimated cost

## Recommended Workflow

### End of Each Session
```bash
session-hours <project> --update     # Bill precise hours (auto-calculated)
project-tokens --update              # Sync token costs from all sessions
```

This is the most efficient way to track both time and cost without wasting AI context.

## Examples

### Starting a new project
```bash
project-update my-project status Active
project-update my-project priority High
project-update my-project started $(date +%Y-%m-%d)
project-update my-project tags work,backend
```

### Daily workflow
```bash
# When you start working
project-update my-project touch

# When you finish a work session
project-update my-project add-hours 3

# Refresh token counts periodically
project-tokens --update
```

### Review all active work
```bash
project-view active
```

### Check costs
```bash
project-tokens  # Shows total Claude Code spending
```

## Tips

1. **Open in spreadsheet for bulk editing:**
   ```bash
   open "$PROJECTS_DIR/.project-tracker.tsv"
   ```

2. **Backup your tracker:**
   The file is in iCloud, but consider also committing it to git

3. **Add to your shell profile:**
   ```bash
   # ~/.zshrc
   alias pv='project-view'
   alias pu='project-update'
   alias pt='project-tokens'
   ```

4. **Time tracking:**
   - End-of-session: `session-hours <project> --update` (automated, precise)
   - Manual adjustment: `project-update <project> add-hours <N>` if needed

## File Format (TSV)

Columns:
1. Project - Folder name
2. Status - Active, Paused, Deployed, Planned, Archived, Cancelled
3. Priority - High, Medium, Low
4. Started - YYYY-MM-DD
5. Deadline - YYYY-MM-DD
6. Tags - comma,separated
7. Input_Tokens - From Claude Code sessions
8. Output_Tokens - From Claude Code sessions
9. Hours - Activity-tracked or manually logged
10. Last_Active - YYYY-MM-DD
11. Notes - Free text

## Troubleshooting

**Commands not found?**
```bash
# Check if ~/.local/bin is in PATH
echo $PATH | grep .local/bin

# If not, add to ~/.zshrc:
export PATH="$HOME/.local/bin:$PATH"
```

**Token tracking shows no data?**
- Make sure you're running Claude Code inside project directories
- Session logs are in `~/.claude/projects/`
- Only sessions with `cwd` in `$PROJECTS_DIR` are tracked

**Session hours tracking doesn't work?**
- Make sure you're running `session-hours` during or after a Claude Code session
- Session logs are stored in `~/.claude/projects/`
- The script finds the most recently modified `.jsonl` file across all sessions

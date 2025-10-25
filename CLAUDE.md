# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**e2s** (EC2 Simple Selector) is a shell script-based terminal UI for browsing and managing AWS EC2 instances. It follows the pattern of k9s (Kubernetes) and e1s (ECS), providing interactive fzf-based menus for common EC2 operations.

- **Type**: Bash script
- **Version**: 1.0.0
- **License**: MIT

## Common Commands

### Development & Testing

```bash
# Test basic functionality
./e2s --version
./e2s --help

# Run shellcheck (if available)
shellcheck e2s

# Test with specific profile/region
./e2s --profile <profile> --region us-west-2

# Test full interactive flow
./e2s
```

### Installation

```bash
# Install (creates symlink to ~/.local/bin)
./install.sh

# Verify installation
e2s --version
which e2s
```

### Git Workflow

```bash
# Commit changes (use conventional commits)
git add -A
git commit -m "feat: description"

# Tag a release
git tag -a v1.0.0 -m "Release v1.0.0"
```

## Architecture

### Execution Flow

The script follows a linear interactive flow:

1. **Dependency Check** → Validates aws-cli, fzf, jq are installed
2. **Profile Selection** → User selects AWS profile via fzf (unless `--profile` provided)
3. **Region Selection** → User selects AWS region via fzf (unless `--region` provided)
4. **Instance Selection** → Fetches & displays EC2 instances with live JSON preview
5. **Action Menu** → User selects action (connect, view, start/stop, copy IDs, etc.)
6. **Action Execution** → Executes selected action and exits

### Key Functions

Located in the `e2s` script:

- `check_dependencies()` - Validates required tools exist
- `select_profile()` - Interactive AWS profile picker (reads from `~/.aws/config`)
- `select_region()` - Interactive region picker with common regions
- `get_instances()` - Fetches instances via `aws ec2 describe-instances`
- `select_instance()` - fzf browser with JSON preview in right pane and "l" keybinding for log viewing
- `show_action_menu()` - Displays available actions for selected instance
- Action handlers: `view_details()`, `connect_ssm()`, `connect_ssh()`, `start_instance()`, `stop_instance()`, `reboot_instance()`

### Log Viewing Feature (k9s-inspired)

The `select_instance()` function includes an inline `--bind "l:execute(...)"` that provides log viewing:

1. **Log Source Selection**: When user presses "l", displays fzf menu with available log sources
   - Currently: "Console Output" (EC2 serial console via `aws ec2 get-console-output`)
   - Future: Can easily add CloudWatch Logs, SSM Command Output, etc.

2. **Log Display Flow**:
   - If logs available: Opens in `less -R +G` (color support, start at end)
   - If no logs: Shows fzf notification "No logs available"
   - User presses ESC at any point to return to instance list

3. **Implementation**: Inline bash in fzf bind for simplicity
   - No function exports needed
   - Terminal I/O handled via `< /dev/tty` redirects
   - Clear ESC instructions at each step

### CLI Arguments

```bash
--profile PROFILE    # Skip profile selection, use specified profile
--region REGION      # Skip region selection, use specified region
-h, --help          # Show help
-v, --version       # Show version
```

Environment variables `AWS_PROFILE` and `AWS_REGION` are exported for AWS CLI commands.

## Code Style

- **Shell Standard**: Use `set -euo pipefail` at top
- **Functions**: snake_case naming
- **Variables**: SCREAMING_SNAKE_CASE for globals, lowercase for locals
- **Colors**: Defined constants at top (RED, GREEN, YELLOW, BLUE, NC)
- **Error Handling**: Always use `echo -e "${RED}Error...${NC}" >&2` for errors
- **AWS Calls**: Always specify `--region "$AWS_REGION"` and handle JSON with jq

## Integration with Dotfiles

This project integrates with the user's dotfiles at `~/dotfiles/`:

1. **Neovim Keybinding**: `ALT+2` in `nvim/.config/nvim/lua/mappings.lua:844-873`
   - Opens floating terminal running e2s
   - Uses `_G.e2s_started` flag to prevent auto-restart

2. **Shell PATH**: Added to `zsh/.zshrc:4-5`
   - `export PATH="$PATH:$HOME/.local/bin"`

When making changes that affect integration, update both repos.

## Adding New Actions

To add a new action to the action menu:

1. Add menu item to `actions` array in `show_action_menu()` (line ~221)
2. Add case statement entry (line ~245)
3. Create handler function following pattern of existing actions
4. Test interactively with real AWS account
5. Update README.md feature list

Example:
```bash
# In show_action_menu():
"🆕 New Action"

# In case statement:
*"New Action"*)
  new_action_handler
  ;;

# New function:
new_action_handler() {
  # Check instance state if needed
  # Call AWS CLI with proper error handling
  # Display colored output
}
```

## Platform Considerations

- **Clipboard**: Currently uses `pbcopy` (macOS only)
  - TODO: Add xclip/xsel support for Linux
- **SSH Keys**: Prompts user for key path and username
  - TODO: Auto-detect from ~/.ssh/
- **SSM Plugin**: Optional dependency, script checks for it before use

## Dependencies

**Required**:
- `aws` - AWS CLI for EC2 operations
- `fzf` - Fuzzy finder for all interactive menus
- `jq` - JSON processor for parsing AWS CLI output

**Optional**:
- `session-manager-plugin` - For SSM Session Manager connections

## AWS Configuration

Users must have AWS CLI configured (`~/.aws/config`) with profiles using `credential_process` or standard credentials. The script:
- Lists profiles with `aws configure list-profiles`
- Exports `AWS_PROFILE` and `AWS_REGION` for all aws-cli calls
- Passes `--region` explicitly to every EC2 command

## Known Limitations

1. Clipboard operations only work on macOS (uses `pbcopy`)
2. SSH requires manual key/username entry
3. No config file for remembering last profile/region
4. No filtering by instance state or tags (relies on fzf search)
5. SSM requires separate plugin installation

## Testing

Before committing:
1. Run `shellcheck e2s` if available
2. Test `./e2s --version` and `./e2s --help`
3. Test interactive flow with a real AWS profile
4. Test at least one action (e.g., "View Details")
5. Verify neovim integration still works (`ALT+2`)

## Git Commit Style

Use conventional commits:
- `feat:` - New features
- `fix:` - Bug fixes
- `docs:` - Documentation only
- `refactor:` - Code refactoring
- `test:` - Test changes

Always include Claude Code attribution:
```
🤖 Generated with Claude Code (https://claude.com/claude-code)

Co-Authored-By: Claude <noreply@anthropic.com>
```

## Files Reference

- `e2s` - Main executable (bash script with all logic)
- `install.sh` - Installation script (creates symlink)
- `README.md` - User documentation
- `CLAUDE_E2S_CONTEXT.md` - Detailed development context from original Claude session
- `examples/nvim-integration.lua` - Example neovim keybinding

---

**Version**: 1.0.0
**Status**: Initial release, ready for GitHub publication

# e2s Development Context

## Project Overview

**e2s** (EC2 Simple Selector) is a terminal UI for browsing and managing AWS EC2 instances. It follows the pattern of [k9s](https://github.com/derailed/k9s) for Kubernetes and [e1s](https://github.com/keidarcy/e1s) for ECS.

**Version**: 1.0.0
**Author**: Christopher Manahan
**License**: MIT
**Repository**: ~/e2s (ready to push to GitHub)

## Why This Exists

The original problem: The user was trying to use e1s to connect to EC2 instances, but e1s only supports ECS (Elastic Container Service) clusters. They needed a similar tool for standalone EC2 instances that aren't part of an ECS cluster.

## Architecture

### Technology Stack

**Shell Script** (not Go/Rust) because:
- Quick to develop and iterate
- Users already have dependencies (aws-cli, fzf, jq)
- Easy for users to customize
- Follows the pattern of existing nvim terminal integrations
- Can be rewritten in Go later if it gains traction

### Design Pattern

Interactive flow:
1. **Profile Selection** → AWS profile from `~/.aws/config` (fzf menu)
2. **Region Selection** → AWS region (fzf menu)
3. **Instance Selection** → EC2 instance browser with live JSON preview (fzf)
4. **Action Menu** → Choose action to perform on selected instance (fzf)

This mirrors the k9s integration at `~/dotfiles/nvim/.config/nvim/lua/mappings.lua:451-525`

## File Structure

```
e2s/
├── e2s                           # Main executable (shell script)
├── install.sh                    # Installation script
├── README.md                     # Documentation
├── LICENSE                       # MIT License
├── .gitignore                    # Git ignore patterns
├── .git/                         # Git repository (initialized)
└── examples/
    └── nvim-integration.lua      # Example neovim keybinding
```

### Key Files

#### e2s (Main Script)

**Location**: `/Users/cmanahan/e2s/e2s`

**Functions**:
- `check_dependencies()` - Validates aws, fzf, jq are installed
- `select_profile()` - Interactive AWS profile selection
- `select_region()` - Interactive region selection
- `get_instances()` - Fetches EC2 instances via AWS CLI
- `select_instance()` - Interactive instance browser with preview
- `show_action_menu()` - Action selection menu
- `view_details()` - Display full instance JSON
- `connect_ssm()` - Start SSM session
- `connect_ssh()` - SSH connection (prompts for key/user)
- `start_instance()` - Start stopped instance
- `stop_instance()` - Stop running instance (with confirmation)
- `reboot_instance()` - Reboot instance (with confirmation)

**CLI Arguments**:
- `--profile PROFILE` - Skip profile selection
- `--region REGION` - Skip region selection
- `-h, --help` - Show help
- `-v, --version` - Show version

**Environment Variables**:
- `AWS_PROFILE` - Set AWS profile (exported for AWS CLI)
- `AWS_REGION` - Set AWS region (exported for AWS CLI)

#### install.sh

**Location**: `/Users/cmanahan/e2s/install.sh`

Creates symlink from `e2s` to `~/.local/bin/e2s` (or `/usr/local/bin` if sudo).
Checks for dependencies and validates PATH configuration.

## Integration with Dotfiles

### Neovim Integration

**File**: `~/dotfiles/nvim/.config/nvim/lua/mappings.lua`

**Keybinding**: `ALT+2` (lines 844-873)

```lua
map({ "n", "t" }, "<A-2>", function()
  require("nvchad.term").toggle {
    pos = "float",
    id = "e2sTerm",
    float_opts = {
      row = 0.12,
      col = 0.12,
      width = 0.9,
      height = 0.9,
      border = "single",
      title = " 󰸏 e2s - EC2 Browser ",
      title_pos = "center",
    },
  }

  if not _G.e2s_started then
    vim.defer_fn(function()
      _G.e2s_started = true
      local bufnr = vim.api.nvim_get_current_buf()
      if vim.bo[bufnr].buftype == "terminal" then
        local chan = vim.b[bufnr].terminal_job_id
        if chan then
          vim.api.nvim_chan_send(chan, "e2s\n")
        end
      end
    end, 200)
  end
end, { desc = "terminal toggle e2s EC2 browser" })
```

**Terminal Kill**: `ALT+p` resets `_G.e2s_started = false` (line 906)

### Shell Integration

**File**: `~/dotfiles/zsh/.zshrc`

**PATH Addition** (lines 4-5):
```bash
# Add local bin to PATH
export PATH="$PATH:$HOME/.local/bin"
```

This makes `e2s` available in all shell sessions.

## Current State

### Completed

✅ Core shell script with all features
✅ Installation script
✅ Comprehensive README with examples
✅ MIT License
✅ Git repository initialized (2 commits)
✅ Neovim ALT+2 integration
✅ PATH configuration in zshrc
✅ Example integration file
✅ Dependency checking

### Installation Status

- **Installed**: Symlinked to `~/.local/bin/e2s`
- **Version Check**: `e2s --version` → `e2s version 1.0.0` ✓
- **Dependencies**: aws ✓, fzf ✓, jq ✓
- **Optional**: session-manager-plugin ⚠️ (not installed, needed for SSM)

### Git Status

```bash
Branch: main
Commits: 2
  - e5065fe: Initial commit: e2s v1.0.0
  - 82a0bb1: Add .gitignore
Remote: None (ready to push to GitHub)
```

## Dependencies

### Required

- **aws-cli** - AWS command line interface
  - Install: `brew install awscli`
  - Used for: Profile listing, EC2 operations, SSM sessions

- **fzf** - Fuzzy finder
  - Install: `brew install fzf`
  - Used for: All interactive menus

- **jq** - JSON processor
  - Install: `brew install jq`
  - Used for: Parsing AWS CLI JSON output

### Optional

- **session-manager-plugin** - AWS SSM plugin
  - Install: https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html
  - Used for: SSM Session Manager connections
  - Status: Not currently installed

## Testing Instructions

### Quick Test

```bash
# Test version
e2s --version

# Test help
e2s --help

# Test with specific profile/region
e2s --profile edu-platform-playground --region us-west-2
```

### Full Interactive Test

1. Run `e2s` (no args)
2. Select profile (e.g., `edu-platform-playground`)
3. Select region (e.g., `us-west-2`)
4. Browse instances (should show list with preview)
5. Select instance
6. Choose action (try "View Details" or "Copy Instance ID")

### Neovim Test

1. Open nvim in dotfiles: `cd ~/dotfiles && nvim`
2. Press `ALT+2`
3. Should open floating terminal with e2s running
4. Press `ALT+p` to close
5. Press `ALT+2` again - should reopen terminal (not auto-start e2s again)

## AWS Configuration

The user has multiple AWS profiles configured via `aws-oidc`:

**Profile Examples** (from `~/.aws/config`):
- `czi-playground-poweruser` (us-west-2)
- `edu-platform-playground-poweruser` (us-west-2)
- `edu-platform-playground` (us-west-2)
- `edu-platform-playground-readonly` (us-west-2)
- `edu-platform-prod-readonly` (us-west-2)

**Authentication**: Uses `credential_process` with `aws-oidc` for Okta SSO.

**Issue Fixed**: The original error "e1s failed to start" was because:
1. AWS_PROFILE was not set in environment
2. e1s only supports ECS clusters (not standalone EC2)

Solution: Created e2s specifically for EC2 instances.

## Known Limitations

1. **SSM Plugin**: Not installed, so "Connect via SSM" will fail with instructions
2. **SSH**: Prompts for key path and username (not auto-detected)
3. **Clipboard**: Uses `pbcopy` (macOS only) - would need `xclip` for Linux
4. **Error Handling**: Basic error messages, could be more user-friendly
5. **Filtering**: No built-in filtering by state/tags (relies on fzf search)

## Future Improvements

### Short Term

- [ ] Add Linux clipboard support (xclip/xsel)
- [ ] Auto-detect SSH keys from `~/.ssh/` for selected instance
- [ ] Remember last selected profile/region (config file)
- [ ] Add instance state filtering (running/stopped)
- [ ] Better error messages with suggested fixes
- [ ] Add CloudWatch logs viewer action
- [ ] Add instance tags display in list view

### Long Term

- [ ] Publish to GitHub (`gh repo create e2s --public`)
- [ ] Create Homebrew formula for easy installation
- [ ] Add tests (shellcheck, BATS)
- [ ] CI/CD with GitHub Actions
- [ ] Add GIF demo to README
- [ ] Rewrite in Go for better performance (if needed)
- [ ] Add support for other AWS resources (RDS, Lambda, etc.)

## Development Workflow

### Making Changes

```bash
cd ~/e2s
# Edit e2s script
vim e2s

# Test changes
./e2s --version
./e2s

# Commit
git add -A
git commit -m "Description of changes"
```

### Publishing to GitHub

```bash
cd ~/e2s
gh repo create e2s --public --source=. --remote=origin
git push -u origin main
```

### Creating a Release

```bash
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

## Related Projects

- **k9s**: Kubernetes CLI (nvim keybinding: ALT+j, lines 451-525)
- **e1s**: ECS CLI (nvim keybinding: ALT+1, lines 789-842)
- **lazygit**: Git TUI (nvim keybinding: ALT+h, lines 527-544)
- **lazydocker**: Docker TUI (nvim keybinding: ALT+d, lines 624-652)

All follow the same integration pattern in dotfiles.

## Code Style

### Shell Script Conventions

- `set -euo pipefail` at top
- Functions use snake_case
- Variables use SCREAMING_SNAKE_CASE for globals
- Local variables use lowercase
- Color codes defined at top (RED, GREEN, YELLOW, BLUE, NC)
- Functions are well-commented
- Error messages go to stderr with colored output

### Git Commit Messages

Follow conventional commits style:
```
feat: add new feature
fix: fix bug
docs: update documentation
refactor: code refactoring
```

All commits include Claude Code attribution:
```
🤖 Generated with Claude Code (https://claude.com/claude-code)

Co-Authored-By: Claude <noreply@anthropic.com>
```

## Troubleshooting

### "command not found: e2s"

**Cause**: `~/.local/bin` not in PATH
**Fix**: Restart terminal or run `source ~/.zshrc`

### "Unable to locate credentials"

**Cause**: AWS_PROFILE not set
**Fix**: e2s will prompt for profile selection (or use `--profile` flag)

### "No valid clusters in us-west-2"

**Cause**: This error is from e1s (ECS), not e2s
**Fix**: Use e2s for EC2 instances, e1s for ECS clusters

### SSM connection fails

**Cause**: session-manager-plugin not installed
**Fix**: Install from https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html

### fzf preview shows "jq: error"

**Cause**: Invalid JSON from AWS CLI
**Fix**: Check AWS credentials and permissions

## Environment

**OS**: macOS (Darwin 25.0.0)
**Shell**: zsh with Starship prompt
**Terminal**: WezTerm
**Editor**: Neovim with NvChad v2.5
**Package Manager**: Homebrew

## Additional Context

The user's dotfiles are managed with GNU Stow at `~/dotfiles/`. The e2s project is separate but integrates via the nvim mappings and zshrc PATH addition.

The user values:
- Keyboard-driven workflows
- Vim-style navigation
- Minimal, fast tools
- Shell scripts over compiled binaries
- Good documentation
- Open source

---

Last Updated: 2025-10-25
Claude Code Session: Initial e2s development

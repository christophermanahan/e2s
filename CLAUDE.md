# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**e2s** (EC2 Simple Selector) is a terminal UI for browsing and managing AWS EC2 instances.

- **Type**: Shell script (bash)
- **Version**: 1.0.0
- **License**: MIT
- **Status**: Initial release, ready for GitHub publication

## Repository Structure

```
e2s/
├── e2s                           # Main executable shell script
├── install.sh                    # Installation script (symlink to PATH)
├── README.md                     # User-facing documentation
├── LICENSE                       # MIT License
├── CLAUDE.md                     # This file (AI guidance)
├── CLAUDE_E2S_CONTEXT.md         # Detailed development context
├── .gitignore                    # Git ignore patterns
└── examples/
    └── nvim-integration.lua      # Example neovim keybinding
```

## Key Principles

1. **Shell Script First**: Keep as shell script (bash) for simplicity and user customization
2. **Minimal Dependencies**: Only aws-cli, fzf, jq (all commonly installed)
3. **Interactive UX**: Multi-step fzf menus (profile → region → instance → action)
4. **Vim-Friendly**: Follows patterns from k9s, e1s, lazygit integrations
5. **Error-Friendly**: Clear error messages with suggested fixes

## Development Guidelines

### Code Style

- **Shell**: Use `set -euo pipefail`
- **Functions**: snake_case
- **Variables**: SCREAMING_SNAKE_CASE for globals
- **Colors**: Defined at top (RED, GREEN, YELLOW, BLUE, NC)
- **Error Messages**: Use `echo -e "${RED}Error message${NC}"`
- **Success Messages**: Use `echo -e "${GREEN}Success message${NC}"`

### Testing

Before committing changes:

```bash
# Test basic functionality
./e2s --version
./e2s --help

# Test with shellcheck (if available)
shellcheck e2s

# Test interactively with real AWS profile
./e2s --profile <profile> --region us-west-2
```

### Git Commits

Use conventional commits format:
- `feat:` - New features
- `fix:` - Bug fixes
- `docs:` - Documentation changes
- `refactor:` - Code refactoring
- `test:` - Test additions/changes

Include Claude attribution:
```
🤖 Generated with Claude Code (https://claude.com/claude-code)

Co-Authored-By: Claude <noreply@anthropic.com>
```

## Integration with Dotfiles

e2s integrates with the user's dotfiles at `~/dotfiles/`:

1. **Neovim**: `ALT+2` keybinding in `nvim/.config/nvim/lua/mappings.lua:844-873`
2. **Shell**: PATH addition in `zsh/.zshrc:4-5`
3. **Installation**: Symlinked to `~/.local/bin/e2s`

When making changes that affect integration, update both e2s and dotfiles repos.

## Dependencies

### Required
- **aws-cli**: AWS CLI for EC2 operations
- **fzf**: Fuzzy finder for interactive menus
- **jq**: JSON processor for parsing AWS output

### Optional
- **session-manager-plugin**: For SSM connections (not currently installed)

### Platform-Specific
- **pbcopy** (macOS): Clipboard operations
- TODO: Add xclip/xsel support for Linux

## AWS Configuration

Users authenticate via `aws-oidc` with Okta SSO. Profiles configured in `~/.aws/config`.

**Common profiles**:
- `edu-platform-playground` (us-west-2)
- `edu-platform-playground-poweruser` (us-west-2)
- `edu-platform-playground-readonly` (us-west-2)

## Common Tasks

### Adding a New Action

1. Add menu item in `show_action_menu()` function
2. Create handler function (e.g., `do_something()`)
3. Add case statement entry
4. Test interactively
5. Update README.md with new action

### Improving Error Messages

Look for `echo -e "${RED}Error:` patterns and add:
- Clear description of what failed
- Suggestion for how to fix it
- Link to docs if relevant

### Adding Platform Support

Check OS with `uname -s`:
```bash
OS="$(uname -s)"
case "$OS" in
  Darwin) # macOS
    ;;
  Linux)
    ;;
esac
```

## Known Issues

1. **SSM Plugin**: Not installed, connections will fail with instructions
2. **SSH Keys**: Manual entry required (could auto-detect from ~/.ssh/)
3. **Clipboard**: macOS only (needs Linux support)
4. **Config Persistence**: No config file (could remember last profile/region)

## Future Roadmap

See `CLAUDE_E2S_CONTEXT.md` for comprehensive future improvements list.

**Next Priorities**:
1. Publish to GitHub
2. Add Linux clipboard support
3. Auto-detect SSH keys
4. Add config file for preferences
5. Improve error messages

## Testing with Real AWS

The user can test with:
```bash
e2s --profile edu-platform-playground --region us-west-2
```

This should list EC2 instances visible to that profile/region.

## Publishing Checklist

Before publishing to GitHub:
- [ ] Test all features with real AWS profile
- [ ] Run shellcheck on e2s script
- [ ] Update README with demo GIF
- [ ] Create GitHub repo: `gh repo create e2s --public`
- [ ] Push code: `git push -u origin main`
- [ ] Create v1.0.0 release
- [ ] Submit to Homebrew (optional, later)

## Getting Help

Read `CLAUDE_E2S_CONTEXT.md` for detailed context about:
- Why this project exists
- Architecture decisions
- Integration details
- Troubleshooting guide
- Development workflow

---

**Current Version**: 1.0.0
**Last Updated**: 2025-10-25
**Status**: Ready for initial release

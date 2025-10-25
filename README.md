# e2s - EC2 Simple Selector

> 🚀 A terminal UI for browsing and managing AWS EC2 instances

`e2s` is a simple, interactive command-line tool for working with AWS EC2 instances. Inspired by [k9s](https://github.com/derailed/k9s) and [e1s](https://github.com/keidarcy/e1s), it provides a fast, keyboard-driven interface for common EC2 tasks.

## ✨ Features

- 🔍 **Interactive Selection**: Profile → Region → Instance with fuzzy finding (fzf)
- 📊 **Instance Overview**: View all your EC2 instances at a glance
- 📜 **Log Viewing**: View EC2 console logs with "l" keybinding (k9s-inspired)
- 🔌 **SSM Connect**: Quick access via AWS Systems Manager Session Manager
- 🔑 **SSH Support**: Traditional SSH connections with configurable keys
- 📋 **Instance Details**: Full JSON view of instance metadata
- 🎮 **Instance Control**: Start, stop, and reboot instances
- 📎 **Quick Copy**: Copy instance IDs, IPs to clipboard
- 🎨 **Vim-Style Navigation**: Familiar keybindings for vim users

## 📦 Installation

### Quick Install

```bash
git clone https://github.com/christophermanahan/e2s.git
cd e2s
./install.sh
```

This will symlink `e2s` to `~/.local/bin/e2s` (or `/usr/local/bin` if run with sudo).

### Manual Install

```bash
# Clone the repository
git clone https://github.com/christophermanahan/e2s.git

# Make executable
chmod +x e2s/e2s

# Link to your PATH
ln -s "$(pwd)/e2s/e2s" ~/.local/bin/e2s

# Or add to PATH
export PATH="$PATH:$(pwd)/e2s"
```

### Dependencies

Required:
- [AWS CLI](https://aws.amazon.com/cli/) - AWS command line interface
- [fzf](https://github.com/junegunn/fzf) - Fuzzy finder
- [jq](https://stedolan.github.io/jq/) - JSON processor

Optional:
- [session-manager-plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html) - For SSM connections

**macOS (Homebrew):**
```bash
brew install awscli fzf jq
```

**Linux (apt):**
```bash
apt-get install awscli fzf jq
```

## 🚀 Usage

### Interactive Mode (Recommended)

Simply run `e2s` and follow the prompts:

```bash
e2s
```

Flow:
1. Select AWS profile (from `~/.aws/config`)
2. Select AWS region
3. Browse EC2 instances with live preview
   - Press `l` to view logs for any instance
4. Choose an action:
   - 📋 View Details (JSON)
   - 🔌 Connect via SSM Session Manager
   - 🔑 Connect via SSH
   - 📎 Copy Instance ID / IPs
   - ▶️ Start / ⏸️ Stop / 🔄 Reboot

### Direct Mode

Skip interactive selection by providing flags:

```bash
# Use specific profile and region
e2s --profile production --region us-west-2

# Use environment variables
AWS_PROFILE=staging AWS_REGION=eu-west-1 e2s
```

### Help

```bash
e2s --help
e2s --version
```

## 🎮 Keybindings

**During instance selection:**
- `l` - View logs (opens log source menu)
- `↑/↓` or `j/k` - Navigate list
- `Enter` - Select instance
- `Ctrl-C` or `Esc` - Cancel
- `Ctrl-P/N` - Previous/Next (fzf default)
- `/` - Search/filter

**Log viewing:**
- Select log source (currently: Console Output)
- `q` or `Esc` - Return to instance list
- If no logs available, press `Esc` to return

**Action menu:**
- `↑/↓` or `j/k` - Navigate actions
- `Enter` - Execute action
- `Esc` - Go back

## 🔧 Configuration

e2s uses your existing AWS CLI configuration (`~/.aws/config` and `~/.aws/credentials`).

Example AWS config:

```ini
[profile production]
region = us-west-2
output = json

[profile staging]
region = us-east-1
output = json
```

## 💻 Neovim Integration

Add a keybinding to launch e2s from Neovim:

```lua
-- ALT+2: Toggle e2s (EC2 browser)
map({ "n", "t" }, "<A-2>", function()
  require("nvchad.term").toggle {
    pos = "float",
    id = "e2sTerm",
    float_opts = {
      row = 0.05,
      col = 0.05,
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

See `examples/nvim-integration.lua` for complete example.

## 🤝 Contributing

Contributions welcome! Feel free to:

- Report bugs
- Suggest features
- Submit pull requests
- Improve documentation

## 📝 License

MIT License - see [LICENSE](LICENSE) for details

## 🙏 Acknowledgments

- Inspired by [k9s](https://github.com/derailed/k9s) - Kubernetes CLI
- Inspired by [e1s](https://github.com/keidarcy/e1s) - ECS CLI
- Built with [fzf](https://github.com/junegunn/fzf) - Command-line fuzzy finder

## 📚 Similar Projects

- [k9s](https://github.com/derailed/k9s) - Kubernetes CLI
- [e1s](https://github.com/keidarcy/e1s) - ECS CLI
- [awsume](https://github.com/trek10inc/awsume) - AWS profile switcher
- [aws-vault](https://github.com/99designs/aws-vault) - AWS credential manager

---

**Made with ❤️ by [Christopher Manahan](https://github.com/christophermanahan)**

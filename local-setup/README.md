# Set up Claude Code on your own computer

This guide installs Claude Code and connects it to TulaneAI's gateway, called NebulaOne, using your own API key. To try Claude Code without installing anything, use the [browser version](../README.md) instead.

You need:

- A TulaneAI API key for `claude-haiku-5-5`. **[Get your key first](../tulaneai-keys.md)**, then come back here.
- macOS 13 or later, Windows 10 or later, or a recent Linux version.
- Permission to install software. If Tulane manages your computer and blocks a step, contact the AI Center.

You will paste commands into a **terminal**, a window for typing commands. Paste one block at a time, press Enter, and wait for it to finish.

**Go to your system:** [Mac](#mac) | [Windows](#windows) | [Linux](#linux)

## Mac

**1. Open Terminal.** Press Cmd+Space, type `Terminal`, and press Enter.

**2. Install Claude Code.** It may show no progress for a minute or two.

```sh
curl -fsSL https://claude.ai/install.sh | bash
```

**3. Save your API key in the Mac's Keychain.** Run this, paste your key when asked, and press Enter. It asks twice. Nothing appears as you paste, which is normal.

```sh
security add-generic-password -U -a "$USER" -s nebulaone-key -w
```

**4. Add the `claude-nebula` command.** Paste this whole block:

```sh
cat >> ~/.zshrc <<'END'

# Claude Code through Tulane's NebulaOne gateway
export PATH="$HOME/.local/bin:$PATH"
claude-nebula() {
  (
    export ANTHROPIC_BASE_URL="https://apim-n1ai-use-c0e703de6.azure-api.net/anthropic"
    export ANTHROPIC_API_KEY="$(security find-generic-password -a "$USER" -s nebulaone-key -w)"
    export ANTHROPIC_MODEL="claude-haiku-5-5"
    export ANTHROPIC_DEFAULT_HAIKU_MODEL="claude-haiku-5-5"
    export ANTHROPIC_DEFAULT_SONNET_MODEL="claude-haiku-5-5"
    export ANTHROPIC_DEFAULT_OPUS_MODEL="claude-haiku-5-5"
    claude "$@"
  )
}
END
```

**5. Close Terminal and open it again,** then continue to [Test it](#test-it).

## Windows

**1. Open PowerShell.** Click Start, type `PowerShell`, and press Enter. The line where you type should begin with `PS`.

**2. Install Claude Code.** It may show no progress for a minute or two.

```powershell
irm https://claude.ai/install.ps1 | iex
```

**3. Save your API key in an encrypted file.** Run this, paste your key when asked, and press Enter. Only your Windows account on this computer can decrypt the file.

```powershell
Read-Host "Paste your TulaneAI API key" -AsSecureString | ConvertFrom-SecureString | Out-File "$env:USERPROFILE\.nebulaone-key.txt"
```

**4. Let PowerShell load your own settings file.** Windows blocks this by default. The command changes the setting for your account only. If asked to confirm, type `Y`.

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

**5. Add the `claude-nebula` command.** Paste this whole block, then press Enter:

```powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
Add-Content -Path $PROFILE -Value @'

# Claude Code through Tulane's NebulaOne gateway
function claude-nebula {
    $secure = Get-Content "$env:USERPROFILE\.nebulaone-key.txt" | ConvertTo-SecureString
    try {
        $env:ANTHROPIC_API_KEY = (New-Object System.Net.NetworkCredential("", $secure)).Password
        $env:ANTHROPIC_BASE_URL = "https://apim-n1ai-use-c0e703de6.azure-api.net/anthropic"
        $env:ANTHROPIC_MODEL = "claude-haiku-5-5"
        $env:ANTHROPIC_DEFAULT_HAIKU_MODEL = "claude-haiku-5-5"
        $env:ANTHROPIC_DEFAULT_SONNET_MODEL = "claude-haiku-5-5"
        $env:ANTHROPIC_DEFAULT_OPUS_MODEL = "claude-haiku-5-5"
        claude @args
    } finally {
        Remove-Item Env:\ANTHROPIC_* -ErrorAction SilentlyContinue
    }
}
'@
```

**6. Close PowerShell and open it again,** then continue to [Test it](#test-it).

## Linux

These steps assume a desktop with a keyring, such as GNOME or KDE. Servers and some WSL setups have no keyring, so ask the AI Center for help with those.

**1. Install Claude Code and the keyring tool.** The second command is for Ubuntu and Debian.

```bash
curl -fsSL https://claude.ai/install.sh | bash
sudo apt install libsecret-tools
```

**2. Save your API key in the keyring.** Paste your key when asked. Nothing appears as you paste.

```bash
secret-tool store --label="TulaneAI API key" service nebulaone-key account "$USER"
```

**3. Add the `claude-nebula` command.** If you use zsh, change `~/.bashrc` to `~/.zshrc`.

```bash
cat >> ~/.bashrc <<'END'

# Claude Code through Tulane's NebulaOne gateway
export PATH="$HOME/.local/bin:$PATH"
claude-nebula() {
  (
    export ANTHROPIC_BASE_URL="https://apim-n1ai-use-c0e703de6.azure-api.net/anthropic"
    export ANTHROPIC_API_KEY="$(secret-tool lookup service nebulaone-key account "$USER")"
    export ANTHROPIC_MODEL="claude-haiku-5-5"
    export ANTHROPIC_DEFAULT_HAIKU_MODEL="claude-haiku-5-5"
    export ANTHROPIC_DEFAULT_SONNET_MODEL="claude-haiku-5-5"
    export ANTHROPIC_DEFAULT_OPUS_MODEL="claude-haiku-5-5"
    claude "$@"
  )
}
END
```

**4. Close the terminal and open it again,** then continue below.

## Test it

```
claude-nebula -p "Say hello"
```

A short greeting means the installation, key, and gateway all work. If not, see [Problems](#problems).

> **Always type `claude-nebula`, not `claude`.** Plain `claude` does not use the Tulane gateway. It asks you to log in, or uses your personal Claude account if you have one. Buttons in the VS Code extension and the Claude desktop app may do the same, so start from a terminal.

## Run the tutorial

**1. Install Python,** which Claude uses for the analysis. Download it from [python.org](https://www.python.org/downloads/) and run the installer. On Windows, select the option to add Python to PATH if you see it. Linux usually includes Python.

**2. Open a new terminal and install the analysis packages.**

Mac:

```sh
python3 -m pip install pandas scipy matplotlib openpyxl
```

Windows:

```powershell
py -m pip install pandas scipy matplotlib openpyxl
```

Ubuntu or Debian:

```bash
sudo apt install python3-pandas python3-scipy python3-matplotlib python3-openpyxl
```

**3. Download the tutorial.** Get the [ZIP file](https://github.com/tulane-ai-center/claude-demo/archive/refs/heads/main.zip) and unzip it. On Windows, right-click it and choose **Extract All**.

**4. Go to the tutorial folder in your terminal.** Type `cd` and a space, drag the `claude-demo-main` folder onto the terminal window, and press Enter. Use the folder that directly contains `sample_data`.

**5. Start Claude.**

```
claude-nebula
```

The first time, if it asks whether to use the API key it found, choose **Yes**. You may need the arrow keys, because "No" can be selected first. If it asks whether you trust the folder, choose **Yes**.

**6. Follow [Try it](../README.md#try-it)** in the main guide. Type `/exit` when you are done.

To have Claude search PubMed or download World Bank data, see the [MCP guide](../mcp/README.md).

## Using your own data

Claude can read files in the folder where you start it, and what it reads is sent through the gateway to the AI model. Using the Tulane gateway does not by itself approve a dataset for AI use. Before starting Claude in a folder with research data:

- Check your IRB protocol and Tulane's data classification rules, including whether the data must be de-identified first.
- Do not use identifiable student records, protected health information, or other restricted data without approval.
- Make a new folder containing only a copy of the files you need.

If you are unsure, ask the AI Center first.

## Problems

**`claude-nebula` is not found.** Open a new terminal window. If that does not help, repeat the step that adds the command.

**`claude` is not found.** Open a new terminal window and run `claude --version`. If it still fails, see Anthropic's [installation troubleshooting](https://code.claude.com/docs/en/troubleshoot-install).

**Windows says running scripts is disabled.** Repeat Windows step 4, then open a new PowerShell window. If it still fails, your computer's administrator may control this setting.

**You see a 401 error, or the test hangs for several minutes.** The key is probably mistyped, or its access profile is not `claude-haiku-5-5` (see [Get your key](../tulaneai-keys.md)). Repeat the step that saves it, which replaces the old one, and test again.

**Claude asks you to log in.** Press Ctrl+C twice to exit, and make sure you typed `claude-nebula`. If you did, your key may not have been saved, so repeat that step.

**You answered "No" to using the API key.** Type `/config` inside Claude Code and turn on the setting for using a custom API key.

For anything else, email `tulaneai@tulane.edu`. Include the error message, but never your key.

## Remove it

To remove Claude Code, follow Anthropic's [uninstall steps](https://code.claude.com/docs/en/setup#uninstall-claude-code). To delete your saved key:

- **Mac:** `security delete-generic-password -a "$USER" -s nebulaone-key`
- **Windows:** `Remove-Item "$env:USERPROFILE\.nebulaone-key.txt"`
- **Linux:** `secret-tool clear service nebulaone-key account "$USER"`

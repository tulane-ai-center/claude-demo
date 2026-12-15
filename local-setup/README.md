# Set up Claude Code on your own computer

One command installs everything and connects it to TulaneAI. You then start Claude by typing `claude-tulane`. To try Claude without installing anything, use the [browser version](../README.md).

## 1. Get your key

[Create a TulaneAI API key](../tulaneai-keys.md) with the access profile `claude-haiku-5-5`, and copy it.

## 2. Run the setup command

### Mac

Press Cmd+Space, type `Terminal`, and press Enter. Paste this and press Enter:

```sh
curl -fsSL https://raw.githubusercontent.com/tulane-ai-center/claude-demo/main/local-setup/setup.sh | bash
```

### Windows

Click Start, type `PowerShell`, and press Enter. Paste this and press Enter:

```powershell
irm https://raw.githubusercontent.com/tulane-ai-center/claude-demo/main/local-setup/setup.ps1 | iex
```

### Linux

On Ubuntu or Debian, first run `sudo apt install curl libsecret-tools`. Then use the Mac command. This needs a desktop with a password keyring, such as GNOME or KDE.

**Paste your key when asked.** On a Mac or Linux, nothing appears as you paste, which is normal. Setup takes a few minutes and ends with **SETUP COMPLETE**.

## 3. Start Claude

Open a new terminal window and run:

```
cd ~/claude-demo
claude-tulane
```

The first time, if Claude asks whether you trust the folder, choose **Yes**. If it asks whether to use the API key it found, use the up arrow to choose **Yes**, because "No" is selected first.

Now follow [Try it](../README.md#try-it) in the main guide. To have Claude search PubMed or download World Bank data, see the [MCP guide](../mcp/README.md).

## `claude-tulane` or `claude`?

| Command | What it uses |
|---|---|
| `claude-tulane` | TulaneAI, with your Tulane key |
| `claude` | Your personal Claude account, if you have one |

Use `claude-tulane` for Tulane work. Setup does not change how plain `claude` works. Buttons in the VS Code extension and the Claude desktop app do not use `claude-tulane`, so start it from a terminal.

The browser workspace is different: both commands use TulaneAI there.

## Using your own data

In the terminal, go to the folder with your files (`cd`, a space, then drag the folder onto the window) and run `claude-tulane`. Claude can read the files there, and what it reads is sent through TulaneAI to the AI model.

Using TulaneAI does not by itself approve a dataset for AI use. Before you start:

- Check your IRB protocol and Tulane's data classification rules, including whether the data must be de-identified first.
- Do not use identifiable student records, protected health information, or other restricted data without approval.
- Make a new folder containing only a copy of the files you need.

If you are unsure, ask the AI Center first.

Then describe your data and preferences in a [CLAUDE.md file](../README.md#give-claude-standing-instructions), which Claude reads each time you start it in that folder.

## Problems

**Change your key.** Run the setup command again and answer `n` when it offers the saved key.

**Setup says your key was not accepted.** Copy the key again. Make sure its access profile is `claude-haiku-5-5`.

**`claude-tulane` is not found.** Open a new terminal window. If that does not help, run the setup command again.

**Claude asks you to log in.** Press Ctrl+C twice, and make sure you typed `claude-tulane`. If you did, run the setup command again.

**Windows blocks the setup command.** Your computer may have rules set by Tulane IT. Contact the AI Center.

For anything else, email `tulaneai@tulane.edu`. Include the error message, but never your key.

## What setup does

You can read the scripts first: [setup.sh](setup.sh) for Mac and Linux, [setup.ps1](setup.ps1) for Windows. They:

1. Check your key with TulaneAI and save it in the Mac Keychain, the Linux keyring, or a file encrypted by Windows.
2. Install Claude Code, if you do not have it.
3. Add the `claude-tulane` command in the `.local/bin` folder in your home folder, and add that folder to your PATH. Each time you run it, it marks your TulaneAI key as approved in Claude Code's settings and starts Claude in the mode that asks before running code or changing files.
4. Install Python and data analysis packages in `.claude-tulane` in your home folder, separate from any Python you already have.
5. Download this tutorial to `claude-demo` in your home folder, unless that folder exists.

## Remove it

**Mac**

```sh
rm -rf ~/.claude-tulane ~/.local/bin/claude-tulane
security delete-generic-password -a "$USER" -s nebulaone-key
```

**Windows**

```powershell
Remove-Item -Recurse -Force "$HOME\.claude-tulane", "$HOME\.local\bin\claude-tulane.cmd", "$HOME\.nebulaone-key.txt"
```

**Linux**

```sh
rm -rf ~/.claude-tulane ~/.local/bin/claude-tulane
secret-tool clear service nebulaone-key account "$USER"
```

This leaves Claude Code itself installed. To remove that too, follow Anthropic's [uninstall steps](https://code.claude.com/docs/en/setup#uninstall-claude-code).

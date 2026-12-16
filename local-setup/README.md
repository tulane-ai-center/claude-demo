# Use the Claude command line with TulaneAI

One command installs everything and connects it to TulaneAI. You then start Claude by typing `claude-tulane`. If you would rather not use a terminal, use the [desktop app](../README.md#1-use-the-claude-desktop-app). To try Claude without installing anything, use [Codespaces](../codespaces.md).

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

Use `claude-tulane` for Tulane work. Setup does not change how plain `claude` works. Buttons in the VS Code extension do not use `claude-tulane`, so start it from a terminal. The Claude desktop app has [its own TulaneAI settings](../README.md#1-use-the-claude-desktop-app).

Codespaces is different: both commands use TulaneAI there.

## Using your own data

This section applies to both the command line and the desktop app. Claude can read the files in the folder you open, and what it reads is sent through TulaneAI to the AI model.

Using TulaneAI does not by itself approve a dataset for AI use. Before you start:

- Check your IRB protocol and Tulane's data classification rules, including whether the data must be de-identified first.
- Do not use identifiable student records, protected health information, or other restricted data without approval.
- Make a new folder containing only a copy of the files you need.

If you are unsure, ask the AI Center first.

To open the folder:

- **Command line:** type `cd` and a space, drag the folder onto the terminal window, and press Enter. Then run `claude-tulane`.
- **Desktop app:** open the **Code** tab (`</>`), choose **Local**, and select the folder.

Then describe your data and preferences in a [CLAUDE.md file](../README.md#give-claude-standing-instructions), which Claude reads each time you start it in that folder.

## Change your key or model

These steps are for `claude-tulane` on your own computer. The desktop app and Codespaces store the key separately, so update it there too if you use them.

**To change the TulaneAI API key.** Run the setup command again. Answer `n` when it offers the saved key, then paste the new one.

Mac or Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/tulane-ai-center/claude-demo/main/local-setup/setup.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/tulane-ai-center/claude-demo/main/local-setup/setup.ps1 | iex
```

**To change the model.** Each TulaneAI key works only with the model in its access profile, so a new model needs a new key.

1. [Create another key](../tulaneai-keys.md), choosing the access profile for the model you want.
2. Run the command for your computer. Replace `NEW-MODEL-NAME` with the model name exactly as the access profile shows it, such as `claude-haiku-5-5`.

   Mac or Linux:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/tulane-ai-center/claude-demo/main/local-setup/setup.sh | sed 's/claude-haiku-5-5/NEW-MODEL-NAME/g' | bash
   ```

   Windows PowerShell:

   ```powershell
   (irm https://raw.githubusercontent.com/tulane-ai-center/claude-demo/main/local-setup/setup.ps1).Replace("claude-haiku-5-5", "NEW-MODEL-NAME") | iex
   ```

3. Answer `n` when it offers the saved key, then paste the new one. Setup tests the key with the new model before saving it.
4. If `claude-tulane` is open, type `/exit` and start it again.

To check the change, type `/status` in `claude-tulane`. It shows the model and the TulaneAI address. Do not switch with `/model`, because that keeps the old key.

Setup saves one key at a time. Keep your other keys in a password manager so you can switch back. To return to Haiku, use the first command in this section with your Haiku key.

## Problems

**Setup says your key was not accepted.** Copy the key again. Make sure its access profile is `claude-haiku-5-5`.

**`claude-tulane` is not found.** Open a new terminal window. If that does not help, run the setup command again.

**Claude asks you to log in.** Press Ctrl+C twice, and make sure you typed `claude-tulane`. If you did, run the setup command again.

**Windows blocks the setup command.** Your computer may have rules set by Tulane IT. Contact the AI Center.

For anything else, email `aicenter@tulane.edu`. Include the error message, but never your key.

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

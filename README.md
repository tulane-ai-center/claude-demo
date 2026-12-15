# Claude Code for data analysis

A hands-on exercise from the Tulane AI for Research Bootcamp. You will ask Claude Code questions about a small dataset in plain English, and it will write and run the analysis code. Everything runs in your web browser, so there is nothing to install.

You need a GitHub account ([sign up free](https://github.com/signup)) and a TulaneAI API key. **[Get your key first](tulaneai-keys.md)**, then come back here.

> **Use only the sample data here.** Files in this workspace are stored on GitHub's servers. Do not upload student records, health information, unpublished research data, or anything else that is not already public. We are using GitHub Codespaces during the bootcamp for ease of configuration; for long term use, you'd want to follow the [local-setup](local-setup/README.md).

## What's in this repo

| Guide | What it covers |
|---|---|
| [Get your TulaneAI API key](tulaneai-keys.md) | Create the key that Claude Code needs. Start here. |
| [Set up in your browser](#set-up) | Open the ready-made workspace in GitHub Codespaces |
| [Try it](#try-it) | Analyze a sample dataset with Claude |
| [Give Claude standing instructions](#give-claude-standing-instructions) | Use a `CLAUDE.md` file to describe your data and preferences |
| [Connect PubMed and World Bank](mcp/README.md) | Let Claude search biomedical papers and download country data |
| [Set up on your own computer](local-setup/README.md) | Install Claude Code on Mac, Windows, or Linux for long-term use |
| [Sample data](sample_data/README.md) | Column descriptions for the made-up faculty survey |
| [Problems](#problems) | Fixes for common setup errors |
| [Change your key or model](#change-your-key-or-model-on-your-own-computer) | Switch `claude-tulane` to a new key or a different model on your own computer |
| [Use the Claude desktop app](#use-the-claude-desktop-app-with-tulaneai) | Connect the Claude app on your computer to TulaneAI |

## Set up

1. **[Open the workspace setup page](https://codespaces.new/tulane-ai-center/claude-demo)** and sign in to GitHub if asked.
2. Find the box labeled **ANTHROPIC_API_KEY** near the bottom and paste in your key. GitHub stores it encrypted in your own account. If there is no box, see [Problems](#problems).
3. Click **Create codespace**. The first start takes a few minutes. When it finishes, you will see a file list on the left and a terminal (a panel for typing commands) at the bottom.
4. Click in the terminal, type `claude-tulane`, and press Enter.
5. Claude Code asks a few questions the first time:
   - If it asks for a color theme, press Enter.
   - If it asks whether you trust this folder, choose **Yes**.
6. You can confirm that this version of claude is talking to TulaneAI
   - type `/config` and press Enter
   - navigate to `Status` at the top
   - you should see `Anthropic base URL` has a value like `https...azure-api.net/anthropic`

Never paste your key into a file or into the conversation with Claude.

## Try it

`sample_data/faculty_research_survey.csv` has made-up survey answers from 60 imaginary faculty members. Its columns are described in [sample_data/README.md](sample_data/README.md).

Type these requests one at a time. Claude asks permission before it runs code or changes a file. Read what it plans to do, then approve it.

**Look at the data**

> Look at sample_data/faculty_research_survey.csv. What columns does it have, how many rows are there, and is any data missing?

**Summarize it**

> Give me summary statistics for hours_per_week_research and satisfaction_score, split by whether the person uses AI tools.

**Make a chart**

> Make a bar chart comparing average satisfaction_score for AI tool users and non-users, with error bars. Save it as a PNG.

Click the new PNG in the file list to see it. If something is unclear, tell Claude what to change.

**Test a question**

> Is the difference in hours_per_week_research between AI tool users and non-users statistically significant? Explain which test you chose and check its assumptions.

**Check the answer**

> Show me the code you ran. What could make this result misleading?

Claude can make mistakes while sounding confident. Check the code and numbers before relying on them.

**Go further**

To have Claude search PubMed or download World Bank data, follow the [MCP guide](mcp/README.md).

## Give Claude standing instructions

`CLAUDE.md` is a plain text file of instructions for Claude. Claude reads it at the start of every conversation in that folder, so you do not have to repeat yourself. [This repo's CLAUDE.md](CLAUDE.md) tells Claude to explain things in plain language, show its code, and never invent data.

In your own projects, use it for things Claude cannot work out from the files:

- **Your data:** what one row represents, what the columns mean, and codes such as 999 for "no answer"
- **Your question:** what you are studying, and which claims the data cannot support
- **Your rules:** for example, "Ask me before dropping any rows"

Claude can write the first draft. In your project folder, ask:

> Help me write a CLAUDE.md for this project. Ask me about my data, my research question, and how I want you to work, one question at a time. Then save the file.

Read the draft and correct it. To use it, type `/exit` and start Claude again. Keep it short, and leave out passwords, API keys, and confidential details, because its contents are sent to the AI model each time.

Claude usually follows these instructions but can miss one, so still check its work.

## When you finish

- **Leave Claude:** type `/exit`.
- **Keep a file:** right-click it in the file list and choose **Download**.
- **Stop the workspace:** go to [github.com/codespaces](https://github.com/codespaces), click **...** next to it, and choose **Stop codespace**. GitHub gives personal accounts a monthly allowance of free hours, and a stopped workspace does not use them.
- **Come back later:** open it from that same page. GitHub eventually deletes workspaces that go unused, so download anything you want to keep.

## Problems

**There was no box for the key, or Claude asks you to log in.** Do not log in with a personal Claude account. Instead:

1. Go to [github.com/settings/codespaces](https://github.com/settings/codespaces) and click **New secret**.
2. Name it `ANTHROPIC_API_KEY` and paste your key as the value.
3. Under repository access, select `tulane-ai-center/claude-demo`, then save.
4. Stop your workspace as described above, and open it again.

**Claude reports an authentication or 401 error, or your first request hangs for several minutes.** The key is probably incomplete or mistyped, or its access profile is not `claude-haiku-5-5` (see [Get your key](tulaneai-keys.md)). Update it on the same settings page, then stop and reopen the workspace.

**Claude asks whether to use the API key it found, or says "Not logged in."** Use the up arrow to choose **Yes**, because "No" is selected first. If you already answered "No," type `/exit` and start it again with `claude-tulane`, which approves your key for you.

**`claude-tulane` is "not found."** Setup may still be running. Wait a minute, open a new terminal from the menu (**Terminal > New Terminal**), and try again. If you created your workspace before this command was added, type `claude` instead. In this workspace, both use TulaneAI.

For anything else, ask a bootcamp instructor or email `tulaneai@tulane.edu`.

## Change your key or model on your own computer

These steps are for `claude-tulane` installed with the [local setup guide](local-setup/README.md), not for GitHub Codespaces.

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

1. [Create another key](tulaneai-keys.md), choosing the access profile for the model you want.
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

## Use the Claude desktop app with TulaneAI

The Claude desktop app can also use your TulaneAI key. Its settings are separate from `claude-tulane`, so you can use either one or both. You need the [Claude desktop app](https://claude.com/download) and a [TulaneAI key](tulaneai-keys.md).

1. Open the app. You do not need to sign in. In the menu bar (on Windows, the **☰** menu at the top left), choose **Help > Troubleshooting > Enable Developer Mode**.
2. Choose **Developer > Configure Third-Party Inference…**.
3. Under **Connection**, enter these settings:

   | Field | Value |
   |---|---|
   | Inference provider | **Gateway** |
   | Credential kind | **Static API key** |
   | Gateway base URL | `https://apim-n1ai-use-c0e703de6.azure-api.net/anthropic` |
   | Gateway API key | Your TulaneAI key |
   | Gateway auth scheme | **x-api-key** (the default, Bearer, does not work with TulaneAI) |

4. In **Model list**, add `claude-haiku-5-5`, or the model in your key's access profile. The app cannot look up TulaneAI's models itself.
5. Click **Test connection**. If it fails, check the key, the auth scheme, and the model name.
6. Click **Apply Changes** and restart the app when asked.
7. On the sign-in screen, choose the option that uses the settings you entered, not the Anthropic sign-in.

These settings apply to the whole app, not only its Code tab. Chats from a personal Claude account are kept separately and will not appear. To return to that account, choose the Anthropic sign-in on the sign-in screen.

If you change your TulaneAI key later, update it here as well as in `claude-tulane`. Menu names can change between app versions. Anthropic's [setup guide](https://claude.com/docs/third-party/claude-desktop/in-app-configuration) has the current ones.

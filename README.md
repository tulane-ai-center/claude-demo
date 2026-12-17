# Use Claude with TulaneAI

A hands-on guide from the Tulane AI for Research Bootcamp. You will connect Claude to TulaneAI, then ask it questions about a small dataset in plain English. Claude writes and runs the analysis code.

**First, [get your TulaneAI API key](tulaneai-keys.md).** Every option below needs one. Never paste it into a conversation with Claude or save it in a project file.

Then choose one way to run Claude:

| Option | Choose it if |
|---|---|
| [1. Claude desktop app](#1-use-the-claude-desktop-app) | You are new to this. **Start here.** |
| [2. Claude command line](#2-use-the-claude-command-line) | You are comfortable typing commands in a terminal, or want to learn |
| [3. GitHub Codespaces](codespaces.md) (separate guide) | You are not ready to put Claude on your laptop. It runs on a remote server, in your web browser. |

Once Claude is running, go to [Try it](#try-it).

## 1. Use the Claude desktop app

### Connect the app to TulaneAI

1. [Download the Claude desktop app](https://claude.com/download), install it, and open it. You do not need to sign in.
2. In the menu bar (on Windows, the **☰** menu at the top left), choose **Help > Troubleshooting > Enable Developer Mode**.
3. Choose **Developer > Configure Third-Party Inference…**.
4. Under **Connection**, enter these settings:

   | Field | Value |
   |---|---|
   | Inference provider | **Gateway** |
   | Credential kind | **Static API key** |
   | Gateway base URL | `https://apim-n1ai-use-c0e703de6.azure-api.net/anthropic` |
   | Gateway API key | Your TulaneAI key |
   | Gateway auth scheme | **x-api-key** (the default, Bearer, does not work with TulaneAI) |

5. In **Model list**, add `claude-haiku-5-5`, or the model in your key's access profile.
6. Click **Test connection**. If it fails, check the key, the auth scheme, and the model name.
7. Click **Apply Changes** and restart the app when asked.
8. On the sign-in screen, choose the option that uses the settings you entered, not the Anthropic sign-in.

Menu names can change between versions. Anthropic's [setup guide](https://claude.com/docs/third-party/claude-desktop/in-app-configuration) has the current ones.

### Chat window or Code window?

The app has two tabs at the top of the sidebar. If you see only icons, **Code** is the one marked **`</>`**. Both use TulaneAI, but they work with your files differently:

| | Chat window (the **Claude** tab) | Code window (the **Code** tab, `</>`) |
|---|---|---|
| **Which files Claude sees** | None, until you attach a file or folder | The project folder you choose, including its subfolders |
| **Where its code runs** | In a sandbox, a virtual computer kept separate from yours | Directly on your computer, with the programs installed there, such as Python or R |
| **Where results go** | In the conversation, or in a folder you attached | In your project folder, like any other file you save |
| **Good for** | Questions, drafting, and reading a few documents | Data analysis, and projects with many files or scripts |

**Use the Code window for this tutorial.**

Because the Code window works on your real files, Claude can change or delete them. Keep it in **Manual** mode, which asks before Claude edits a file or runs a command, and work on a copy of anything important. Choosing a folder tells Claude where to work, but it does not lock Claude in: a command you approve can reach files elsewhere on your computer.

In either window, what Claude reads is sent through TulaneAI to the AI model. "Local" describes where the files and code are, not where the model runs.

### Open the tutorial folder

1. [Download this tutorial](https://github.com/tulane-ai-center/claude-demo/archive/refs/heads/main.zip) and unzip it. On Windows, right-click the file and choose **Extract All**.
2. In the app, click the **Code** tab (`</>`).
3. In the row under the message box, choose **Local**, then click the project folder control and open the unzipped `claude-demo-main` folder. If Claude asks whether you trust the folder, choose **Yes**.
4. Set the permission mode to **Manual**.
5. If you do not already use Python for data analysis, send this request first:

   > Check whether this computer has Python with pandas, scipy, and matplotlib. If anything is missing, explain what you need to install and help me install it.

Now go to [Try it](#try-it).

### Switch between TulaneAI and a personal Claude account

If you also have your own Claude account, sign out of the app, then choose how to sign back in:

- **TulaneAI:** choose the option that uses your gateway settings.
- **Your Claude account:** choose the Anthropic sign-in and log in as usual.

The choice applies to the whole app, both the chat and Code windows. Each account keeps its own history, so your personal chats do not appear while you are using TulaneAI. They come back when you switch.

**Developer > Configure Third-Party Inference…** shows your saved TulaneAI settings even while you are using your personal account. That is normal. You do not need to change or delete them to switch.

### Change your key or model

Enter the new key or model in **Developer > Configure Third-Party Inference…**, then click **Apply Changes**. If the **Developer** menu is missing, choose **Help > Troubleshooting > Enable Developer Mode** again. Each key works only with the model in its access profile.

## 2. Use the Claude command line

This is the same Claude Code that runs in the desktop app's Code window, but you type in a terminal. One command installs Claude Code and Python, connects them to TulaneAI, and downloads this tutorial.

1. Open a terminal and run the command for your computer. Paste your key when asked.

   **Mac** (press Cmd+Space, type `Terminal`, and press Enter):

   ```bash
   curl -fsSL https://raw.githubusercontent.com/tulane-ai-center/claude-demo/main/local-setup/setup.sh | bash
   ```

   **Windows** (click Start, type `PowerShell`, and press Enter):

   ```powershell
   irm https://raw.githubusercontent.com/tulane-ai-center/claude-demo/main/local-setup/setup.ps1 | iex
   ```

2. When you see **SETUP COMPLETE**, open a new terminal window and run:

   ```
   cd ~/claude-demo
   claude-tulane
   ```

Always start it with `claude-tulane`. Plain `claude` uses a personal Claude account instead of TulaneAI.

Claude works in the folder where you start it, with the same access to your files as the desktop app's Code window.

The [command line guide](local-setup/README.md) covers Linux, changing your key or model, fixing problems, and removing it.

## Try it

`sample_data/faculty_research_survey.csv` has made-up survey answers from 60 imaginary faculty members. Its columns are described in [sample_data/README.md](sample_data/README.md).

Start Claude in this folder using any of the three options above, then type these requests one at a time. Claude asks permission before it runs code or changes a file. Read what it plans to do, then approve it.

**Look at the data**

> Look at sample_data/faculty_research_survey.csv. What columns does it have, how many rows are there, and is any data missing?

**Summarize it**

> Give me summary statistics for hours_per_week_research and satisfaction_score, split by whether the person uses AI tools.

**Make a chart**

> Make a bar chart comparing average satisfaction_score for AI tool users and non-users, with error bars. Save it as a PNG.

Open the new PNG from the project folder to see it. If something is unclear, tell Claude what to change.

**Test a question**

> Is the difference in hours_per_week_research between AI tool users and non-users statistically significant? Explain which test you chose and check its assumptions.

**Check the answer**

> Show me the code you ran. What could make this result misleading?

Claude can make mistakes while sounding confident. Check the code and numbers before relying on them.

**Go further**

To have Claude search PubMed or download World Bank data, follow the [MCP guide](mcp/README.md). Its steps use `claude-tulane`, so they are for options 2 and 3.

## Give Claude standing instructions

`CLAUDE.md` is a plain text file of instructions for Claude. Claude reads it at the start of every conversation in that folder, so you do not have to repeat yourself. [This repo's CLAUDE.md](CLAUDE.md) tells Claude to explain things in plain language, show its code, and never invent data.

In your own projects, use it for things Claude cannot work out from the files:

- **Your data:** what one row represents, what the columns mean, and codes such as 999 for "no answer"
- **Your question:** what you are studying, and which claims the data cannot support
- **Your rules:** for example, "Ask me before dropping any rows"

Claude can write the first draft. In your project folder, ask:

> Help me write a CLAUDE.md for this project. Ask me about my data, my research question, and how I want you to work, one question at a time. Then save the file.

Read the draft and correct it. To use it, start a new session in the same folder. Keep it short, and leave out passwords, API keys, and confidential details, because its contents are sent to the AI model each time.

Claude usually follows these instructions but can miss one, so still check its work.

## Use your own data

Using TulaneAI does not by itself approve a dataset for AI use. Before opening your own files with option 1 or 2, read [Using your own data](local-setup/README.md#using-your-own-data). Do not put your own research data in Codespaces.

## Get help

Ask a bootcamp instructor or email `aicenter@tulane.edu`. Include the error message, but never your key.

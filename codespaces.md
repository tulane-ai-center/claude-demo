# Run Claude in GitHub Codespaces

Codespaces runs Claude on a remote server, and you use it in your web browser. Nothing is installed on your laptop, and Claude cannot see your laptop's files. It is useful if you are not ready to install Claude on your laptop. For long-term use, choose the [desktop app](README.md#1-use-the-claude-desktop-app) or the [command line](README.md#2-use-the-claude-command-line).

You need a [free GitHub account](https://github.com/signup) and a [TulaneAI API key](tulaneai-keys.md).

> **Use only the sample data here.** Files in this workspace are stored on GitHub's servers. Do not upload student records, health information, unpublished research data, or anything else that is not already public.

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

Now follow [Try it](README.md#try-it) in the main guide. Files that Claude creates appear in the file list on the left. Click one to open it.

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

For anything else, ask a bootcamp instructor or email `aicenter@tulane.edu`.

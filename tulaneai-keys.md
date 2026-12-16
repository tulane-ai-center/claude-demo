# Get your TulaneAI API key

An API key is a long password that lets Claude use AI models through your TulaneAI account. You need one for every option in the [main guide](README.md).

1. Go to [tulaneai.tulane.edu](https://tulaneai.tulane.edu) and log in.
2. Click your name in the lower-left panel.
3. Click **Settings**.
4. Click **API Projects**.
5. Click **New API Project**.
6. Fill in the project:
   - **Name:** anything you like, such as `claude-code-haiku`.
   - **Access profile:** choose `claude-haiku-5-5`.
7. Create the project and copy its API key. Keep the page open until you have pasted the key into the setup guide you are following.

If you do not see **API Projects**, email `tulaneai@tulane.edu`.

## Why Haiku?

Haiku costs less than Sonnet, so it is a good choice while you are learning and testing. Sonnet is better suited to harder work, such as a long analysis with many steps.

Each key works only with the model in its access profile. The guides here are set up for Haiku, so a Sonnet key will not work with them as written. To switch later, create a second API project with a Sonnet access profile, then replace both the saved key and every `claude-haiku-5-5` in your setup with the Sonnet profile's model name. The AI Center can help with this.

## Keep your key private

Anyone who has your key can use AI models through your account. Do not email it, post it, save it in a project file, or paste it into a conversation with Claude. The setup guides show where to store it. If someone else may have seen it, delete the API Project from TulaneAI.

## Next step

- [Use the Claude desktop app](README.md#1-use-the-claude-desktop-app) (start here if you are new)
- [Use the Claude command line](README.md#2-use-the-claude-command-line)
- [Use GitHub Codespaces](codespaces.md), with nothing to install

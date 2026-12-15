# Connect Claude to PubMed and the World Bank

An **MCP server** gives Claude a way to look things up in an outside source. This guide adds two:

| Server | What Claude can do with it |
|---|---|
| PubMed | Search biomedical literature and read abstracts |
| World Bank | Find and download country data, such as population and GDP |

Both are free and need no account or extra key. The steps are the same in the browser workspace and on your own computer. Set up Claude Code first, using the [browser guide](../README.md) or the [local guide](../local-setup/README.md).

## 1. Ask Claude to install them

Start `claude-tulane` and paste this request:

> Install these two MCP servers for me at user scope, using `claude-tulane mcp add` with HTTP transport: pubmed at https://pubmed.mcp.claude.com/mcp and worldbank at https://maimcpext.worldbank.org/ext/data360/mcp. Then tell me how to restart.

Claude asks permission before it runs each command. Check that the web addresses match the ones above, then approve. "User scope" makes the servers available in all your folders.

When you add other servers, give Claude the exact address from the provider's own website. A server can see whatever Claude sends to it, so do not let Claude guess which one to use.

<details>
<summary>Prefer to type the commands yourself?</summary>

Type `/exit` to leave Claude, then run these in the regular terminal:

```
claude-tulane mcp add --scope user --transport http pubmed https://pubmed.mcp.claude.com/mcp
claude-tulane mcp add --scope user --transport http worldbank https://maimcpext.worldbank.org/ext/data360/mcp
```

Each should report that it added a server.

</details>

## 2. Restart Claude

> **Claude will not see the new servers until you restart it.** It loads them when it starts, and it cannot restart itself. If Claude is open in other windows, restart it there too.

Type `/exit`, then run:

```
claude-tulane --continue
```

`--continue` returns you to your last conversation. Leave it off to start a new one.

## 3. Check the connection

Inside Claude, type:

```
/mcp
```

`pubmed` and `worldbank` should both be listed as connected. Press Esc to close the list.

The first time Claude uses one of these servers, it asks permission. Check that the request makes sense, then approve it.

## Example 1: Find scoping reviews in PubMed

> Use PubMed to find scoping reviews about AI in healthcare published in the past three years in reputable journals. Pick the 10 most relevant. Make a table with the title, journal, year, main finding, and DOI link. Tell me the exact search you used and how you decided which journals were reputable.

**Check the results:**

- **Journal choice.** PubMed does not rate journals, so "reputable" is Claude's judgment. For a real review, give it your own rule, such as a list of journals.
- **Papers.** Open several DOI links. Confirm that each paper exists, is a scoping review, and says what the table claims.
- **Coverage.** Claude picks from a longer list of matches, and a different search would find different papers. This is a starting point, not a systematic search.

**Try next:**

> Which topics do these reviews cover most, and which are missing? Cite the papers behind each point.

## Example 2: Plot World Bank data

> Use the World Bank server to get total population and GDP in constant 2015 US dollars for Germany, Spain, and Poland from 2000 to 2024. Plot the percent change since 2000, with population in one panel and GDP in the other, and one line per country. Save the chart as a PNG and the data as a CSV. Tell me which indicators you used.

Using percent change lets you compare countries of different sizes. Constant dollars remove the effect of inflation.

**Check the results:** the 2024 values should be close to these. The World Bank revises its data, so small differences are normal.

| Country | Population change, 2000 to 2024 | GDP change, 2000 to 2024 |
|---|---|---|
| Germany | +1.6% | +27% |
| Spain | +20.4% | +46% |
| Poland | -4.4% | +132% |

If yours are far off, ask Claude whether it used `Population, total` (`SP_POP_TOTL`) and `GDP (constant 2015 US$)` (`NY_GDP_MKTP_KD`).

**Try next:**

> Make the same chart using GDP per capita. How does the comparison between Spain and Poland change?

## What gets sent out

When Claude uses a server, its search terms go to the organization running it: Anthropic for this PubMed server and the World Bank for the other. Those requests do not pass through the TulaneAI gateway. Do not include patient details, unpublished findings, or other confidential information in requests that use them.

To connect Claude to other sources, see [Find more MCP servers](#find-more-mcp-servers).

## Problems

**Claude says it cannot access PubMed or the World Bank.** Type `/exit`, restart Claude, and check `/mcp` again. If the servers are connected, name the one you want in your request, as in "Use PubMed to...".

**A server is missing from `/mcp`.** Type `/exit` and run `claude-tulane mcp list`. If the server is not there, repeat step 1 and restart.

**A server is listed but failed to connect.** It may be temporarily down, or your network may block it. Try again in a few minutes.

**It says the server already exists.** It is already installed. Continue to step 2.

**The servers disappeared from your browser workspace.** This happens if the workspace is rebuilt or you create a new one. Repeat steps 1 and 2.

**To remove them,** run these in the regular terminal:

```
claude-tulane mcp remove --scope user pubmed
claude-tulane mcp remove --scope user worldbank
```

For anything else, email `tulaneai@tulane.edu`.

## Find more MCP servers

Start with Anthropic's directory. Try the others if it does not have what you need.

| List | Good for |
|---|---|
| [Anthropic's connector directory](https://claude.com/marketplace/connectors-plugins) | Servers that Anthropic has reviewed |
| [GitHub MCP Registry](https://github.com/mcp) | Finding servers along with their source code |
| [Official MCP Registry](https://registry.modelcontextprotocol.io/) | The widest search. Anyone can publish here, so check each server yourself |

Some servers can read or change your files and accounts. Before you install one, check:

- **Who runs it.** Prefer a server run by the organization that owns the data.
- **How it installs.** Look for a web address, often labeled "remote" or "HTTP." You can install those with the request in [step 1](#1-ask-claude-to-install-them), using the new name and address. Other servers install software on your computer, which takes more setup and more trust.
- **Whether it needs an account.** Some require a login or a paid plan. If yours needs a login, restart Claude, type `/mcp`, and sign in from there.
- **What it can do.** A server that only looks things up is safer than one that can send email or change files.
- **What data you will use with it.** What Claude sends to a server does not go through TulaneAI. Check Tulane's data rules before using one with anything that is not public.

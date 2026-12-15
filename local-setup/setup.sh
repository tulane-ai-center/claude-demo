#!/usr/bin/env bash
# Sets up the `claude-tulane` command on a Mac or Linux computer.
# It does not change the regular `claude` command or your Claude settings.
# Safe to run again, for example to replace your API key.

BASE_URL="https://apim-n1ai-use-c0e703de6.azure-api.net/anthropic"
MODEL="claude-haiku-5-5"
KEY_NAME="nebulaone-key"
APP_DIR="$HOME/.claude-tulane"
BIN_DIR="$HOME/.local/bin"
DEMO_DIR="$HOME/claude-demo"
DEMO_URL="https://github.com/tulane-ai-center/claude-demo/archive/refs/heads/main.tar.gz"

say()  { printf '\n==> %s\n' "$*"; }
warn() { printf '\nNOTE: %s\n' "$*"; }
die()  { printf '\nSETUP STOPPED: %s\n' "$*" >&2; exit 1; }

read_saved_key() {
  if [ "$OS" = Darwin ]; then
    security find-generic-password -a "$USER" -s "$KEY_NAME" -w 2>/dev/null
  else
    secret-tool lookup service "$KEY_NAME" account "$USER" 2>/dev/null
  fi
}

# The key goes through standard input so it never appears in the process list.
save_key() {
  if [ "$OS" = Darwin ]; then
    printf 'add-generic-password -U -a "%s" -s "%s" -w "%s"\n' "$USER" "$KEY_NAME" "$1" | security -i >/dev/null
  else
    printf '%s' "$1" | secret-tool store --label="TulaneAI API key" service "$KEY_NAME" account "$USER"
  fi
  [ "$(read_saved_key)" = "$1" ]
}

# Sends a one-word request and prints the HTTP status code.
check_key() {
  printf 'header = "x-api-key: %s"\n' "$1" | curl -sS -K - -m 60 -o /dev/null -w '%{http_code}' \
    -H 'anthropic-version: 2023-06-01' -H 'content-type: application/json' \
    -d "{\"model\":\"$MODEL\",\"max_tokens\":1,\"messages\":[{\"role\":\"user\",\"content\":\"hi\"}]}" \
    "$BASE_URL/v1/messages" 2>/dev/null
}

get_key() {
  local key answer status tries=0
  key="$(read_saved_key)"
  if [ -n "$key" ]; then
    printf '\nA TulaneAI key is already saved on this computer. Use it? [Y/n] ' >/dev/tty
    read -r answer </dev/tty
    case "$answer" in [Nn]*) key="" ;; esac
  fi
  while :; do
    if [ -z "$key" ]; then
      tries=$((tries + 1))
      [ "$tries" -le 3 ] || die "No working key after three tries. See https://github.com/tulane-ai-center/claude-demo/blob/main/tulaneai-keys.md"
      stty -echo </dev/tty
      printf '\nPaste your TulaneAI API key and press Enter (nothing will appear): ' >/dev/tty
      read -r key </dev/tty
      stty echo </dev/tty
      printf '\n' >/dev/tty
      key="$(printf '%s' "$key" | tr -d '[:space:]')"
      case "$key" in
        ''|*[!A-Za-z0-9._-]*) warn "That does not look like a key. Copy it again and retry."; key=""; continue ;;
      esac
    fi
    say "Checking your key"
    status="$(check_key "$key")"
    case "$status" in
      200|429) break ;;
      401) warn "TulaneAI did not accept that key."; key="" ;;
      000) die "Could not reach TulaneAI. Check your internet connection and run this again." ;;
      *) die "TulaneAI returned error $status. Make sure your key's access profile is $MODEL, then run this again." ;;
    esac
  done
  save_key "$key" || die "Could not save your key in this computer's password storage."
  echo "Your key works and is saved."
}

install_claude() {
  if PATH="$PATH:$BIN_DIR" command -v claude >/dev/null 2>&1; then
    say "Claude Code is already installed"
    return
  fi
  say "Installing Claude Code (this can take a few minutes)"
  curl -fsSL https://claude.ai/install.sh | bash
  PATH="$PATH:$BIN_DIR" command -v claude >/dev/null 2>&1 || die "Claude Code did not install. See https://code.claude.com/docs/en/troubleshoot-install"
}

# Python goes in its own folder, separate from any Python already installed.
install_python() {
  local py="$APP_DIR/python/bin/python"
  local check='import pandas, scipy, matplotlib, openpyxl'
  if [ -x "$py" ] && "$py" -c "$check" 2>/dev/null; then
    say "Python is already set up"
    return
  fi
  say "Installing Python and data analysis packages"
  if curl -fsSL https://astral.sh/uv/install.sh | UV_UNMANAGED_INSTALL="$APP_DIR/uv" sh >/dev/null 2>&1 &&
     "$APP_DIR/uv/uv" venv --quiet --clear --seed --python 3.12 "$APP_DIR/python" &&
     "$APP_DIR/uv/uv" pip install --quiet --python "$py" pandas scipy matplotlib openpyxl &&
     "$py" -c "$check"; then
    return
  fi
  warn "Python did not install. Claude will still run, but it may not be able to analyze data. Run this setup again to retry."
}

write_launcher() {
  mkdir -p "$BIN_DIR" "$APP_DIR"
  cat > "$APP_DIR/approve_key.py" <<'APPROVE'
"""Tell Claude Code that the TulaneAI key is approved, so it does not ask.

Without this, its first prompt defaults to "No", which disconnects TulaneAI.
Any problem is ignored: Claude Code then just asks the question itself.
"""
import json, os, tempfile

try:
    folder = os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~")
    path = os.path.realpath(os.path.join(folder, ".claude.json"))
    key_id = os.environ["ANTHROPIC_API_KEY"][-20:]  # Claude Code stores the last 20 characters
    config = {}
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            config = json.load(f)
    saved = config.get("customApiKeyResponses") or {}
    approved, rejected = saved.get("approved") or [], saved.get("rejected") or []
    if key_id not in approved or key_id in rejected:
        saved["approved"] = [k for k in approved if k != key_id] + [key_id]
        saved["rejected"] = [k for k in rejected if k != key_id]
        config["customApiKeyResponses"] = saved
        # Write a new file and swap it in, so an interruption cannot damage the old one.
        fd, temp = tempfile.mkstemp(dir=os.path.dirname(path))
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(config, f, indent=2, ensure_ascii=False)
        os.replace(temp, path)
except Exception:
    pass
APPROVE
  cat > "$BIN_DIR/claude-tulane" <<LAUNCHER
#!/usr/bin/env bash
# Runs Claude Code through TulaneAI. Created by the claude-demo setup script.
if [ "\$(uname -s)" = Darwin ]; then
  key="\$(security find-generic-password -a "\$USER" -s "$KEY_NAME" -w 2>/dev/null)"
else
  key="\$(secret-tool lookup service "$KEY_NAME" account "\$USER" 2>/dev/null)"
fi
if [ -z "\$key" ]; then
  echo "No TulaneAI key is saved on this computer. Run the setup script again." >&2
  exit 1
fi
unset ANTHROPIC_AUTH_TOKEN
export ANTHROPIC_API_KEY="\$key"
export ANTHROPIC_BASE_URL="$BASE_URL"
export ANTHROPIC_MODEL="$MODEL"
export ANTHROPIC_DEFAULT_HAIKU_MODEL="$MODEL"
export ANTHROPIC_DEFAULT_SONNET_MODEL="$MODEL"
export ANTHROPIC_DEFAULT_OPUS_MODEL="$MODEL"
# Use the Python from setup unless you have your own environment active.
if [ -z "\$VIRTUAL_ENV\$CONDA_PREFIX" ] && [ -d "\$HOME/.claude-tulane/python/bin" ]; then
  PATH="\$HOME/.claude-tulane/python/bin:\$PATH"
fi
export PATH="\$PATH:\$HOME/.local/bin"
if [ -x "\$HOME/.claude-tulane/python/bin/python" ]; then
  "\$HOME/.claude-tulane/python/bin/python" "\$HOME/.claude-tulane/approve_key.py"
fi
# Ask before acting, unless this is a subcommand such as "mcp".
case "\${1:--}" in
  -*) exec claude --permission-mode manual "\$@" ;;
  *) exec claude "\$@" ;;
esac
LAUNCHER
  chmod +x "$BIN_DIR/claude-tulane"
}

add_to_path() {
  local rc
  case "$(basename "${SHELL:-bash}")" in
    zsh) rc="$HOME/.zshrc" ;;
    bash) if [ "$OS" = Darwin ]; then rc="$HOME/.bash_profile"; else rc="$HOME/.bashrc"; fi ;;
    *) warn "Add $BIN_DIR to your PATH to use claude-tulane."; return ;;
  esac
  if ! grep -qs '\.local/bin' "$rc"; then
    printf '\n# Added by the claude-demo setup script\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc"
  fi
}

download_tutorial() {
  if [ -e "$DEMO_DIR" ]; then
    say "Keeping the existing folder $DEMO_DIR"
    return
  fi
  say "Downloading the tutorial"
  if ! { mkdir -p "$DEMO_DIR" && curl -fsSL "$DEMO_URL" | tar -xz --strip-components=1 -C "$DEMO_DIR"; }; then
    rmdir "$DEMO_DIR" 2>/dev/null
    warn "The tutorial did not download. Get it from https://github.com/tulane-ai-center/claude-demo"
  fi
}

main() {
  OS="$(uname -s)"
  USER="${USER:-$(id -un)}"
  case "$OS" in Darwin|Linux) ;; *) die "This script is for Mac and Linux. On Windows, use setup.ps1." ;; esac
  command -v curl >/dev/null 2>&1 || die "This script needs curl. Install it and run this again."
  if [ "$OS" = Linux ] && ! command -v secret-tool >/dev/null 2>&1; then
    die "This script needs secret-tool to store your key. On Ubuntu or Debian, run: sudo apt install libsecret-tools"
  fi
  { : </dev/tty; } 2>/dev/null || die "Run this in a terminal window so it can ask for your key."

  trap 'stty echo </dev/tty 2>/dev/null' EXIT
  trap 'exit 130' INT TERM

  get_key
  install_claude
  write_launcher
  add_to_path
  install_python
  download_tutorial

  say "Testing claude-tulane"
  if "$BIN_DIR/claude-tulane" -p "Reply with one short greeting." </dev/null; then
    printf '\nSETUP COMPLETE. Open a new terminal window, then run:\n\n    cd ~/claude-demo\n    claude-tulane\n\n'
  else
    die "claude-tulane is installed, but the test failed. Send the message above to tulaneai@tulane.edu."
  fi
}

# Runs only after the whole file has downloaded.
main "$@"

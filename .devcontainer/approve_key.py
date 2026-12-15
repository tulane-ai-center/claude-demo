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

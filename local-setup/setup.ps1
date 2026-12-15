# Sets up the `claude-tulane` command on a Windows computer.
# It does not change the regular `claude` command or your Claude settings.
# Safe to run again, for example to replace your API key.

& {
    $ErrorActionPreference = "Stop"
    $ProgressPreference = "SilentlyContinue"
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $BaseUrl = "https://apim-n1ai-use-c0e703de6.azure-api.net/anthropic"
    $Model   = "claude-haiku-5-5"
    $KeyFile = Join-Path $env:USERPROFILE ".nebulaone-key.txt"
    $AppDir  = Join-Path $env:USERPROFILE ".claude-tulane"
    $BinDir  = Join-Path $env:USERPROFILE ".local\bin"
    $DemoDir = Join-Path $env:USERPROFILE "claude-demo"
    $DemoUrl = "https://github.com/tulane-ai-center/claude-demo/archive/refs/heads/main.zip"

    function Say($text)  { Write-Host "`n==> $text" -ForegroundColor Cyan }
    function Note($text) { Write-Host "`nNOTE: $text" -ForegroundColor Yellow }
    function ConvertTo-Plain($secure) { (New-Object System.Net.NetworkCredential("", $secure)).Password }

    # Sends a one-word request and returns the HTTP status code, or 0 if unreachable.
    function Test-Key($key) {
        $body = @{ model = $Model; max_tokens = 1; messages = @(@{ role = "user"; content = "hi" }) } | ConvertTo-Json -Depth 5
        try {
            $null = Invoke-RestMethod -Method Post -Uri "$BaseUrl/v1/messages" -TimeoutSec 60 -ContentType "application/json" `
                -Headers @{ "x-api-key" = $key; "anthropic-version" = "2023-06-01" } -Body $body
            return 200
        } catch {
            if ($_.Exception.Response) { return [int]$_.Exception.Response.StatusCode }
            return 0
        }
    }

    function Get-TulaneKey {
        $key = ""
        if (Test-Path $KeyFile) {
            try { $key = ConvertTo-Plain (Get-Content $KeyFile | ConvertTo-SecureString) } catch { $key = "" }
            if ($key) {
                $answer = Read-Host "`nA TulaneAI key is already saved on this computer. Use it? [Y/n]"
                if ($answer -match "^[Nn]") { $key = "" }
            }
        }
        $tries = 0
        while ($true) {
            if (!$key) {
                $tries++
                if ($tries -gt 3) { throw "No working key after three tries. See https://github.com/tulane-ai-center/claude-demo/blob/main/tulaneai-keys.md" }
                $key = (ConvertTo-Plain (Read-Host "`nPaste your TulaneAI API key and press Enter" -AsSecureString)).Trim()
                if ($key -notmatch "^[A-Za-z0-9._-]+$") {
                    Note "That does not look like a key. Copy it again and paste by right-clicking in this window."
                    $key = ""
                    continue
                }
            }
            Say "Checking your key"
            $status = Test-Key $key
            if ($status -eq 200 -or $status -eq 429) { break }
            if ($status -eq 0) { throw "Could not reach TulaneAI. Check your internet connection and run this again." }
            if ($status -ne 401) { throw "TulaneAI returned error $status. Make sure your key's access profile is $Model, then run this again." }
            Note "TulaneAI did not accept that key."
            $key = ""
        }
        # Encrypted by Windows so only this account on this computer can read it.
        $key | ConvertTo-SecureString -AsPlainText -Force | ConvertFrom-SecureString | Set-Content -Path $KeyFile -Encoding Ascii
        Write-Host "Your key works and is saved."
    }

    function Install-Claude {
        if (Get-Command claude -ErrorAction SilentlyContinue) { Say "Claude Code is already installed"; return }
        Say "Installing Claude Code (this can take a few minutes)"
        # A separate process keeps the installer from closing this window.
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "irm https://claude.ai/install.ps1 | iex" | Out-Host
        if (!(Get-Command claude -ErrorAction SilentlyContinue)) {
            throw "Claude Code did not install. See https://code.claude.com/docs/en/troubleshoot-install"
        }
    }

    # Python goes in its own folder, separate from any Python already installed.
    function Install-Python {
        $py = Join-Path $AppDir "python\Scripts\python.exe"
        $uv = Join-Path $AppDir "uv\uv.exe"
        $check = "import pandas, scipy, matplotlib, openpyxl"
        # Programs may write progress to the error stream, so check exit codes instead.
        $ErrorActionPreference = "Continue"
        if (Test-Path $py) {
            & $py -c $check 2>$null
            if ($LASTEXITCODE -eq 0) { Say "Python is already set up"; return }
        }
        Say "Installing Python and data analysis packages"
        $ok = $false
        $env:UV_UNMANAGED_INSTALL = Join-Path $AppDir "uv"
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "irm https://astral.sh/uv/install.ps1 | iex" 2>&1 | Out-Null
        Remove-Item Env:\UV_UNMANAGED_INSTALL
        if (Test-Path $uv) {
            & $uv venv --quiet --clear --seed --python 3.12 (Join-Path $AppDir "python")
            if ($LASTEXITCODE -eq 0) { & $uv pip install --quiet --python $py pandas scipy matplotlib openpyxl }
            if ($LASTEXITCODE -eq 0) { & $py -c $check }
            $ok = ($LASTEXITCODE -eq 0)
        }
        if (!$ok) { Note "Python did not install. Claude will still run, but it may not be able to analyze data. Run this setup again to retry." }
    }

    function Write-Launcher {
        $approve = @'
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
'@
        Set-Content -Path (Join-Path $AppDir "approve_key.py") -Value $approve -Encoding Ascii

        $launcher = @'
# Runs Claude Code through TulaneAI. Created by the claude-demo setup script.
$keyFile = Join-Path $env:USERPROFILE ".nebulaone-key.txt"
$key = ""
if (Test-Path $keyFile) {
    $key = (New-Object System.Net.NetworkCredential("", (Get-Content $keyFile | ConvertTo-SecureString))).Password
}
if (!$key) {
    Write-Host "No TulaneAI key is saved on this computer. Run the setup script again."
    exit 1
}
Remove-Item Env:\ANTHROPIC_AUTH_TOKEN -ErrorAction SilentlyContinue
$env:ANTHROPIC_API_KEY = $key
$env:ANTHROPIC_BASE_URL = "__BASE_URL__"
$env:ANTHROPIC_MODEL = "__MODEL__"
$env:ANTHROPIC_DEFAULT_HAIKU_MODEL = "__MODEL__"
$env:ANTHROPIC_DEFAULT_SONNET_MODEL = "__MODEL__"
$env:ANTHROPIC_DEFAULT_OPUS_MODEL = "__MODEL__"
# Use the Python from setup unless you have your own environment active.
$python = Join-Path $env:USERPROFILE ".claude-tulane\python\Scripts"
if (!$env:VIRTUAL_ENV -and !$env:CONDA_PREFIX -and (Test-Path $python)) { $env:Path = "$python;$env:Path" }
$env:Path = "$env:Path;" + (Join-Path $env:USERPROFILE ".local\bin")
if (Test-Path "$python\python.exe") { & "$python\python.exe" (Join-Path $env:USERPROFILE ".claude-tulane\approve_key.py") }
# Ask before acting, unless this is a subcommand such as "mcp".
if ($args.Count -eq 0 -or "$($args[0])".StartsWith("-")) {
    & claude --permission-mode manual @args
} else {
    & claude @args
}
exit $LASTEXITCODE
'@
        $launcher = $launcher.Replace("__BASE_URL__", $BaseUrl).Replace("__MODEL__", $Model)
        Set-Content -Path (Join-Path $AppDir "launch.ps1") -Value $launcher -Encoding Ascii

        # A .cmd file works in PowerShell and Command Prompt without changing script permissions.
        # Clearing PSModulePath avoids an error when it is started from PowerShell 7.
        $cmd = @'
@echo off
setlocal
set "PSModulePath="
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.claude-tulane\launch.ps1" %*
'@
        Set-Content -Path (Join-Path $BinDir "claude-tulane.cmd") -Value $cmd -Encoding Ascii
    }

    function Add-ToPath {
        $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
        if (($userPath -split ";") -notcontains $BinDir) {
            [Environment]::SetEnvironmentVariable("Path", (@($userPath, $BinDir) | Where-Object { $_ }) -join ";", "User")
        }
    }

    function Get-Tutorial {
        if (Test-Path $DemoDir) { Say "Keeping the existing folder $DemoDir"; return }
        Say "Downloading the tutorial"
        $temp = Join-Path ([IO.Path]::GetTempPath()) ("claude-demo-" + [Guid]::NewGuid())
        try {
            $null = New-Item -ItemType Directory -Path $temp
            Invoke-WebRequest -UseBasicParsing -Uri $DemoUrl -OutFile (Join-Path $temp "demo.zip")
            Expand-Archive -Path (Join-Path $temp "demo.zip") -DestinationPath $temp
            Move-Item -Path (Join-Path $temp "claude-demo-main") -Destination $DemoDir
        } catch {
            Note "The tutorial did not download. Get it from https://github.com/tulane-ai-center/claude-demo"
        } finally {
            Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue
        }
    }

    try {
        $null = New-Item -ItemType Directory -Force -Path $AppDir, $BinDir
        if (($env:Path -split ";") -notcontains $BinDir) { $env:Path = "$env:Path;$BinDir" }

        Get-TulaneKey
        Install-Claude
        Write-Launcher
        Add-ToPath
        Install-Python
        Get-Tutorial

        Say "Testing claude-tulane"
        $ErrorActionPreference = "Continue"
        & (Join-Path $BinDir "claude-tulane.cmd") -p "Reply with one short greeting." | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "claude-tulane is installed, but the test failed. Send the message above to tulaneai@tulane.edu." }
        Write-Host "`nSETUP COMPLETE. To start, run:`n`n    cd ~\claude-demo`n    claude-tulane`n" -ForegroundColor Green
    } catch {
        Write-Host "`nSETUP STOPPED: $($_.Exception.Message)" -ForegroundColor Red
    }
}

cd /workspaces/claude-demo && mkdir -p .vscode && cat > .vscode/settings.json <<'EOF'
{
  "workbench.colorTheme": "Default High Contrast",
  "terminal.integrated.fontSize": 18
}
EOF
echo '.vscode/' >> .git/info/exclude
echo "PS1='\W \$ '" >> ~/.bashrc
PS1='\W \$ '

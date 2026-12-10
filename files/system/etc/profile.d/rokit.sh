# Ensure Rokit and its managed Roblox dev tools (rojo, etc.) are on PATH
if [ -d "$HOME/.rokit/bin" ]; then
  case ":$PATH:" in
    *":$HOME/.rokit/bin:"*) ;;
    *) export PATH="$HOME/.rokit/bin:$PATH" ;;
  esac
fi

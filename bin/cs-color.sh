#!/usr/bin/env bash

# Locate the VS Code Remote Machine settings file
if [ -d "$HOME/.vscode-remote/data/Machine" ]; then
  SETTINGS_FILE="$HOME/.vscode-remote/data/Machine/settings.json"
elif [ -d "$HOME/.vscode-server/data/Machine" ]; then
  SETTINGS_FILE="$HOME/.vscode-server/data/Machine/settings.json"
else
  mkdir -p "$HOME/.vscode-remote/data/Machine"
  SETTINGS_FILE="$HOME/.vscode-remote/data/Machine/settings.json"
fi

# Ensure the settings file exists and contains valid JSON
[ ! -s "$SETTINGS_FILE" ] && echo "{}" > "$SETTINGS_FILE"

# 10 Pre-defined themes: "Name|TitleAndActivityHex|StatusHex|ForegroundHex"
THEMES=(
  "Ocean Blue|#1e3a5f|#0f2237|#ffffff"
  "Forest Green|#1b4332|#081c15|#ffffff"
  "Crimson Red|#641220|#38040e|#ffffff"
  "Royal Purple|#3c096c|#240046|#ffffff"
  "Burnt Orange|#9c4221|#652b19|#ffffff"
  "Deep Teal|#005f73|#0a9396|#ffffff"
  "Slate Gray|#334155|#1e293b|#ffffff"
  "Golden Amber|#b45309|#78350f|#ffffff"
  "Berry Pink|#831843|#500724|#ffffff"
  "Midnight Indigo|#1e1b4b|#312e81|#ffffff"
)

clear_colors() {
  jq 'del(."workbench.colorCustomizations")' "$SETTINGS_FILE" > "${SETTINGS_FILE}.tmp" && mv "${SETTINGS_FILE}.tmp" "$SETTINGS_FILE"
  echo "Cleared custom colors for this Codespace."
  exit 0
}

SELECTED=""

# Check if an argument was provided
if [[ -n "$1" ]]; then
  ARG="${1,,}" # Convert argument to lowercase

  if [[ "$ARG" == "0" || "$ARG" == "reset" || "$ARG" == "clear" ]]; then
    clear_colors
  elif [[ "$ARG" == "random" ]]; then
    RAND_IDX=$(( RANDOM % ${#THEMES[@]} ))
    SELECTED="${THEMES[$RAND_IDX]}"
  else
    # Match against theme names (case-insensitive substring match)
    for theme in "${THEMES[@]}"; do
      NAME="${theme%%|*}"
      if [[ "${NAME,,}" == *"$ARG"* ]]; then
        SELECTED="$theme"
        break
      fi
    done

    if [[ -z "$SELECTED" ]]; then
      echo "Unknown color scheme: '$1'"
      echo "Available schemes: Ocean Blue, Forest Green, Crimson Red, Royal Purple, Burnt Orange, Deep Teal, Slate Gray, Golden Amber, Berry Pink, Midnight Indigo, random, reset"
      exit 1
    fi
  fi
else
  # Interactive prompt fallback
  echo "Select a color scheme for this Codespace:"
  for i in "${!THEMES[@]}"; do
    NAME="${THEMES[$i]%%|*}"
    printf "  %2d) %s\n" $((i+1)) "$NAME"
  done
  echo "   r) Random color scheme"
  echo "   0) Reset / Clear custom colors"
  echo ""

  read -rp "Enter choice [0-10, r]: " CHOICE

  if [[ "$CHOICE" == "0" ]]; then
    clear_colors
  elif [[ "${CHOICE,,}" == "r" || "${CHOICE,,}" == "random" ]]; then
    RAND_IDX=$(( RANDOM % ${#THEMES[@]} ))
    SELECTED="${THEMES[$RAND_IDX]}"
  elif [[ "$CHOICE" =~ ^[1-9]$|^10$ ]]; then
    SELECTED="${THEMES[$((CHOICE-1))]}"
  else
    echo "Invalid selection. No changes made."
    exit 1
  fi
fi

IFS='|' read -r NAME BG STATUS FG <<< "$SELECTED"

# Merge the selected colors into Machine/settings.json
jq --arg bg "$BG" --arg status "$STATUS" --arg fg "$FG" '
  ."workbench.colorCustomizations" = (."workbench.colorCustomizations" // {}) + {
    "titleBar.activeBackground": $bg,
    "titleBar.activeForeground": $fg,
    "titleBar.inactiveBackground": $bg,
    "titleBar.inactiveForeground": $fg,
    "activityBar.background": $bg,
    "activityBar.foreground": $fg,
    "statusBar.background": $status,
    "statusBar.foreground": $fg
  }
' "$SETTINGS_FILE" > "${SETTINGS_FILE}.tmp" && mv "${SETTINGS_FILE}.tmp" "$SETTINGS_FILE"

echo "Applied '$NAME' to this Codespace!"

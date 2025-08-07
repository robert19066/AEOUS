#!/bin/bash

# Colors
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
CYAN='\033[1;36m'
MAGENTA='\033[1;35m'
RESET='\033[0m'

# Dependencies
FIGLET=$(command -v figlet || echo "echo")
TOILET=$(command -v toilet || echo "echo")
COLORIZE=$(command -v lolcat || echo "cat")

# Function to get current Wi-Fi SSID (Linux)
get_current_ssid() {
    ssid=$(iwgetid -r 2>/dev/null)
    echo "$ssid"
}

# Check if on correct Wi-Fi
check_wifi() {
    required_ssid=$(cat botfi.txt 2>/dev/null)
    current_ssid=$(get_current_ssid)
    if [ -z "$required_ssid" ]; then
        echo -e "${RED}[✘] botfi.txt missing. Cannot verify Wi-Fi.${RESET}"
        return 1
    fi

    if [ "$required_ssid" != "$current_ssid" ]; then
        echo -e "${RED}[✘] Not connected to required Wi-Fi: ${YELLOW}$required_ssid${RESET}"
        echo -e "${CYAN}[ℹ] Current Wi-Fi: ${YELLOW}${current_ssid:-Unavailable}${RESET}"
        return 1
    fi

    echo -e "${GREEN}[✔] Connected to correct Wi-Fi: $current_ssid${RESET}"
    return 0
}

# Main loop
while true; do
    clear
    $TOILET "AEOUS v2" | $COLORIZE
    echo -e "${CYAN}═════════════════════════════════════════════════════════════${RESET}"
    echo -e "${MAGENTA}➤   Welcome to the ADB Ease of Use Script                   ${RESET}"
    echo -e "${CYAN}═════════════════════════════════════════════════════════════${RESET}"

    botID=$(cat botip.txt 2>/dev/null)
    if [ -z "$botID" ]; then
        echo -e "${RED}⚠️  No Bot IP found! Please set it using option 5.${RESET}"
    else
        echo -e "${GREEN}✔ Bot IP: ${YELLOW}$botID${RESET}"
    fi

    echo -e "${YELLOW}🛠  Options:${RESET}"
    echo -e "${GREEN}  [1]${RESET} 🔌  Clean Connect"
    echo -e "${GREEN}  [2]${RESET} 🔌  Disconnect"
    echo -e "${GREEN}  [3]${RESET} ✏️  Change Bot IP Address"
    echo -e "${GREEN}  [4]${RESET} 🔍  Show Bot IP"
    echo -e "${GREEN}  [5]${RESET} 📶  Enter Bot IP"
    echo -e "${GREEN}  [6]${RESET} 💻  Enter Bot Shell"
    echo -e "${GREEN}  [7]${RESET} ❌  Exit Script"
    echo -e "${CYAN}─────────────────────────────────────────────────────────────${RESET}"

    read -p "$(echo -e ${MAGENTA}Select an option:${RESET} ) " option

    case $option in
        1)
            if [ -z "$botID" ]; then
                echo -e "${RED}⚠️  No Bot IP set. Use option 5 first.${RESET}"
            elif ! check_wifi; then
                echo -e "${RED}🚫 Connection aborted. Not on required Wi-Fi.${RESET}"
            else
                echo -e "${BLUE}🔄 Connecting...${RESET}"
                adb disconnect $botID
                adb kill-server
                adb start-server
                adb connect $botID
                if [ $? -eq 0 ]; then
                    echo -e "${GREEN}✅ Successfully connected to $botID${RESET}"
                else
                    echo -e "${RED}❌ Failed to connect. Check Wi-Fi and IP.${RESET}"
                fi
            fi
            ;;
        2)
            if [ -z "$botID" ]; then
                echo -e "${RED}⚠️  No Bot IP set. Use option 5 first.${RESET}"
            else
                echo -e "${BLUE}🔌 Disconnecting from $botID...${RESET}"
                adb disconnect $botID
                echo -e "${GREEN}✔ Disconnected.${RESET}"
            fi
            ;;
        3)
            read -p "$(echo -e ${MAGENTA}Enter new Bot IP:${RESET} ) " newIP
            if [[ "$newIP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(:[0-9]+)?$ ]]; then
                echo $newIP > botip.txt
                echo -e "${GREEN}✔ Bot IP updated to $newIP${RESET}"
            else
                echo -e "${RED}❌ Invalid IP format.${RESET}"
            fi
            ;;
        4)
            if [ -z "$botID" ]; then
                echo -e "${RED}⚠️  Bot IP not set.${RESET}"
            else
                echo -e "${CYAN}ℹ Current Bot IP: ${YELLOW}$botID${RESET}"
            fi
            ;;
        5)
            read -p "$(echo -e ${MAGENTA}Enter Bot IP:${RESET} ) " newIP
            if [[ "$newIP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(:[0-9]+)?$ ]]; then
                echo "$newIP" > botip.txt
                echo -e "${GREEN}✔ Bot IP saved as: $newIP${RESET}"
            else
                echo -e "${RED}❌ Invalid IP format.${RESET}"
            fi
            ;;
        6)
            if [ -z "$botID" ]; then
                echo -e "${RED}⚠️  Bot IP not set.${RESET}"
            elif ! check_wifi; then
                echo -e "${RED}🚫 Cannot enter shell. Not on required Wi-Fi.${RESET}"
            else
                echo -e "${BLUE}💻 Entering shell at $botID...${RESET}"
                adb disconnect $botID
                adb connect $botID && adb shell
            fi
            ;;
        7)
            echo -e "${MAGENTA}👋 Exiting. Goodbye!${RESET}"
            exit 0
            ;;
        *)
            echo -e "${RED}❌ Invalid option. Try again.${RESET}"
            ;;
    esac

    echo -e "${CYAN}═════════════════════════════════════════════════════════════${RESET}"
    echo -e "${YELLOW}⏎ Press Enter to return to menu...${RESET}"
    read
done

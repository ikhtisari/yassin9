#!/usr/bin/env bash

# ANSI color codes
RESET="\033[0m"
BOLD="\033[1m"
GREEN="\033[92m"
YELLOW="\033[93m"
RED="\033[91m"

# Check if the user is running as root or with sudo
check_sudo() {
    if [ "$EUID" -ne 0 ]; then
        echo -e "${YELLOW} Sila jalankan alat ini sebagai root atau dengan sudo${RESET}"
        exit 1
    fi
}

# Function to check and install dependencies (Debian, RHEL, Arch support)
install_dependencies() {
    echo -e "${GREEN}[+] Menyemak kebergantungan...${RESET}"

    # Detect package manager
    if command -v apt >/dev/null 2>&1; then
        PKG_MANAGER="apt"
        INSTALL_CMD="sudo apt install -y"
        UPDATE_CMD="sudo apt update -y"
    elif command -v dnf >/dev/null 2>&1; then
        PKG_MANAGER="dnf"
        INSTALL_CMD="sudo dnf install -y"
        UPDATE_CMD="sudo dnf update -y"
    elif command -v yum >/dev/null 2>&1; then
        PKG_MANAGER="yum"
        INSTALL_CMD="sudo yum install -y"
        UPDATE_CMD="sudo yum update -y"
    elif command -v pacman >/dev/null 2>&1; then
        PKG_MANAGER="pacman"
        INSTALL_CMD="sudo pacman -S --noconfirm"
        UPDATE_CMD="sudo pacman -Sy"
    else
        echo -e "${RED}[!] Pengedaran Linux tidak disokong. Sila pasang kebergantungan secara manual.${RESET}"
        exit 1
    fi

    echo -e "${GREEN}[+] Pengurus pakej yang dikesan: $PKG_MANAGER${RESET}"
    $UPDATE_CMD

    # Check and install Tor
    if ! command -v tor >/dev/null 2>&1; then
        echo -e "${RED}[!] Tor tidak dipasang. Memasang Tor...${RESET}"
        $INSTALL_CMD tor
        echo -e "${GREEN}[+] Tor berjaya dipasang.${RESET}"
    else
        echo -e "${GREEN}[+] Tor sudah dipasang.${RESET}"
    fi

    # Check and install curl
    if ! command -v curl >/dev/null 2>&1; then
        echo -e "${RED}[!] curl tidak dipasang. Memasang curl...${RESET}"
        $INSTALL_CMD curl
        echo -e "${GREEN}[+] curl berjaya dipasang.${RESET}"
    else
        echo -e "${GREEN}[+] curl sudah dipasang.${RESET}"

    fi

    # Check and install jq
    if ! command -v jq >/dev/null 2>&1; then
        echo -e "${RED}[!] jq tidak dipasang. Memasang jq...${RESET}"
        $INSTALL_CMD jq
        echo -e "${GREEN}[+] jq berjaya dipasang.${RESET}"
    else
        echo -e "${GREEN}[+] jq sudah dipasang.${RESET}"
    fi
}

# Display banner
display_banner() {
    clear
    echo -e "${GREEN}${BOLD}"
    cat << "EOF"

██╗░░░██╗░█████╗░░██████╗░██████╗██╗███╗░░██╗  ░██████╗███████╗███╗░░░███╗██████╗░██╗██╗░░░░░░█████╗░███╗░░██╗
╚██╗░██╔╝██╔══██╗██╔════╝██╔════╝██║████╗░██║  ██╔════╝██╔════╝████╗░████║██╔══██╗██║██║░░░░░██╔══██╗████╗░██║
░╚████╔╝░███████║╚█████╗░╚█████╗░██║██╔██╗██║  ╚█████╗░█████╗░░██╔████╔██║██████╦╝██║██║░░░░░███████║██╔██╗██║
░░╚██╔╝░░██╔══██║░╚═══██╗░╚═══██╗██║██║╚████║  ░╚═══██╗██╔══╝░░██║╚██╔╝██║██╔══██╗██║██║░░░░░██╔══██║██║╚████║
░░░██║░░░██║░░██║██████╔╝██████╔╝██║██║░╚███║  ██████╔╝███████╗██║░╚═╝░██║██████╦╝██║███████╗██║░░██║██║░╚███║
░░░╚═╝░░░╚═╝░░╚═╝╚═════╝░╚═════╝░╚═╝╚═╝░░╚══╝  ╚═════╝░╚══════╝╚═╝░░░░░╚═╝╚═════╝░╚═╝╚══════╝╚═╝░░╚═╝╚═╝░░╚══╝
                                                                                           𝒟𝒶𝓇𝒾 : 𝒮𝒶𝒽𝒶𝓎𝒶 𝒜𝒷𝒹𝒾
                                                                        
EOF
    echo -e "${RESET}${YELLOW}* GitHub: https://github.com/ikhtisari/yassin9.git {RESET}"
    echo
    echo -e "${GREEN}Tukar STOKIN anda kepada 127.0.0.1:9050${RESET}"
    echo
}

# Start Tor service
initialize_tor() {
    echo -e "${GREEN}[+] Memulakan perkhidmatan Tor...${RESET}"
    sudo systemctl start tor || sudo service tor start
    echo -e "${GREEN}[+] Perkhidmatan Tor bermula.${RESET}"
}

# Stop Tor service when exiting
cleanup() {
    echo -e "${RED}[!] Menghentikan perkhidmatan Tor...${RESET}"
    sudo systemctl stop tor || sudo service tor stop
    echo -e "${RED}[!] Tor service stopped.${RESET}"
    exit 0
}

# Handle script termination
trap cleanup SIGINT SIGTERM

# change identity using Tor
change_identity() {
    echo -e "${YELLOW}[~] Changing identity...${RESET}"
    sudo systemctl reload tor || sudo service tor reload
    echo -e "${KUNING}[~] Identiti ditukar.${RESET}"
}

# Fetch external IP and location using ipapi.co and Tor
fetch_ip_and_location() {
    local ip country region city

    ip=$(curl --silent --socks5 127.0.0.1:9050 --socks5-hostname 127.0.0.1:9050 http://httpbin.org/ip | jq -r .origin 2>/dev/null)

    if [ -z "$ip" ]; then
        echo -e "${RED}Ralat: Tidak dapat mengambil IP.${RESET}"
    else
        location=$(curl --silent --socks5 127.0.0.1:9050 --socks5-hostname 127.0.0.1:9050 "https://ipapi.co/$ip/json/" | jq -r '.country_name, .region, .city')

        country=$(echo "$location" | sed -n '1p')
        region=$(echo "$location" | sed -n '2p')
        city=$(echo "$location" | sed -n '3p')

        echo -e "${GREEN}[+] IP Baru: $ip${RESET}"
        echo -e "${GREEN}[+]  Lokasi:${RESET}"
        echo -e "${GREEN}   Negara: $country${RESET}"
        echo -e "${GREEN}   Negeri: $region${RESET}"
        echo -e "${GREEN}   Daerah: $city${RESET}"
    fi
}

# Main function for IP changing
main() {
    display_banner
    initialize_tor

    echo -ne "${YELLOW}[+] Masukkan selang (saat) antara perubahan IP [lalai: 60]: ${RESET}"
    read -r interval
    interval=${interval:-60}

    echo -ne "${YELLOW}[+] Masukkan bilangan perubahan IP (0 untuk infiniti): ${RESET}"
    read -r cycles
    cycles=${cycles:-0}

    if [[ "$cycles" -eq 0 ]]; then
        echo -e "${GREEN}[+] Mod tak terhingga diaktifkan. Tekan Ctrl+C untuk berhenti.${RESET}"
        while true; do
            sleep "$interval"
            change_identity
            fetch_ip_and_location
        done
    else
        for ((i = 1; i <= cycles; i++)); do
            sleep "$interval"
            change_identity
            fetch_ip_and_location
        done
    fi
}

# Check if the user is running as root or with sudo
check_sudo

# Ensure dependencies are installed and start the script
install_dependencies

# Start IP changing
main

#!/usr/bin/env bash

# Prompt the user for installation or uninstallation
echo "[+] Untuk memasang, tekan (Y). Untuk menyahpasang, tekan (N): "
read -r choice

if [[ "$choice" == "Y" || "$choice" == "y" ]]; then
    # Install the Bash tool
    chmod 755 yaasin9.sh
    mkdir -p /usr/share/yaasin9
    cp yaasin9.sh /usr/share/yaasin9/yaasin9.sh

    # Create executable wrapper
    cat <<EOL > /usr/bin/yaasin9
#!/bin/bash
exec /usr/share/yaasin9/yaasin9.sh "\$@"
EOL

    chmod +x /usr/bin/yaasin9
    chmod +x /usr/share/yaasin9/yaasin9.sh

    echo -e "\n\nTahniah! yaasin9 berjaya dipasang."
    echo -e "Mulai sekarang, hanya taip \033[1;32mipghost\033[0m dalam terminal."

elif [[ "$choice" == "N" || "$choice" == "n" ]]; then
    # Uninstall the Bash tool
    rm -rf /usr/share/yaasin9
    rm -f /usr/bin/yaasin9

    echo "[!] yaasin9 telah berjaya dialih keluar."
else
    # Invalid choice
    echo "[!] Pilihan tidak sah. Keluar."
fi

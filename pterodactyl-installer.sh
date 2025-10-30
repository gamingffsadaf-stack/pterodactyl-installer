#!/bin/bash
set -e

######################################################################################
# Custom Pterodactyl Installer
# Maintained by: SaDaF
# License: GPLv3 (same as original)
######################################################################################

export GITHUB_SOURCE="v1.2.0"
export SCRIPT_RELEASE="v1.2.0"
export GITHUB_BASE_URL="https://raw.githubusercontent.com/pterodactyl-installer/pterodactyl-installer"

LOG_PATH="/var/log/pterodactyl-installer.log"

#=======================#
#    CUSTOM LOGO AREA   #
#=======================#
clear
cat <<'EOF'
  _________                  __.__  __      ________    _____      _____  .___ _______    ________  
 /   _____/____    ____     |__|__|/  |_   /  _____/   /  _  \    /     \ |   |\      \  /  _____/  
 \_____  \\__  \  /    \    |  |  \   __\ /   \  ___  /  /_\  \  /  \ /  \|   |/   |   \/   \  ___  
 /        \/ __ \|   |  \   |  |  ||  |   \    \_\  \/    |    \/    Y    \   /    |    \    \_\  \ 
/_______  (____  /___|  /\__|  |__||__|    \______  /\____|__  /\____|__  /___\____|__  /\______  / 
        \/     \/     \/\______|                  \/         \/         \/            \/        \/  
-----------------------------------------------------------------------------------------------
           ⚙️  Custom Pterodactyl Installer  |  Powered by @its_sadaf_officail
-----------------------------------------------------------------------------------------------
EOF
sleep 2

#=======================#
#   CHECK FOR CURL      #
#=======================#
if ! command -v curl >/dev/null 2>&1; then
  echo "* curl is required. Install with apt or yum/dnf."
  exit 1
fi

#=======================#
#   DOWNLOAD LIB.SH     #
#=======================#
[ -f /tmp/lib.sh ] && rm -rf /tmp/lib.sh
curl -sSL "$GITHUB_BASE_URL/master/lib/lib.sh" -o /tmp/lib.sh
source /tmp/lib.sh

#=======================#
#   EXECUTE FUNCTION    #
#=======================#
execute() {
  echo -e "\n* pterodactyl-installer $(date) \n" >>$LOG_PATH
  update_lib_source
  run_ui "$1" |& tee -a $LOG_PATH
}

#=======================#
#   MENU OPTIONS        #
#=======================#
options=("Install Panel" "Install Wings" "Install Both")
actions=("panel" "wings" "panel;wings")

done=false
while [ "$done" = false ]; do
  echo "* Select an option:"
  for i in "${!options[@]}"; do
    echo "[$i] ${options[$i]}"
  done

  read -p "* Enter choice [0-${#options[@]}]: " action
  if [[ ! $action =~ ^[0-9]+$ ]] || [ "$action" -ge "${#actions[@]}" ]; then
    echo "* Invalid choice!"
    continue
  fi

  done=true
  IFS=";" read -r i1 i2 <<<"${actions[$action]}"
  execute "$i1"
  [ -n "$i2" ] && execute "$i2"
done

#=======================#
#   CLEANUP             #
#=======================#
rm -rf /tmp/lib.sh

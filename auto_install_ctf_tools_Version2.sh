#!/bin/bash

# Fully Automated CTF Tools Installation Script
# Version 2.0

# Set noninteractive mode for apt to prevent prompts
export DEBIAN_FRONTEND=noninteractive

# Log file setup - simplified to avoid syntax issues
LOGFILE="/tmp/ctf_tools_install.log"
# Redirect output to log file in a simpler way
exec > /tmp/ctf_tools_install.log 2>&1
# Also show output on terminal
tail -f /tmp/ctf_tools_install.log &
TAIL_PID=$!

echo "===== Automated CTF Tools Installation - Started at $(date) ====="

# Function to check if a command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Function to check if a directory exists
dir_exists() {
  [ -d "$1" ]
}

# Function to check if a file exists
file_exists() {
  [ -f "$1" ]
}

# Cleanup function to ensure we kill the tail process at the end
cleanup() {
  kill $TAIL_PID 2>/dev/null || true
}
trap cleanup EXIT

# Create directories if they don't exist
echo "[+] Setting up directories..."
mkdir -p ~/ctf_tools ~/wordlists ~/.config/autostart

# Add script to check for sudo without password
if ! sudo -n true 2>/dev/null; then
  echo "[!] This script requires sudo privileges without password prompt"
  echo "[!] Please run the following command and try again:"
  echo "echo '$(whoami) ALL=(ALL) NOPASSWD: ALL' | sudo tee /etc/sudoers.d/$(whoami)-nopasswd"
  exit 1
fi

# Update system with automatic yes
echo "[+] Updating system packages..."
sudo apt-get update -qq
sudo apt-get upgrade -y -qq

# Install basic dependencies without prompts
echo "[+] Installing basic dependencies..."
sudo apt-get install -y -qq build-essential curl wget git unzip zip python3-pip python3-dev \
                 openjdk-17-jdk apt-transport-https ca-certificates gnupg lsb-release \
                 libssl-dev libffi-dev

# Install common tools without prompts
echo "[+] Installing common pentesting tools..."
sudo apt-get install -y -qq nmap netcat-traditional netcat-openbsd wireshark-qt wireshark tshark tcpdump \
                 curl httpie jq ripgrep gobuster dirb nikto \
                 binwalk exiftool steghide foremost pngcheck \
                 john hashcat hydra

# Install Python tools
echo "[+] Installing Python-based tools..."
pip3 install --upgrade pip --quiet
pip3 install pycryptodome requests beautifulsoup4 scapy pillow flask \
           sqlmap mitmproxy shodan pwntools --quiet

# Install Go if not already installed
if ! command_exists go; then
  echo "[+] Installing Go..."
  GO_VERSION="1.21.6"
  wget -q https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz
  sudo tar -C /usr/local -xzf go${GO_VERSION}.linux-amd64.tar.gz
  rm go${GO_VERSION}.linux-amd64.tar.gz

  # Add Go to PATH if not already there
  if ! grep -q ":/usr/local/go/bin" ~/.bashrc; then
      echo 'export PATH=$PATH:/usr/local/go/bin:$(go env GOPATH)/bin' >> ~/.bashrc
      echo 'export GOPATH=$(go env GOPATH)' >> ~/.bashrc
  fi
  
  # Make Go available for current session
  export PATH=$PATH:/usr/local/go/bin
  export GOPATH=$(go env GOPATH || echo "$HOME/go")
  mkdir -p $GOPATH/bin
  export PATH=$PATH:$GOPATH/bin
else
  echo "[+] Go is already installed, skipping..."
  export GOPATH=$(go env GOPATH || echo "$HOME/go")
  mkdir -p $GOPATH/bin
  export PATH=$PATH:$GOPATH/bin
fi

# Install Go tools
echo "[+] Installing Go-based tools..."
go install github.com/ffuf/ffuf@latest
go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest
go install github.com/tomnomnom/waybackurls@latest
go install github.com/lc/gau/v2/cmd/gau@latest
go install github.com/tomnomnom/assetfinder@latest

# Install mobile analysis tools
echo "[+] Installing Android analysis tools..."
sudo apt-get install -y -qq adb fastboot
 
# Install jadx if not already installed
if ! command_exists jadx; then
  echo "[+] Installing jadx..."
  JADX_VERSION="1.4.9"
  wget -q https://github.com/skylot/jadx/releases/download/v${JADX_VERSION}/jadx-${JADX_VERSION}.zip
  unzip -q jadx-${JADX_VERSION}.zip -d ~/ctf_tools/jadx
  rm jadx-${JADX_VERSION}.zip
  sudo ln -sf ~/ctf_tools/jadx/bin/jadx /usr/local/bin/jadx
  sudo ln -sf ~/ctf_tools/jadx/bin/jadx-gui /usr/local/bin/jadx-gui
else
  echo "[+] jadx is already installed, skipping..."
fi

# Install apktool
echo "[+] Installing apktool..."
sudo apt-get install -y -qq apktool

# Install frida
echo "[+] Installing frida tools..."
pip3 install frida frida-tools objection --quiet

# Install Docker if not already installed
if ! command_exists docker; then
  echo "[+] Installing Docker..."
  sudo apt-get install -y -qq docker.io docker-compose
  sudo systemctl enable docker
  sudo systemctl start docker
  sudo usermod -aG docker $USER
  # Create docker group and fix permissions without requiring restart
  if ! getent group docker > /dev/null; then
      sudo groupadd docker
  fi
  sudo chmod 666 /var/run/docker.sock
else
  echo "[+] Docker is already installed, skipping..."
fi

# Clone useful repositories if not already cloned
if ! dir_exists ~/wordlists/SecLists; then
  echo "[+] Cloning SecLists repository..."
  git clone --quiet https://github.com/danielmiessler/SecLists.git ~/wordlists/SecLists
else
  echo "[+] SecLists already exists, updating..."
  cd ~/wordlists/SecLists && git pull --quiet
fi

if ! dir_exists ~/ctf_tools/dirsearch; then
  echo "[+] Cloning dirsearch repository..."
  git clone --quiet https://github.com/maurosoria/dirsearch.git ~/ctf_tools/dirsearch
  ln -sf ~/ctf_tools/dirsearch/dirsearch.py ~/ctf_tools/dirsearch/dirsearch
  chmod +x ~/ctf_tools/dirsearch/dirsearch.py
else
  echo "[+] dirsearch already exists, updating..."
  cd ~/ctf_tools/dirsearch && git pull --quiet
fi

# Download Burp Suite Community if not already downloaded
if ! file_exists ~/ctf_tools/burpsuite_community.jar; then
  echo "[+] Downloading Burp Suite Community..."
  wget -q -O ~/ctf_tools/burpsuite_community.jar "https://portswigger.net/burp/releases/download?product=community&version=latest&type=jar"
  
  # Create desktop entry for Burp Suite
  cat > ~/.local/share/applications/burpsuite.desktop << EOF
[Desktop Entry]
Type=Application
Name=Burp Suite
GenericName=Web Security Tool
Comment=Burp Suite Community Edition
Exec=java -jar $HOME/ctf_tools/burpsuite_community.jar
Icon=
Terminal=false
Categories=Security;
EOF
else
  echo "[+] Burp Suite Community already downloaded, skipping..."
fi

# Set up MobSF via Docker
echo "[+] Setting up Mobile Security Framework (MobSF)..."
if ! docker ps -a | grep -q mobsf; then
  mkdir -p ~/ctf_tools/mobsf
  cat > ~/ctf_tools/mobsf/docker-compose.yml << EOF
version: '3'
services:
  mobsf:
    image: opensecurity/mobile-security-framework-mobsf:latest
    ports:
      - "8000:8000"
    volumes:
      - ~/ctf_tools/mobsf_data:/home/mobsf/.MobSF
    restart: unless-stopped
EOF
  cd ~/ctf_tools/mobsf
  docker-compose up -d
fi

# Create autostart entry for common tools
echo "[+] Setting up autostart for tools..."
mkdir -p ~/.config/autostart
cat > ~/.config/autostart/ctf-startup.desktop << EOF
[Desktop Entry]
Type=Application
Name=CTF Tools Startup
Exec=bash -c 'java -jar $HOME/ctf_tools/burpsuite_community.jar &'
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF

# Install DNS tools
echo "[+] Installing DNS tools..."
sudo apt-get install -y -qq dnsutils whois

# Install network analysis tools
echo "[+] Installing network analysis tools..."
sudo apt-get install -y -qq wireshark tshark tcpdump

# Install binary analysis tools
echo "[+] Installing binary analysis tools..."
sudo apt-get install -y -qq radare2 gdb patchelf ltrace strace

# Add aliases for common tools
echo "[+] Setting up aliases for common tools..."
cat > ~/.bash_aliases << EOF
# CTF Tools Aliases
alias dirsearch='python3 ~/ctf_tools/dirsearch/dirsearch.py'
alias burp='java -jar ~/ctf_tools/burpsuite_community.jar &'
alias mobsf='xdg-open http://127.0.0.1:8000'
EOF

# Make sure PATH updates are available without restarting
source ~/.bashrc 2>/dev/null || true

# Fix permissions for all installed tools
echo "[+] Fixing permissions..."
find ~/ctf_tools -type f -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true
find ~/ctf_tools -type f -name "*.py" -exec chmod +x {} \; 2>/dev/null || true

# Create a simple menu script for launching tools
mkdir -p ~/ctf_tools
cat > ~/ctf_tools/menu.sh << 'EOF'
#!/bin/bash
function show_menu {
  clear
  echo "===== CTF Tools Menu ====="
  echo "1. Run Burp Suite"
  echo "2. Run Dirsearch"
  echo "3. Open MobSF Web Interface"
  echo "4. Run FFUF"
  echo "5. Run SQLMap"
  echo "6. Exit"
  echo "=========================="
}

while true; do
  show_menu
  read -p "Enter choice [1-6]: " choice
  case $choice in
      1) java -jar ~/ctf_tools/burpsuite_community.jar & ;;
      2) cd ~/ctf_tools/dirsearch && python3 dirsearch.py ;;
      3) xdg-open http://localhost:8000 ;;
      4) ffuf ;;
      5) sqlmap ;;
      6) exit 0 ;;
      *) echo "Invalid option" ;;
  esac
  echo
  read -p "Press enter to continue..."
done
EOF
chmod +x ~/ctf_tools/menu.sh

# Add menu to PATH
echo 'export PATH=$PATH:$HOME/ctf_tools' >> ~/.bashrc

# Create symbolic links for easy access
mkdir -p ~/.local/bin
ln -sf ~/ctf_tools/menu.sh ~/.local/bin/ctf-menu

echo ""
echo "===== Installation Complete at $(date) ====="
echo "All tools installed automatically without user intervention."
echo ""
echo "To use the CTF tools menu: ctf-menu or ~/ctf_tools/menu.sh"
echo ""
echo "Logs available at: $LOGFILE"
echo ""
echo "You may need to log out and back in once for all changes to take effect."

# Run a quick check to verify key tools were installed properly
echo "[+] Verifying installations..."
for tool in nmap python3 go ffuf jadx docker adb; do
  if command_exists $tool; then
      echo "✓ $tool installed successfully"
  else
      echo "✗ $tool installation may have failed"
  fi
done

# Remove password timeout for the current session
sudo -k

# Kill tail process if it's still running
cleanup
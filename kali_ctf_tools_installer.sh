#!/bin/bash

################################################################################
# Kali Linux CTF Tools Installation Script with Visual Progress
# Optimized for fresh Kali Linux installations
# Version 3.0 - Kali Edition
################################################################################

# Set noninteractive mode
export DEBIAN_FRONTEND=noninteractive

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Progress tracking
TOTAL_STEPS=30
CURRENT_STEP=0
START_TIME=$(date +%s)

# Installation tracking arrays
declare -A INSTALLED_TOOLS
declare -A FAILED_TOOLS
declare -A SKIPPED_TOOLS

# Log file
LOGFILE="/tmp/kali_ctf_install_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "$LOGFILE") 2>&1

################################################################################
# Visual Functions
################################################################################

# Print a fancy header
print_header() {
    clear
    echo -e "${CYAN}${BOLD}"
    echo "╔════════════════════════════════════════════════════════════════════╗"
    echo "║                                                                    ║"
    echo "║        🛡️  KALI LINUX CTF TOOLS INSTALLER 🛡️                      ║"
    echo "║                                                                    ║"
    echo "║        Comprehensive CTF Tool Suite with Visual Progress          ║"
    echo "║                                                                    ║"
    echo "╚════════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Print section header
print_section() {
    local title="$1"
    echo -e "\n${BLUE}${BOLD}╔════════════════════════════════════════════════════════════════════╗${NC}"
    printf "${BLUE}${BOLD}║${NC} %-66s ${BLUE}${BOLD}║${NC}\n" "$title"
    echo -e "${BLUE}${BOLD}╚════════════════════════════════════════════════════════════════════╝${NC}\n"
}

# Progress bar
show_progress() {
    local current=$1
    local total=$2
    local message="$3"
    local percent=$((current * 100 / total))
    local filled=$((percent / 2))
    local empty=$((50 - filled))
    
    # Calculate elapsed and estimated time
    local current_time=$(date +%s)
    local elapsed=$((current_time - START_TIME))
    local estimated_total=$((elapsed * total / current))
    local remaining=$((estimated_total - elapsed))
    
    # Format times
    local elapsed_min=$((elapsed / 60))
    local elapsed_sec=$((elapsed % 60))
    local remaining_min=$((remaining / 60))
    local remaining_sec=$((remaining % 60))
    
    # Build progress bar
    local bar="["
    for ((i=0; i<filled; i++)); do bar+="█"; done
    for ((i=0; i<empty; i++)); do bar+="░"; done
    bar+="]"
    
    # Print progress
    echo -ne "\r${YELLOW}${bar}${NC} ${GREEN}${percent}%${NC} - ${message}"
    echo -ne " ${CYAN}(Step $current/$total)${NC}"
    echo -ne " ${MAGENTA}[⏱ ${elapsed_min}m ${elapsed_sec}s | ~${remaining_min}m ${remaining_sec}s left]${NC}  "
}

# Spinner for long operations
spinner() {
    local pid=$1
    local message=$2
    local spin='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
    local i=0
    
    while kill -0 $pid 2>/dev/null; do
        i=$(( (i+1) %10 ))
        printf "\r${YELLOW}${spin:$i:1}${NC} ${message}..."
        sleep 0.1
    done
    printf "\r"
}

# Success message
print_success() {
    local tool=$1
    local time=$2
    echo -e "${GREEN}✓${NC} ${tool} $(printf '%.40s' '............................................................') ${CYAN}installed${NC} ${MAGENTA}(${time}s)${NC}"
}

# Error message
print_error() {
    local tool=$1
    local error=$2
    echo -e "${RED}✗${NC} ${tool} $(printf '%.40s' '............................................................') ${RED}failed${NC}"
    if [ -n "$error" ]; then
        echo -e "  ${RED}└─ Error: ${error}${NC}"
    fi
}

# Skip message
print_skip() {
    local tool=$1
    local reason=$2
    echo -e "${YELLOW}⊘${NC} ${tool} $(printf '%.40s' '............................................................') ${YELLOW}skipped${NC} ${CYAN}(${reason})${NC}"
}

################################################################################
# Helper Functions
################################################################################

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check if running on Kali
check_kali() {
    if [ ! -f /etc/os-release ]; then
        echo -e "${RED}Error: Cannot detect OS${NC}"
        return 1
    fi
    
    if ! grep -q "Kali" /etc/os-release; then
        echo -e "${YELLOW}Warning: This script is optimized for Kali Linux${NC}"
        echo -e "${YELLOW}Detected: $(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)${NC}"
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            return 1
        fi
    fi
    return 0
}

# Update step counter
update_step() {
    CURRENT_STEP=$((CURRENT_STEP + 1))
    show_progress $CURRENT_STEP $TOTAL_STEPS "$1"
}

# Install tool with error handling
install_tool() {
    local tool_name=$1
    local install_cmd=$2
    local check_cmd=${3:-$tool_name}
    
    local start=$(date +%s)
    
    if command_exists "$check_cmd"; then
        SKIPPED_TOOLS[$tool_name]="already installed"
        print_skip "$tool_name" "already installed"
        return 0
    fi
    
    if eval "$install_cmd" >/dev/null 2>&1; then
        local end=$(date +%s)
        local duration=$((end - start))
        INSTALLED_TOOLS[$tool_name]=$duration
        print_success "$tool_name" "$duration"
        return 0
    else
        FAILED_TOOLS[$tool_name]="installation failed"
        print_error "$tool_name" "installation failed"
        return 1
    fi
}

################################################################################
# Main Installation Functions
################################################################################

# System update
system_update() {
    print_section "System Update & Package Repository Refresh"
    update_step "Updating package lists"
    
    echo -e "${CYAN}Updating apt repositories...${NC}"
    sudo apt-get update -qq &
    spinner $! "Updating repositories"
    
    echo -e "${CYAN}Upgrading existing packages...${NC}"
    sudo apt-get upgrade -y -qq &
    spinner $! "Upgrading packages"
    
    echo -e "${GREEN}✓ System updated successfully${NC}\n"
}

# Install essential dependencies
install_dependencies() {
    print_section "📦 Installing Essential Dependencies"
    update_step "Installing build tools"
    
    local deps="build-essential curl wget git unzip zip python3-pip python3-dev python3-venv \
                openjdk-17-jdk apt-transport-https ca-certificates gnupg lsb-release \
                libssl-dev libffi-dev software-properties-common cmake"
    
    echo -e "${CYAN}Installing core dependencies...${NC}"
    sudo apt-get install -y -qq $deps
    echo -e "${GREEN}✓ Dependencies installed${NC}\n"
}

# Install Go
install_go() {
    print_section "🔵 Installing Go Programming Language"
    update_step "Installing Go"
    
    if command_exists go; then
        print_skip "Go" "already installed"
        export PATH=$PATH:/usr/local/go/bin:$(go env GOPATH)/bin
        return
    fi
    
    local start=$(date +%s)
    GO_VERSION="1.21.6"
    
    echo -e "${CYAN}Downloading Go ${GO_VERSION}...${NC}"
    wget -q https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz &
    spinner $! "Downloading Go"
    
    sudo tar -C /usr/local -xzf go${GO_VERSION}.linux-amd64.tar.gz
    rm go${GO_VERSION}.linux-amd64.tar.gz
    
    # Add to PATH
    if ! grep -q "/usr/local/go/bin" ~/.bashrc; then
        echo 'export PATH=$PATH:/usr/local/go/bin:$(go env GOPATH)/bin' >> ~/.bashrc
        echo 'export GOPATH=$(go env GOPATH)' >> ~/.bashrc
    fi
    
    export PATH=$PATH:/usr/local/go/bin
    export GOPATH=$(go env GOPATH || echo "$HOME/go")
    mkdir -p $GOPATH/bin
    
    local end=$(date +%s)
    print_success "Go" "$((end - start))"
}

# Web Application Testing Tools
install_web_tools() {
    print_section "🌐 Web Application Testing Tools"
    update_step "Installing web testing tools"
    
    # Burp Suite
    if [ ! -f ~/tools/burpsuite.jar ]; then
        echo -e "${CYAN}Downloading Burp Suite Community...${NC}"
        mkdir -p ~/tools
        wget -q -O ~/tools/burpsuite.jar "https://portswigger.net/burp/releases/download?product=community&version=latest&type=jar" &
        spinner $! "Downloading Burp Suite"
        print_success "Burp Suite" "downloaded"
    else
        print_skip "Burp Suite" "already downloaded"
    fi
    
    # SQLMap
    install_tool "sqlmap" "sudo pip3 install sqlmap --quiet"
    
    # ffuf
    install_tool "ffuf" "go install github.com/ffuf/ffuf@latest"
    
    # gobuster
    install_tool "gobuster" "sudo apt-get install -y -qq gobuster"
    
    # wfuzz
    install_tool "wfuzz" "sudo apt-get install -y -qq wfuzz"
    
    # XSStrike
    if [ ! -d ~/tools/XSStrike ]; then
        git clone --quiet https://github.com/s0md3v/XSStrike ~/tools/XSStrike
        pip3 install -r ~/tools/XSStrike/requirements.txt --quiet
        print_success "XSStrike" "cloned"
    else
        print_skip "XSStrike" "already installed"
    fi
    
    # OWASP ZAP
    install_tool "zaproxy" "sudo apt-get install -y -qq zaproxy"
}

# Binary Exploitation Tools
install_binary_tools() {
    print_section "🔧 Binary Exploitation & Reverse Engineering Tools"
    update_step "Installing binary analysis tools"
    
    # GDB with plugins
    install_tool "gdb" "sudo apt-get install -y -qq gdb gdb-multiarch"
    
    # Install GEF
    if [ ! -f ~/.gdbinit-gef.py ]; then
        echo -e "${CYAN}Installing GEF for GDB...${NC}"
        wget -q -O ~/.gdbinit-gef.py https://github.com/hugsy/gef/raw/master/gef.py
        echo "source ~/.gdbinit-gef.py" >> ~/.gdbinit
        print_success "GEF" "installed"
    else
        print_skip "GEF" "already installed"
    fi
    
    # pwntools
    install_tool "pwntools" "pip3 install pwntools --quiet"
    
    # ROPgadget
    install_tool "ROPgadget" "pip3 install ROPgadget --quiet"
    
    # radare2
    install_tool "radare2" "sudo apt-get install -y -qq radare2"
    
    # Ghidra
    install_tool "ghidra" "sudo apt-get install -y -qq ghidra"
    
    # patchelf
    install_tool "patchelf" "sudo apt-get install -y -qq patchelf"
    
    # checksec
    install_tool "checksec" "sudo apt-get install -y -qq checksec"
}

# Cryptography Tools
install_crypto_tools() {
    print_section "🔐 Cryptography Tools"
    update_step "Installing crypto tools"
    
    # RsaCtfTool
    if [ ! -d ~/tools/RsaCtfTool ]; then
        git clone --quiet https://github.com/RsaCtfTool/RsaCtfTool ~/tools/RsaCtfTool
        pip3 install -r ~/tools/RsaCtfTool/requirements.txt --quiet
        print_success "RsaCtfTool" "cloned"
    else
        print_skip "RsaCtfTool" "already installed"
    fi
    
    # hashcat
    install_tool "hashcat" "sudo apt-get install -y -qq hashcat"
    
    # john
    install_tool "john" "sudo apt-get install -y -qq john"
    
    # xortool
    install_tool "xortool" "pip3 install xortool --quiet"
}

# Forensics Tools
install_forensics_tools() {
    print_section "🔍 Digital Forensics Tools"
    update_step "Installing forensics tools"
    
    # binwalk
    install_tool "binwalk" "sudo apt-get install -y -qq binwalk"
    
    # foremost
    install_tool "foremost" "sudo apt-get install -y -qq foremost"
    
    # exiftool
    install_tool "exiftool" "sudo apt-get install -y -qq exiftool"
    
    # steghide
    install_tool "steghide" "sudo apt-get install -y -qq steghide"
    
    # volatility3
    if [ ! -d ~/tools/volatility3 ]; then
        git clone --quiet https://github.com/volatilityfoundation/volatility3 ~/tools/volatility3
        cd ~/tools/volatility3 && pip3 install -r requirements.txt --quiet
        print_success "Volatility3" "cloned"
    else
        print_skip "Volatility3" "already installed"
    fi
    
    # Autopsy
    install_tool "autopsy" "sudo apt-get install -y -qq autopsy"
}

# OSINT Tools
install_osint_tools() {
    print_section "🕵️ OSINT & Reconnaissance Tools"
    update_step "Installing OSINT tools"
    
    # theHarvester
    install_tool "theHarvester" "sudo apt-get install -y -qq theharvester"
    
    # Sherlock
    if [ ! -d ~/tools/sherlock ]; then
        git clone --quiet https://github.com/sherlock-project/sherlock ~/tools/sherlock
        cd ~/tools/sherlock && pip3 install -r requirements.txt --quiet
        print_success "Sherlock" "cloned"
    else
        print_skip "Sherlock" "already installed"
    fi
    
    # subfinder
    install_tool "subfinder" "go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
    
    # httpx
    install_tool "httpx" "go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest"
    
    # Amass
    install_tool "amass" "go install -v github.com/owasp-amass/amass/v4/...@master"
    
    # waybackurls
    install_tool "waybackurls" "go install github.com/tomnomnom/waybackurls@latest"
}

# Mobile Security Tools
install_mobile_tools() {
    print_section "📱 Mobile Security Analysis Tools"
    update_step "Installing mobile tools"
    
    # adb
    install_tool "adb" "sudo apt-get install -y -qq adb fastboot"
    
    # jadx
    if [ ! -d ~/tools/jadx ]; then
        JADX_VERSION="1.4.9"
        wget -q https://github.com/skylot/jadx/releases/download/v${JADX_VERSION}/jadx-${JADX_VERSION}.zip
        unzip -q jadx-${JADX_VERSION}.zip -d ~/tools/jadx
        rm jadx-${JADX_VERSION}.zip
        sudo ln -sf ~/tools/jadx/bin/jadx /usr/local/bin/jadx
        sudo ln -sf ~/tools/jadx/bin/jadx-gui /usr/local/bin/jadx-gui
        print_success "jadx" "installed"
    else
        print_skip "jadx" "already installed"
    fi
    
    # apktool
    install_tool "apktool" "sudo apt-get install -y -qq apktool"
    
    # frida-tools
    install_tool "frida" "pip3 install frida frida-tools --quiet"
    
    # objection
    install_tool "objection" "pip3 install objection --quiet"
    
    # MobSF (Docker)
    if command_exists docker; then
        if ! docker ps -a | grep -q mobsf; then
            echo -e "${CYAN}Setting up MobSF...${NC}"
            docker pull opensecurity/mobile-security-framework-mobsf:latest >/dev/null 2>&1 &
            spinner $! "Pulling MobSF Docker image"
            print_success "MobSF" "docker ready"
        else
            print_skip "MobSF" "already configured"
        fi
    fi
}

# Network Analysis Tools
install_network_tools() {
    print_section "🌊 Network Analysis & Scanning Tools"
    update_step "Installing network tools"
    
    # nmap
    install_tool "nmap" "sudo apt-get install -y -qq nmap"
    
    # masscan
    install_tool "masscan" "sudo apt-get install -y -qq masscan"
    
    # wireshark
    install_tool "wireshark" "sudo apt-get install -y -qq wireshark tshark"
    
    # tcpdump
    install_tool "tcpdump" "sudo apt-get install -y -qq tcpdump"
    
    # netcat
    install_tool "netcat" "sudo apt-get install -y -qq netcat-traditional netcat-openbsd"
}

# Password Cracking Tools
install_password_tools() {
    print_section "🔓 Password Cracking & Authentication Tools"
    update_step "Installing password tools"
    
    # hydra
    install_tool "hydra" "sudo apt-get install -y -qq hydra"
    
    # hashcat (if not already installed)
    install_tool "hashcat" "sudo apt-get install -y -qq hashcat"
    
    # john (if not already installed)
    install_tool "john" "sudo apt-get install -y -qq john"
    
    # crackstation wordlist
    if [ ! -d ~/wordlists/crackstation ]; then
        mkdir -p ~/wordlists/crackstation
        echo -e "${CYAN}Downloading Crackstation wordlist (this may take a while)...${NC}"
        wget -q -O ~/wordlists/crackstation/crackstation.txt.gz \
            https://crackstation.net/files/crackstation.txt.gz &
        spinner $! "Downloading Crackstation wordlist"
        gunzip ~/wordlists/crackstation/crackstation.txt.gz
        print_success "Crackstation Wordlist" "downloaded"
    else
        print_skip "Crackstation Wordlist" "already exists"
    fi
}

# Docker installation
install_docker() {
    print_section "🐳 Docker & Container Tools"
    update_step "Installing Docker"
    
    if ! command_exists docker; then
        echo -e "${CYAN}Installing Docker...${NC}"
        sudo apt-get install -y -qq docker.io docker-compose
        sudo systemctl enable docker
        sudo systemctl start docker
        sudo usermod -aG docker $USER
        sudo chmod 666 /var/run/docker.sock
        print_success "Docker" "installed"
    else
        print_skip "Docker" "already installed"
    fi
}

# Wordlists
install_wordlists() {
    print_section "📚 Wordlists & Dictionaries"
    update_step "Installing wordlists"
    
    # SecLists
    if [ ! -d ~/wordlists/SecLists ]; then
        echo -e "${CYAN}Cloning SecLists repository...${NC}"
        git clone --quiet https://github.com/danielmiessler/SecLists ~/wordlists/SecLists &
        spinner $! "Cloning SecLists"
        print_success "SecLists" "cloned"
    else
        print_skip "SecLists" "already exists"
    fi
    
    # PayloadsAllTheThings
    if [ ! -d ~/wordlists/PayloadsAllTheThings ]; then
        git clone --quiet https://github.com/swisskyrepo/PayloadsAllTheThings ~/wordlists/PayloadsAllTheThings &
        spinner $! "Cloning PayloadsAllTheThings"
        print_success "PayloadsAllTheThings" "cloned"
    else
        print_skip "PayloadsAllTheThings" "already exists"
    fi
}

# Setup aliases and shortcuts
setup_environment() {
    print_section "⚙️ Environment Configuration"
    update_step "Configuring environment"
    
    # Create aliases
    cat > ~/.bash_aliases << 'EOF'
# CTF Tool Aliases
alias burp='java -jar ~/tools/burpsuite.jar &'
alias volatility='python3 ~/tools/volatility3/vol.py'
alias sherlock='python3 ~/tools/sherlock/sherlock.py'
alias xsstrike='python3 ~/tools/XSStrike/xsstrike.py'
alias rsactftool='python3 ~/tools/RsaCtfTool/RsaCtfTool.py'
alias mobsf='docker run -it -p 8000:8000 opensecurity/mobile-security-framework-mobsf:latest'

# Quick navigation
alias ctf='cd ~/ctf && ls -la'
alias tools='cd ~/tools && ls -la'
alias wordlists='cd ~/wordlists && ls -la'
EOF
    
    # Create CTF workspace
    mkdir -p ~/ctf/{web,crypto,pwn,rev,forensics,misc,mobile,network}
    
    # Create quick launcher script
    cat > ~/tools/ctf-menu.sh << 'EOF'
#!/bin/bash
while true; do
    clear
    echo "╔════════════════════════════════════════════════╗"
    echo "║           CTF Tools Quick Launcher             ║"
    echo "╚════════════════════════════════════════════════╝"
    echo "1. Burp Suite"
    echo "2. OWASP ZAP"
    echo "3. Ghidra"
    echo "4. Wireshark"
    echo "5. jadx-gui"
    echo "6. MobSF (Docker)"
    echo "7. Exit"
    echo "════════════════════════════════════════════════"
    read -p "Select tool [1-7]: " choice
    case $choice in
        1) java -jar ~/tools/burpsuite.jar & ;;
        2) zaproxy & ;;
        3) ghidra & ;;
        4) sudo wireshark & ;;
        5) jadx-gui & ;;
        6) xdg-open http://localhost:8000 && docker run -it -p 8000:8000 opensecurity/mobile-security-framework-mobsf:latest ;;
        7) exit 0 ;;
        *) echo "Invalid option" ;;
    esac
    read -p "Press enter to continue..."
done
EOF
    chmod +x ~/tools/ctf-menu.sh
    
    print_success "Environment Configuration" "completed"
}

# Install zsh and oh-my-zsh (optional but recommended)
setup_zsh() {
    print_section "🐚 Terminal Enhancement (Optional)"
    update_step "Setting up Zsh"
    
    read -p "Install Zsh with Oh-My-Zsh? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_tool "zsh" "sudo apt-get install -y -qq zsh"
        
        if [ ! -d ~/.oh-my-zsh ]; then
            echo -e "${CYAN}Installing Oh-My-Zsh...${NC}"
            sh -c "$(wget -O- https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
            print_success "Oh-My-Zsh" "installed"
        fi
    else
        print_skip "Zsh" "user declined"
    fi
}

# Final summary
print_summary() {
    clear
    print_header
    
    local end_time=$(date +%s)
    local total_time=$((end_time - START_TIME))
    local total_min=$((total_time / 60))
    local total_sec=$((total_time % 60))
    
    echo -e "${GREEN}${BOLD}"
    echo "╔════════════════════════════════════════════════════════════════════╗"
    echo "║                    INSTALLATION COMPLETE! 🎉                       ║"
    echo "╚════════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    echo -e "${CYAN}${BOLD}📊 Installation Summary:${NC}"
    echo -e "├─ ${GREEN}Successfully Installed: ${#INSTALLED_TOOLS[@]} tools${NC}"
    echo -e "├─ ${YELLOW}Skipped (Already Installed): ${#SKIPPED_TOOLS[@]} tools${NC}"
    echo -e "├─ ${RED}Failed: ${#FAILED_TOOLS[@]} tools${NC}"
    echo -e "└─ ${MAGENTA}Total Time: ${total_min}m ${total_sec}s${NC}"
    echo ""
    
    if [ ${#INSTALLED_TOOLS[@]} -gt 0 ]; then
        echo -e "${GREEN}${BOLD}✓ Successfully Installed Tools:${NC}"
        for tool in "${!INSTALLED_TOOLS[@]}"; do
            echo -e "  ${GREEN}•${NC} $tool (${INSTALLED_TOOLS[$tool]}s)"
        done
        echo ""
    fi
    
    if [ ${#FAILED_TOOLS[@]} -gt 0 ]; then
        echo -e "${RED}${BOLD}✗ Failed Installations:${NC}"
        for tool in "${!FAILED_TOOLS[@]}"; do
            echo -e "  ${RED}•${NC} $tool - ${FAILED_TOOLS[$tool]}"
        done
        echo ""
    fi
    
    echo -e "${CYAN}${BOLD}🚀 Quick Start Guide:${NC}"
    echo -e "├─ ${YELLOW}Launch CTF menu:${NC} ~/tools/ctf-menu.sh"
    echo -e "├─ ${YELLOW}Burp Suite:${NC} burp"
    echo -e "├─ ${YELLOW}CTF workspace:${NC} ctf"
    echo -e "├─ ${YELLOW}Tools directory:${NC} tools"
    echo -e "└─ ${YELLOW}Wordlists:${NC} wordlists"
    echo ""
    
    echo -e "${CYAN}${BOLD}📝 Important Notes:${NC}"
    echo -e "├─ Log file saved to: ${LOGFILE}"
    echo -e "├─ Restart terminal or run: ${YELLOW}source ~/.bashrc${NC}"
    echo -e "└─ For Docker to work without sudo, logout and login again"
    echo ""
    
    echo -e "${GREEN}${BOLD}Happy Hacking! 🛡️${NC}"
    echo ""
}

################################################################################
# Main Execution
################################################################################

main() {
    # Check if running on Kali
    print_header
    if ! check_kali; then
        echo -e "${RED}Installation aborted.${NC}"
        exit 1
    fi
    
    echo -e "${CYAN}Starting installation in 3 seconds...${NC}"
    sleep 3
    
    # Run installation steps
    system_update
    install_dependencies
    install_go
    install_docker
    install_web_tools
    install_binary_tools
    install_crypto_tools
    install_forensics_tools
    install_osint_tools
    install_mobile_tools
    install_network_tools
    install_password_tools
    install_wordlists
    setup_environment
    setup_zsh
    
    # Show final summary
    print_summary
}

# Run main function
main
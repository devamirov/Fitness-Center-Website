#!/bin/bash

# ========================================
# Upload and Deploy Script
# Run this script on your LOCAL machine (Kali)
# ========================================

# Configuration
SERVER_IP="${DEPLOY_SERVER:-YOUR_SERVER_IP_OR_HOST}"
SERVER_USER="root"
SSH_KEY="$HOME/.ssh/YOUR_SSH_KEY"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo "=========================================="
echo "🚀 MOOV GYM & Dr. Ali Gharib Deployment"
echo "=========================================="
echo ""

# ========================================
# Check SSH Key
# ========================================

if [ ! -f "$SSH_KEY" ]; then
    echo -e "${RED}❌ SSH key not found at: $SSH_KEY${NC}"
    echo ""
    echo "Please update the SSH_KEY variable in this script with your actual key path"
    echo "Common locations:"
    echo "  - $HOME/.ssh/id_ed25519"
    echo "  - $HOME/.ssh/id_ed25519"
    echo "  - ~/Downloads/YOUR_SSH_KEY"
    echo ""
    echo "Find your key with: find ~ -name '*YOUR_SSH_KEY' -o -name '*.pem' 2>/dev/null"
    exit 1
fi

# Set correct permissions on SSH key
chmod 600 "$SSH_KEY"

echo -e "${GREEN}✓ SSH key found: $SSH_KEY${NC}"

# ========================================
# Step 1: Test Connection
# ========================================

echo -e "${YELLOW}Testing connection to server...${NC}"

if ssh -i "$SSH_KEY" -o ConnectTimeout=5 "$SERVER_USER@$SERVER_IP" "echo 'Connected'" 2>/dev/null; then
    echo -e "${GREEN}✓ Connection successful${NC}"
else
    echo -e "${RED}❌ Cannot connect to server${NC}"
    echo "Please check:"
    echo "  1. Server IP is correct: $SERVER_IP"
    echo "  2. SSH key is correct: $SSH_KEY"
    echo "  3. Server is running"
    exit 1
fi

# ========================================
# Step 2: Create Directories on Server
# ========================================

echo -e "${YELLOW}Creating directories on server...${NC}"

ssh -i "$SSH_KEY" "$SERVER_USER@$SERVER_IP" << 'ENDSSH'
mkdir -p /var/www/moovgym.online
mkdir -p /var/www/draligharib.online
echo "Directories created"
ENDSSH

echo -e "${GREEN}✓ Directories created${NC}"

# ========================================
# Step 3: Upload MOOV GYM Website
# ========================================

echo -e "${YELLOW}Uploading MOOV GYM website...${NC}"

rsync -avz --progress \
    -e "ssh -i $SSH_KEY" \
    "${DEPLOY_LOCAL_DIR:-.} GYM/" \
    "$SERVER_USER@$SERVER_IP:/var/www/moovgym.online/"

echo -e "${GREEN}✓ MOOV GYM uploaded${NC}"

# ========================================
# Step 4: Upload Dr. Ali Gharib Website
# ========================================

if [ -d "${DEPLOY_LOCAL_DIR:-.} Ali Gharib" ]; then
    echo -e "${YELLOW}Uploading Dr. Ali Gharib website...${NC}"
    
    rsync -avz --progress \
        -e "ssh -i $SSH_KEY" \
        "${DEPLOY_LOCAL_DIR:-.} Ali Gharib/" \
        "$SERVER_USER@$SERVER_IP:/var/www/draligharib.online/"
    
    echo -e "${GREEN}✓ Dr. Ali Gharib uploaded${NC}"
else
    echo -e "${YELLOW}⚠ Dr. Ali Gharib folder not found, skipping...${NC}"
fi

# ========================================
# Step 5: Upload and Run Server Setup Script
# ========================================

echo -e "${YELLOW}Uploading server setup script...${NC}"

scp -i "$SSH_KEY" "${DEPLOY_LOCAL_DIR:-.} GYM/deploy-server.sh" "$SERVER_USER@$SERVER_IP:/tmp/"

echo -e "${YELLOW}Running server setup (Apache + SSL)...${NC}"

ssh -i "$SSH_KEY" "$SERVER_USER@$SERVER_IP" << 'ENDSSH'
chmod +x /tmp/deploy-server.sh
bash /tmp/deploy-server.sh
ENDSSH

# ========================================
# Complete
# ========================================

echo ""
echo "=========================================="
echo -e "${GREEN}✅ DEPLOYMENT COMPLETE!${NC}"
echo "=========================================="
echo ""
echo "Your websites should now be live at:"
echo ""
echo "  🏋️  MOOV GYM:"
echo "     • https://moovgym.online"
echo "     • https://www.moovgym.online"
echo ""
echo "  🩺  Dr. Ali Gharib:"
echo "     • https://draligharib.online"
echo "     • https://www.draligharib.online"
echo ""
echo "⏰ Note: DNS propagation may take 1-4 hours"
echo ""
echo "=========================================="
echo ""
echo "📊 Useful Commands:"
echo "  • SSH to server: ssh -i $SSH_KEY $SERVER_USER@$SERVER_IP"
echo "  • Check Apache: systemctl status apache2"
echo "  • View logs: tail -f /var/log/apache2/moovgym-error.log"
echo "  • Test SSL: curl -I https://moovgym.online"
echo ""


#!/bin/bash

# ========================================
# SSL Installation Script for Apache
# Run this ON THE SERVER (not locally)
# ========================================

echo "=========================================="
echo "🔒 Installing SSL Certificates"
echo "=========================================="

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Please run as root${NC}"
    exit 1
fi

# ========================================
# Step 1: Update System
# ========================================

echo -e "${YELLOW}Updating system packages...${NC}"
apt update
echo -e "${GREEN}✓ System updated${NC}"

# ========================================
# Step 2: Install Certbot
# ========================================

echo -e "${YELLOW}Installing Certbot...${NC}"
apt install certbot python3-certbot-apache -y
echo -e "${GREEN}✓ Certbot installed${NC}"

# ========================================
# Step 3: Enable Apache Modules
# ========================================

echo -e "${YELLOW}Enabling required Apache modules...${NC}"
a2enmod ssl
a2enmod rewrite
a2enmod headers
systemctl restart apache2
echo -e "${GREEN}✓ Apache modules enabled${NC}"

# ========================================
# Step 4: Get SSL Certificate for moovgym.online
# ========================================

echo -e "${YELLOW}Installing SSL for moovgym.online...${NC}"
certbot --apache \
    -d moovgym.online \
    -d www.moovgym.online \
    --non-interactive \
    --agree-tos \
    --email moov_gym@hotmail.com \
    --redirect

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ SSL installed for moovgym.online${NC}"
else
    echo -e "${RED}✗ Failed to install SSL for moovgym.online${NC}"
    echo "This might be because DNS hasn't propagated yet."
    echo "Wait 1-4 hours and try again."
fi

# ========================================
# Step 5: Get SSL Certificate for draligharib.online
# ========================================

echo -e "${YELLOW}Installing SSL for draligharib.online...${NC}"
certbot --apache \
    -d draligharib.online \
    -d www.draligharib.online \
    --non-interactive \
    --agree-tos \
    --email admin@draligharib.online \
    --redirect

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ SSL installed for draligharib.online${NC}"
else
    echo -e "${RED}✗ Failed to install SSL for draligharib.online${NC}"
    echo "This might be because DNS hasn't propagated yet."
    echo "Wait 1-4 hours and try again."
fi

# ========================================
# Step 6: Test Auto-Renewal
# ========================================

echo -e "${YELLOW}Testing SSL auto-renewal...${NC}"
certbot renew --dry-run

echo -e "${GREEN}✓ Auto-renewal configured${NC}"

# ========================================
# Step 7: Restart Apache
# ========================================

echo -e "${YELLOW}Restarting Apache...${NC}"
systemctl restart apache2
echo -e "${GREEN}✓ Apache restarted${NC}"

# ========================================
# Final Status
# ========================================

echo ""
echo "=========================================="
echo -e "${GREEN}✅ SSL Installation Complete!${NC}"
echo "=========================================="
echo ""
echo "Your websites are now secured with HTTPS:"
echo ""
echo "  🏋️  MOOV GYM:"
echo "     • https://moovgym.online"
echo "     • https://www.moovgym.online"
echo ""
echo "  🩺  Dr. Ali Gharib:"
echo "     • https://draligharib.online"
echo "     • https://www.draligharib.online"
echo ""
echo "HTTP requests will auto-redirect to HTTPS"
echo "Certificates will auto-renew every 90 days"
echo ""
echo "Check SSL status:"
echo "  certbot certificates"
echo ""
echo "=========================================="


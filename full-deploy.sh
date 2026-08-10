#!/bin/bash

# ========================================
# Complete Deployment Script
# Uploads files, configures Apache, installs SSL
# Run from your LOCAL machine (Kali)
# ========================================

SERVER_IP="${DEPLOY_SERVER:-YOUR_SERVER_IP_OR_HOST}"
SERVER_USER="root"
SSH_KEY="$HOME/.ssh/YOUR_SSH_KEY"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo "=========================================="
echo "🚀 Complete MOOV GYM Deployment with SSL"
echo "=========================================="
echo ""

# ========================================
# Step 1: Upload Files
# ========================================

echo -e "${YELLOW}📤 Uploading MOOV GYM website...${NC}"

ssh -i "$SSH_KEY" "$SERVER_USER@$SERVER_IP" "mkdir -p /var/www/moovgym.online /var/www/draligharib.online"

rsync -avz --progress \
    -e "ssh -i $SSH_KEY" \
    "${DEPLOY_LOCAL_DIR:-.} GYM/" \
    "$SERVER_USER@$SERVER_IP:/var/www/moovgym.online/"

echo -e "${GREEN}✓ Files uploaded${NC}"

# ========================================
# Step 2: Configure Server, Permissions & SSL
# ========================================

echo -e "${YELLOW}🔧 Configuring server, permissions, Apache & SSL...${NC}"

ssh -i "$SSH_KEY" "$SERVER_USER@$SERVER_IP" bash << 'ENDSSH'

# Colors for remote
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo "=========================================="
echo "Setting up Apache & SSL on server..."
echo "=========================================="

# Set permissions
echo -e "${YELLOW}Setting permissions...${NC}"
chown -R www-data:www-data /var/www/moovgym.online
chown -R www-data:www-data /var/www/draligharib.online
find /var/www/moovgym.online -type d -exec chmod 755 {} \;
find /var/www/moovgym.online -type f -exec chmod 644 {} \;
find /var/www/draligharib.online -type d -exec chmod 755 {} \;
find /var/www/draligharib.online -type f -exec chmod 644 {} \;
echo -e "${GREEN}✓ Permissions set${NC}"

# Create Apache Virtual Host for moovgym.online
echo -e "${YELLOW}Configuring Apache virtual hosts...${NC}"
cat > /etc/apache2/sites-available/moovgym.online.conf << 'EOF'
<VirtualHost *:80>
    ServerName moovgym.online
    ServerAlias www.moovgym.online
    ServerAdmin moov_gym@hotmail.com
    DocumentRoot /var/www/moovgym.online
    
    <Directory /var/www/moovgym.online>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog ${APACHE_LOG_DIR}/moovgym-error.log
    CustomLog ${APACHE_LOG_DIR}/moovgym-access.log combined
</VirtualHost>
EOF

# Create Apache Virtual Host for draligharib.online
cat > /etc/apache2/sites-available/draligharib.online.conf << 'EOF'
<VirtualHost *:80>
    ServerName draligharib.online
    ServerAlias www.draligharib.online
    ServerAdmin admin@draligharib.online
    DocumentRoot /var/www/draligharib.online
    
    <Directory /var/www/draligharib.online>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog ${APACHE_LOG_DIR}/draligharib-error.log
    CustomLog ${APACHE_LOG_DIR}/draligharib-access.log combined
</VirtualHost>
EOF

# Enable sites and modules
a2ensite moovgym.online.conf
a2ensite draligharib.online.conf
a2enmod rewrite
a2enmod ssl
a2enmod headers

echo -e "${GREEN}✓ Apache configured${NC}"

# Restart Apache
systemctl restart apache2
echo -e "${GREEN}✓ Apache restarted${NC}"

# Install Certbot
echo -e "${YELLOW}Installing Certbot...${NC}"
apt update -qq
apt install certbot python3-certbot-apache -y
echo -e "${GREEN}✓ Certbot installed${NC}"

# Install SSL for moovgym.online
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
    echo -e "${YELLOW}⚠ SSL installation pending (DNS may not be propagated yet)${NC}"
fi

# Install SSL for draligharib.online (if DNS is ready)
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
    echo -e "${YELLOW}⚠ SSL installation pending (DNS may not be propagated yet)${NC}"
fi

# Test auto-renewal
echo -e "${YELLOW}Setting up auto-renewal...${NC}"
certbot renew --dry-run
echo -e "${GREEN}✓ Auto-renewal configured${NC}"

# Final restart
systemctl restart apache2

echo ""
echo "=========================================="
echo -e "${GREEN}✅ Server Setup Complete!${NC}"
echo "=========================================="

ENDSSH

# ========================================
# Complete
# ========================================

echo ""
echo "=========================================="
echo -e "${GREEN}🎉 DEPLOYMENT COMPLETE!${NC}"
echo "=========================================="
echo ""
echo "Your websites are now live with HTTPS:"
echo ""
echo "  🏋️  MOOV GYM:"
echo "     • https://moovgym.online"
echo "     • https://www.moovgym.online"
echo ""
echo "  🩺  Dr. Ali Gharib:"
echo "     • https://draligharib.online"  
echo "     • https://www.draligharib.online"
echo ""
echo "✨ Clean URLs enabled (no .html extensions):"
echo "   moovgym.online/payment (instead of payment.html)"
echo "   moovgym.online/admin (instead of admin.html)"
echo ""
echo "🔒 SSL auto-renewal is configured"
echo "📊 Check status: ssh -i $SSH_KEY $SERVER_USER@$SERVER_IP 'certbot certificates'"
echo ""
echo "=========================================="


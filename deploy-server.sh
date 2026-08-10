#!/bin/bash

# ========================================
# MOOV GYM & Dr. Ali Gharib - Server Setup Script
# Run this script on your YOUR_SSH_KEY server (YOUR_SERVER_IP_OR_HOST)
# ========================================

echo "=========================================="
echo "🚀 Starting Server Setup..."
echo "=========================================="

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ========================================
# Step 1: Set Permissions
# ========================================

echo -e "${YELLOW}Step 1: Setting correct permissions...${NC}"

# Set ownership to Apache user
chown -R www-data:www-data /var/www/moovgym.online
chown -R www-data:www-data /var/www/draligharib.online

# Set permissions (755 for directories, 644 for files)
find /var/www/moovgym.online -type d -exec chmod 755 {} \;
find /var/www/moovgym.online -type f -exec chmod 644 {} \;
find /var/www/draligharib.online -type d -exec chmod 755 {} \;
find /var/www/draligharib.online -type f -exec chmod 644 {} \;

echo -e "${GREEN}✓ Permissions set successfully${NC}"

# ========================================
# Step 2: Configure Apache Virtual Hosts
# ========================================

echo -e "${YELLOW}Step 2: Configuring Apache Virtual Hosts...${NC}"

# Create virtual host for moovgym.online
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

# Create virtual host for draligharib.online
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

echo -e "${GREEN}✓ Virtual hosts configured${NC}"

# ========================================
# Step 3: Enable Sites
# ========================================

echo -e "${YELLOW}Step 3: Enabling sites...${NC}"

# Enable sites
a2ensite moovgym.online.conf
a2ensite draligharib.online.conf

# Enable required Apache modules
a2enmod rewrite
a2enmod ssl

# Test Apache configuration
apache2ctl configtest

# Restart Apache
systemctl restart apache2

echo -e "${GREEN}✓ Sites enabled and Apache restarted${NC}"

# ========================================
# Step 4: Install Certbot for SSL
# ========================================

echo -e "${YELLOW}Step 4: Installing Certbot for HTTPS...${NC}"

# Update packages
apt update

# Install Certbot
apt install certbot python3-certbot-apache -y

echo -e "${GREEN}✓ Certbot installed${NC}"

# ========================================
# Step 5: Get SSL Certificates
# ========================================

echo -e "${YELLOW}Step 5: Installing SSL certificates...${NC}"
echo -e "${YELLOW}You'll be prompted to enter an email address${NC}"

# Get SSL for moovgym.online
certbot --apache -d moovgym.online -d www.moovgym.online --non-interactive --agree-tos --email moov_gym@hotmail.com --redirect

# Get SSL for draligharib.online  
certbot --apache -d draligharib.online -d www.draligharib.online --non-interactive --agree-tos --email admin@draligharib.online --redirect

echo -e "${GREEN}✓ SSL certificates installed${NC}"

# ========================================
# Step 6: Setup Auto-Renewal
# ========================================

echo -e "${YELLOW}Step 6: Setting up automatic SSL renewal...${NC}"

# Test renewal
certbot renew --dry-run

echo -e "${GREEN}✓ Auto-renewal configured${NC}"

# ========================================
# Step 7: Configure Firewall
# ========================================

echo -e "${YELLOW}Step 7: Configuring firewall...${NC}"

# Allow HTTP and HTTPS
ufw allow 'Apache Full'
ufw allow 80/tcp
ufw allow 443/tcp

echo -e "${GREEN}✓ Firewall configured${NC}"

# ========================================
# Final Status
# ========================================

echo ""
echo "=========================================="
echo -e "${GREEN}✅ Setup Complete!${NC}"
echo "=========================================="
echo ""
echo "Your websites should now be accessible at:"
echo "  • https://moovgym.online"
echo "  • https://www.moovgym.online"
echo "  • https://draligharib.online"
echo "  • https://www.draligharib.online"
echo ""
echo "SSL certificates will auto-renew every 90 days"
echo ""
echo "Check Apache status: systemctl status apache2"
echo "View error logs: tail -f /var/log/apache2/moovgym-error.log"
echo ""
echo "=========================================="


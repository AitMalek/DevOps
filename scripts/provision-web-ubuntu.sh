# #!/bin/bash
# sudo apt-get update -y
# sudo apt-get install -y nginx git

# # Cloner un site GitHub (exemple)
# if [ ! -d "/var/www/html/.git" ]; then
#   sudo git clone https://github.com/startbootstrap/startbootstrap-landing-page.git /var/www/html/
# fi

# sudo systemctl enable nginx
# sudo systemctl restart nginx
# sudo ufw enable

echo "=== Début du provisioning du serveur web Ubuntu ==="

# Mise à jour du système
echo "Mise à jour du système..."
apt-get update -y
apt-get upgrade -y

# Installation des paquets nécessaires
echo "Installation des paquets..."
apt-get install -y nginx git curl wget unzip software-properties-common

# Configuration de Nginx
echo "Configuration de Nginx..."
systemctl start nginx
systemctl enable nginx

# Création du dossier website s'il n'existe pas
mkdir -p /var/www/html

# Clone d'un repository GitHub (exemple : site Bootstrap)
echo "Clonage du repository GitHub..."
cd /tmp
git clone https://github.com/startbootstrap/startbootstrap-creative.git website-content

# Copie du contenu du site
if [ -d "/tmp/website-content" ]; then
    cp -r /tmp/website-content/dist/* /var/www/html/
    echo "✅ Site web déployé depuis le repository GitHub"
fi

# Supprimer la page par défaut de Nginx
rm -f /var/www/html/index.nginx-debian.html



# Vérifier si un index.html existe, sinon en créer un
if [ ! -f "/var/www/html/index.html" ]; then
    echo "<h1> Site DevOps déployé avec succès !</h1>" > /var/www/html/index.html
fi

# Recharger Nginx
systemctl restart nginx


# Configuration du firewall
echo "Configuration du firewall..."
ufw --force enable
ufw allow ssh
ufw allow http
ufw allow https
ufw allow from 192.168.56.0/24


# Test final de Nginx
if systemctl is-active --quiet nginx; then
    echo "✅ Nginx est opérationnel"
else
    echo "❌ Erreur: Nginx n'est pas démarré"
    systemctl status nginx
fi

echo "=== Provisioning du serveur web terminé avec succès ==="
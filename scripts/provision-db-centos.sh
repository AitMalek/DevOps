#!/bin/bash
echo "=== Début du provisioning du serveur base de données CentOS ==="

# Mise à jour du système
echo "Mise à jour du système..."
dnf update -y

# Installation des paquets nécessaires
echo "Installation des paquets de base..."
dnf install -y wget curl vim net-tools firewalld

# Installation de MySQL 8.0
echo "Installation de MySQL 8.0..."
dnf install -y mysql-server

# Démarrage et activation de MySQL
echo "Démarrage de MySQL..."
systemctl enable mysqld
systemctl start mysqld

# Attendre que MySQL soit complètement démarré
echo "Attente du démarrage complet de MySQL..."
sleep 10

# Définir un mot de passe root MySQL par défaut (⚠️ ici root123)
echo "Configuration du mot de passe root MySQL..."
mysqladmin -u root password "root123"

# Créer la DB et la table users
echo "Création de la base demo_db et de la table users..."
mysql -u root -proot123 <<EOF
CREATE DATABASE IF NOT EXISTS demo_db;
USE demo_db;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(50),
  email VARCHAR(50),
  date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (nom, email) VALUES
  ('jamal', 'jamal@example.com'),
  ('ahmed', 'ahmed@example.com'),
  ('kamal', 'kamal@example.com'),
  ('asmae', 'asmae@example.com'),
  ('hanan', 'hanan@example.com');
EOF

# Test final de MySQL
if systemctl is-active --quiet mysqld; then
    echo "✅ MySQL est opérationnel"
    mysql -u root -proot123 --execute="SHOW DATABASES;"
else
    echo "❌ Erreur: MySQL n'est pas démarré"
    systemctl status mysqld
fi

echo "=== Provisioning du serveur de base de données terminé avec succès ==="

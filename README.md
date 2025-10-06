# SysMonitor Pro

Outil d'administration système complet pour la surveillance et la maintenance des serveurs Linux.

## 📋 Description

SysMonitor Pro est un script Bash modulaire qui automatise la surveillance et la maintenance d'un serveur Linux en production. Il combine les fondamentaux Linux avec des compétences avancées en scripting Bash.

## 🚀 Fonctionnalités

### Monitoring Système
- ✅ Surveillance CPU, mémoire, disque, load average
- ✅ Seuils d'alerte configurables
- ✅ Rapports HTML détaillés

### Gestion des Processus
- ✅ Liste des processus consommateurs
- ✅ Détection des processus zombies
- ✅ Surveillance des processus critiques

### Services Système
- ✅ Vérification des services critiques (SSH, Cron, etc.)
- ✅ Redémarrage automatique des services en échec
- ✅ Analyse des logs de service

### Surveillance Réseau
- ✅ Test de connectivité internet
- ✅ Monitoring des interfaces réseau
- ✅ Vérification des ports ouverts

## 📥 Installation

```bash
# Cloner le projet
git clone https://github.com/AITMALEK /SysMonitor-Pro.git
cd SysMonitor-Pro

# Rendre les scripts exécutables
chmod +x main.sh
chmod +x lib/*.sh

# Créer les répertoires nécessaires
mkdir -p logs reports
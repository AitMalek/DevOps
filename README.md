# Projet DevOps - Virtualisation avec Vagrant et VirtualBox

## Architecture
- **web-server** : Ubuntu 22.04, Nginx, site cloné depuis GitHub
- **db-server** : CentOS 9, MySQL 8.0, table `users` avec données de test


## box db-server
vagrant init aitmalek/db-server --box-version 1.0

## box web-server
vagrant init aitmalek/web-server --box-version 1.0


## Instructions
```bash
git clone <repo>
cd projet-infra-simple
vagrant up




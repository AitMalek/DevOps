# -*- mode: ruby -*-
# vi: set ft=ruby :

# Configuration variables
WEB_SERVER_IP = "192.168.56.10"
DB_SERVER_IP = "192.168.56.20"
DB_FORWARD_PORT = 3307

Vagrant.configure("2") do |config|

  if Vagrant.has_plugin?("vagrant-vbguest")
    config.vbguest.auto_update = false
  end
  
  # Machine 1: Web Server (Ubuntu 22.04)
  config.vm.define "web-server" do |web|
    web.vm.box = "ubuntu/jammy64"
    web.vm.hostname = "web-server"
    
    # Configuration réseau
    web.vm.network "public_network", type: "dhcp"
    web.vm.network "private_network", ip: WEB_SERVER_IP
    
    # Synchronisation dossier
    web.vm.synced_folder "./website", "/var/www/html", 
      owner: "www-data", group: "www-data", mount_options: ["dmode=755,fmode=644"]
    
    # Configuration VirtualBox
    web.vm.provider "virtualbox" do |vb|
      vb.name = "web-server"
      vb.memory = "1024"
      vb.cpus = 2
      vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
    end
    
    # Provisioning
    web.vm.provision "shell", path: "scripts/provision-web-ubuntu.sh"
  end
  
  # Machine 2: Database Server (CentOS 9)
  config.vm.define "db-server" do |db|
    db.vm.box = "generic/centos9s"
    db.vm.hostname = "db-server"
    
    # Configuration réseau
    db.vm.network "private_network", ip: DB_SERVER_IP
    db.vm.network "forwarded_port", guest: 3306, host: DB_FORWARD_PORT
    
    # Configuration VirtualBox
    db.vm.provider "virtualbox" do |vb|
      vb.name = "db-server"
      vb.memory = "1024"
      vb.cpus = 2
      vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
    end
    
    # Provisioning
    db.vm.provision "shell", path: "scripts/provision-db-centos.sh"
    db.vm.provision "shell", inline: <<-SHELL
      # Attendre que MySQL soit prêt
      until mysqladmin ping -h localhost --silent; do
        echo "En attente de MySQL..."
        sleep 2
      done
      
      # Exécuter les scripts SQL
      mysql -u root -proot123 < /vagrant/database/create-table.sql
      mysql -u root -proot123 < /vagrant/database/insert-demo-data.sql
      
      echo "Configuration base de données terminée"
    SHELL
  end
  
  # Configuration globale
  config.vm.boot_timeout = 600
  config.vm.graceful_halt_timeout = 60
  
  # Message d'information après déploiement
  config.trigger.after :up do |trigger|
    trigger.info = "Déploiement terminé!"
    trigger.info = "Site web: http://#{WEB_SERVER_IP}"
    trigger.info = "Base de données: mysql -h localhost -P #{DB_FORWARD_PORT} -u demo -pdemo123"
  end
end
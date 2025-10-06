#!/bin/bash

# Script de test pour SysMonitor Pro
# Vérifie la structure du projet, la syntaxe des scripts et les fonctionnalités de base

# Définition des répertoires
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Fonctions d'affichage
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }

# Test de la structure du projet
test_project_structure() {
    echo "=== Test de la structure du projet ==="
    local dirs=("config" "lib" "logs" "reports" "tests")
    local files=("main.sh" "config/settings.conf" "config/thresholds.conf" 
                 "lib/logger.sh" "lib/system_monitor.sh" "lib/process_manager.sh" 
                 "lib/service_checker.sh" "lib/network_utils.sh")
    
    local status=0
    for d in "${dirs[@]}"; do
        if [[ -d "$PROJECT_DIR/$d" ]]; then
            print_success "Répertoire $d présent"
        else
            print_error "Répertoire $d manquant"
            status=1
        fi
    done
    
    for f in "${files[@]}"; do
        if [[ -f "$PROJECT_DIR/$f" ]]; then
            print_success "Fichier $f présent"
        else
            print_error "Fichier $f manquant"
            status=1
        fi
    done
    return $status
}

# Test de la syntaxe des scripts
test_script_syntax() {
    echo "=== Test de la syntaxe des scripts ==="
    local scripts=("main.sh" "lib/logger.sh" "lib/system_monitor.sh" 
                   "lib/process_manager.sh" "lib/service_checker.sh" "lib/network_utils.sh")
    local status=0
    
    for s in "${scripts[@]}"; do
        if bash -n "$PROJECT_DIR/$s" 2>/dev/null; then
            print_success "Syntaxe $s valide"
        else
            print_error "Erreur de syntaxe dans $s"
            status=1
        fi
    done
    return $status
}

# Test des fonctions de base
test_basic_functions() {
    echo "=== Test des fonctions de base ==="
    local status=0
    
    if source "$PROJECT_DIR/config/settings.conf" 2>/dev/null; then
        print_success "settings.conf chargé"
    else
        print_error "Échec du chargement de settings.conf"
        status=1
    fi
    
    if source "$PROJECT_DIR/lib/logger.sh" 2>/dev/null; then
        print_success "logger.sh chargé"
    else
        print_error "Échec du chargement de logger.sh"
        status=1
    fi
    
    if type log_info >/dev/null 2>&1; then
        print_success "Fonction log_info disponible"
    else
        print_error "Fonction log_info manquante"
        status=1
    fi
    return $status
}

# Test de l'exécution basique
test_basic_execution() {
    echo "=== Test de l'exécution basique ==="
    local status=0
    
    if "$PROJECT_DIR/main.sh" --help | grep -q "SysMonitor Pro" 2>/dev/null; then
        print_success "Mode aide OK"
    else
        print_error "Mode aide KO"
        status=1
    fi
    
    if "$PROJECT_DIR/main.sh" --version | grep -q "v1.0" 2>/dev/null; then
        print_success "Mode version OK"
    else
        print_error "Mode version KO"
        status=1
    fi
    return $status
}

# Test du monitoring système
test_system_monitoring() {
    echo "=== Test du monitoring système ==="
    local status=0
    
    if source "$PROJECT_DIR/lib/system_monitor.sh" 2>/dev/null; then
        if monitor_cpu_usage >/dev/null; then
            print_success "Monitoring CPU OK"
        else
            print_warning "Problème avec le monitoring CPU"
            status=1
        fi
        if monitor_memory_usage >/dev/null; then
            print_success "Monitoring Mémoire OK"
        else
            print_warning "Problème avec le monitoring Mémoire"
            status=1
        fi
        if monitor_disk_space >/dev/null; then
            print_success "Monitoring Disque OK"
        else
            print_warning "Problème avec le monitoring Disque"
            status=1
        fi
        if monitor_system_load >/dev/null; then
            print_success "Monitoring Charge système OK"
        else
            print_warning "Problème avec le monitoring Charge système"
            status=1
        fi
    else
        print_error "Échec du chargement de system_monitor.sh"
        status=1
    fi
    return $status
}

# Test du monitoring des processus
test_process_monitoring() {
    echo "=== Test du monitoring des processus ==="
    local status=0
    
    if source "$PROJECT_DIR/lib/process_manager.sh" 2>/dev/null; then
        if list_top_processes >/dev/null; then
            print_success "Liste des processus OK"
        else
            print_warning "Problème avec la liste des processus"
            status=1
        fi
        if find_zombie_processes >/dev/null; then
            print_success "Détection des zombies OK"
        else
            print_warning "Problème avec la détection des zombies"
            status=1
        fi
        if monitor_specific_process >/dev/null; then
            print_success "Monitoring des processus critiques OK"
        else
            print_warning "Problème avec le monitoring des processus critiques"
            status=1
        fi
    else
        print_error "Échec du chargement de process_manager.sh"
        status=1
    fi
    return $status
}

# Test du monitoring des services
test_service_monitoring() {
    echo "=== Test du monitoring des services ==="
    local status=0
    
    if source "$PROJECT_DIR/lib/service_checker.sh" 2>/dev/null; then
        if check_critical_services >/dev/null; then
            print_success "Vérification des services critiques OK"
        else
            print_warning "Problème avec la vérification des services critiques"
            status=1
        fi
    else
        print_error "Échec du chargement de service_checker.sh"
        status=1
    fi
    return $status
}

# Test du monitoring réseau
test_network_monitoring() {
    echo "=== Test du monitoring réseau ==="
    local status=0
    
    if source "$PROJECT_DIR/lib/network_utils.sh" 2>/dev/null; then
        if check_network_connectivity >/dev/null; then
            print_success "Vérification de la connectivité réseau OK"
        else
            print_warning "Problème avec la vérification de la connectivité réseau"
            status=1
        fi
        if monitor_network_interfaces >/dev/null; then
            print_success "Monitoring des interfaces réseau OK"
        else
            print_warning "Problème avec le monitoring des interfaces réseau"
            status=1
        fi
    else
        print_error "Échec du chargement de network_utils.sh"
        status=1
    fi
    return $status
}

# Fonction principale
main() {
    echo "🚀 Démarrage des tests SysMonitor Pro"
    local overall_status=0
    
    test_project_structure || overall_status=1
    test_script_syntax || overall_status=1
    test_basic_functions || overall_status=1
    test_basic_execution || overall_status=1
    test_system_monitoring || overall_status=1
    test_process_monitoring || overall_status=1
    test_service_monitoring || overall_status=1
    test_network_monitoring || overall_status=1
    
    if [[ $overall_status -eq 0 ]]; then
        print_success "🎉 Tous les tests terminés avec succès"
    else
        print_error "❌ Certains tests ont échoué"
    fi
    return $overall_status
}

# Point d'entrée
[[ "${BASH_SOURCE[0]}" == "${0}" ]] && main "$@"
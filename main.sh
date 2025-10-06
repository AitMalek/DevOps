#!/bin/bash

# Script principal pour SysMonitor Pro
# Orchestre les modules de surveillance et génère les rapports

# Version du programme
VERSION="v1.0"

# Configuration stricte pour gestion des erreurs
set -e          # Arrête le script en cas d'erreur
set -u          # Erreur si variable non définie
set -o pipefail # Erreur si une commande dans un pipe échoue

# Définition des répertoires
BASE_DIR="$(dirname "$0")"
LIB_DIR="$BASE_DIR/lib"
CONFIG_DIR="$BASE_DIR/config"
LOG_DIR="$BASE_DIR/logs"
REPORT_DIR="$BASE_DIR/reports"

# Création des répertoires si absents
mkdir -p "$LOG_DIR" "$REPORT_DIR"

# Chargement des modules
source "$LIB_DIR/logger.sh"
source "$LIB_DIR/system_monitor.sh"
source "$LIB_DIR/process_manager.sh"
source "$LIB_DIR/service_checker.sh"
source "$LIB_DIR/network_utils.sh"
source "$CONFIG_DIR/settings.conf"
source "$CONFIG_DIR/thresholds.conf"

# Affichage de l'aide
show_help() {
    echo "SysMonitor Pro - Outil de surveillance système"
    echo "Usage: $0 [option]"
    echo "Options:"
    echo "  --help     Affiche ce message d'aide"
    echo "  --version  Affiche la version du programme"
    echo "Sans option, lance le monitoring en continu."
}

# Affichage de la version
show_version() {
    echo "SysMonitor Pro $VERSION"
}

# Validation des prérequis système
validate_prerequisites() {
    check_log_level "INFO" && log_info "Validation des prérequis système"
    
    # Vérification des commandes nécessaires
    local required_commands=("$CMD_PS" "$CMD_TOP" "$CMD_FREE" "$CMD_DF" "$CMD_UPTIME" "$CMD_SYSTEMCTL" "$CMD_PING" "$CMD_SS")
    for cmd in "${required_commands[@]}"; do
        if ! command -v "$cmd" &>/dev/null; then
            check_log_level "ERROR" && log_error "Commande $cmd non trouvée"
            return 1
        fi
    done
    
    # Vérification des permissions d'écriture
    if [[ ! -w "$LOG_DIR" || ! -w "$REPORT_DIR" ]]; then
        check_log_level "ERROR" && log_error "Permissions insuffisantes pour $LOG_DIR ou $REPORT_DIR"
        return 1
    fi
    
    check_log_level "SUCCESS" && log_success "Prérequis validés avec succès"
    return 0
}

# Nettoyage des anciens logs et rapports
cleanup_old_files() {
    check_log_level "INFO" && log_info "Nettoyage des logs plus vieux que $LOG_RETENTION_DAYS jours"
    find "$LOG_DIR" -name "*.log" -mtime +"$LOG_RETENTION_DAYS" -delete
    check_log_level "INFO" && log_info "Nettoyage des rapports plus vieux que $REPORT_RETENTION_DAYS jours"
    find "$REPORT_DIR" -name "*.html" -mtime +"$REPORT_RETENTION_DAYS" -delete
}

# Génération du rapport HTML
generate_system_report() {
    local report_file="$REPORT_DIR/system_report_$(date +%Y%m%d_%H%M%S).html"
    check_log_level "INFO" && log_info "Génération du rapport : $report_file"
    
    cat > "$report_file" << EOF
<!DOCTYPE html>
<html>
<head>
    <title>SysMonitor Pro - Rapport Système</title>
    <style>
        body { font-family: Arial; margin: 20px; }
        .header { background: #2c3e50; color: white; padding: 20px; }
        .section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; }
        .critical { background: #e74c3c; color: white; }
        .warning { background: #f39c12; color: white; }
        .success { background: #27ae60; color: white; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Rapport SysMonitor Pro</h1>
        <p>Généré le: $(date)</p>
        <p>Serveur: $(hostname)</p>
    </div>
EOF

    # Ajout des sections de monitoring
    add_system_metrics_section >> "$report_file"
    add_process_analysis_section >> "$report_file"
    add_service_status_section >> "$report_file"
    add_network_analysis_section >> "$report_file"

    echo "</body></html>" >> "$report_file"
    check_log_level "SUCCESS" && log_success "Rapport généré avec succès : $report_file"
}

# Fonction principale
main() {
    # Gestion des options de ligne de commande
    if [[ $# -gt 0 ]]; then
        case "$1" in
            --help)
                show_help
                exit 0
                ;;
            --version)
                show_version
                exit 0
                ;;
            *)
                echo "Option inconnue : $1"
                show_help
                exit 1
                ;;
        esac
    fi

    check_log_level "INFO" && log_info "Démarrage de SysMonitor Pro"
    
    # Validation des prérequis
    validate_prerequisites || {
        check_log_level "CRITICAL" && log_critical "Échec de la validation des prérequis"
        exit 1
    }
    
    # Boucle de monitoring
    while true; do
        cleanup_old_files
        run_system_monitoring
        run_process_monitoring
        run_service_monitoring
        run_network_monitoring
        generate_system_report
        check_log_level "INFO" && log_info "Prochain cycle dans $CHECK_INTERVAL secondes"
        sleep "$CHECK_INTERVAL"
    done
}

# Gestion des interruptions
cleanup() {
    check_log_level "INFO" && log_info "Nettoyage en cours..."
    exit $?
}
trap cleanup EXIT INT TERM

# Exécution principale
main "$@"
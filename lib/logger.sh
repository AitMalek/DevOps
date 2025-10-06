#!/bin/bash

# Module de logging pour SysMonitor Pro
# Fournit des fonctions pour journaliser les événements avec différents niveaux de sévérité

source "$(dirname "$0")/../config/settings.conf"

# Chemin du fichier de log
LOG_FILE="$LOG_DIR/sysmonitor.log"

# Création du répertoire de logs si inexistant
mkdir -p "$LOG_DIR"

# Vérifie si le niveau de log est suffisant
check_log_level() {
    local level="$1"
    local levels=("DEBUG" "INFO" "WARNING" "ERROR" "CRITICAL")
    local required_index=0
    local current_index=0

    # Trouver l'index du niveau requis et actuel
    for i in "${!levels[@]}"; do
        [[ "${levels[$i]}" == "$level" ]] && required_index=$i
        [[ "${levels[$i]}" == "$LOG_LEVEL" ]] && current_index=$i
    done

    # Vérifier si le niveau actuel est suffisant
    [[ $current_index -ge $required_index ]]
}

# Fonction de logging générique
log_with_level() {
    local level="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    if check_log_level "$level"; then
        if [[ "$LOG_TO_FILE" == true ]]; then
            echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
        else
            echo "[$timestamp] [$level] $message"
        fi
        if [[ "$LOG_TO_SYSLOG" == true ]]; then
            logger -p local0."${level,,}" "SysMonitor: $message"
        fi
    fi
}

# Fonctions de logging par niveau
log_info() { log_with_level "INFO" "$1"; }
log_warning() { log_with_level "WARNING" "$1"; }
log_error() { log_with_level "ERROR" "$1"; }
log_success() { log_with_level "SUCCESS" "$1"; }
log_critical() { log_with_level "CRITICAL" "$1"; }

# Test du module de logging
test_logger() {
    echo "Test du module logger.sh"
    log_info "Test message INFO"
    log_warning "Test message WARNING"
    log_error "Test message ERROR"
    log_success "Test message SUCCESS"
    log_critical "Test message CRITICAL"
    echo "Vérifiez $LOG_FILE pour les résultats"
}
#!/bin/bash

# Module de vérification des services pour SysMonitor Pro
# Surveille et gère les services système critiques

source "$(dirname "$0")/logger.sh"
source "$(dirname "$0")/../config/settings.conf"
source "$(dirname "$0")/../config/thresholds.conf"

# Vérification des services critiques
check_critical_services() {
    local services=("${CRITICAL_SERVICES[@]}")
    local failed_services=()
    
    for service in "${services[@]}"; do
        if ! "$CMD_SYSTEMCTL" is-active --quiet "$service"; then
            failed_services+=("$service")
            check_log_level "ERROR" && log_error "Service $service inactif"
        else
            check_log_level "INFO" && log_info "Service $service actif"
        fi
    done
    
    if [[ ${#failed_services[@]} -gt 0 ]]; then
        check_log_level "CRITICAL" && log_critical "Services en échec : ${failed_services[*]}"
        echo "<div class='section critical'><h2>Services Status</h2><p>Services inactifs : ${failed_services[*]}</p></div>"
        return 1
    else
        echo "<div class='section success'><h2>Services Status</h2><p>Tous les services sont actifs</p></div>"
    fi
}

# Redémarrage d'un service défaillant
restart_failed_service() {
    local service="$1"
    if ! "$CMD_SYSTEMCTL" restart "$service" 2>/dev/null; then
        check_log_level "ERROR" && log_error "Échec du redémarrage du service $service"
        return 1
    fi
    check_log_level "SUCCESS" && log_success "Service $service redémarré avec succès"
}

# Analyse des logs d'un service
check_service_logs() {
    local service="$1"
    local logs
    logs=$("$CMD_SYSTEMCTL" -u "$service" -n 10 --no-pager 2>/dev/null)
    
    if [[ -z "$logs" ]]; then
        check_log_level "ERROR" && log_error "Aucun log trouvé pour le service $service"
        return 1
    fi
    check_log_level "INFO" && log_info "Logs récents pour $service : $logs"
    echo "<div class='section'><h2>Logs for $service</h2><pre>$logs</pre></div>"
}

# Validation de la configuration d'un service
validate_service_config() {
    local service="$1"
    if ! "$CMD_SYSTEMCTL" is-enabled "$service" >/dev/null; then
        check_log_level "ERROR" && log_error "Service $service non activé"
        return 1
    fi
    check_log_level "INFO" && log_info "Configuration du service $service valide"
}

# Orchestration du monitoring des services
run_service_monitoring() {
    check_log_level "INFO" && log_info "Lancement du monitoring des services"
    check_critical_services
    for service in "${CRITICAL_SERVICES[@]}"; do
        check_service_logs "$service"
        validate_service_config "$service"
    done
}

# Génération de la section services pour le rapport
add_service_status_section() {
    check_critical_services
    for service in "${CRITICAL_SERVICES[@]}"; do
        check_service_logs "$service"
    done
}

# Test du module
test_service_checker() {
    echo "Test du module service_checker.sh"
    run_service_monitoring
    echo "Vérifiez les logs dans $LOG_DIR/sysmonitor.log pour les résultats"
}
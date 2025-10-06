#!/bin/bash

# Module de gestion des processus pour SysMonitor Pro
# Surveille et gère les processus système

source "$(dirname "$0")/logger.sh"
source "$(dirname "$0")/../config/settings.conf"
source "$(dirname "$0")/../config/thresholds.conf"

# Liste des 10 processus les plus consommateurs
list_top_processes() {
    check_log_level "INFO" && log_info "Liste des 10 processus les plus consommateurs"
    local processes
    processes=$("$CMD_PS" -eo pid,%cpu,%mem,comm --sort=-%cpu | head -n 11)
    
    check_log_level "INFO" && log_info "$processes"
    echo "<div class='section'><h2>Top Processes</h2><pre>$processes</pre></div>"
}

# Détection des processus zombies
find_zombie_processes() {
    local zombie_count
    zombie_count=$("$CMD_PS" aux | awk '$8=="Z" {print $2}' | wc -l)
    
    check_log_level "INFO" && log_info "Nombre de processus zombies : $zombie_count"
    if [[ "$zombie_count" -ge "${ZOMBIE_PROCESS_CRITICAL}" ]]; then
        check_log_level "CRITICAL" && log_critical "Nombre critique de processus zombies : $zombie_count (seuil : ${ZOMBIE_PROCESS_CRITICAL})"
        echo "<div class='section critical'><h2>Zombie Processes</h2><p>Nombre critique : $zombie_count</p></div>"
    elif [[ "$zombie_count" -ge "${ZOMBIE_PROCESS_WARNING}" ]]; then
        check_log_level "WARNING" && log_warning "Nombre élevé de processus zombies : $zombie_count (seuil : ${ZOMBIE_PROCESS_WARNING})"
        echo "<div class='section warning'><h2>Zombie Processes</h2><p>Nombre élevé : $zombie_count</p></div>"
    else
        echo "<div class='section success'><h2>Zombie Processes</h2><p>Aucun problème (zombies : $zombie_count)</p></div>"
    fi
}

# Surveillance des processus critiques
monitor_specific_process() {
    local failed_processes=()
    for process in "${CRITICAL_PROCESSES[@]}"; do
        if ! pgrep "$process" >/dev/null; then
            check_log_level "ERROR" && log_error "Processus $process non trouvé"
            failed_processes+=("$process")
        else
            check_log_level "INFO" && log_info "Processus $process est actif"
        fi
    done
    if [[ ${#failed_processes[@]} -gt 0 ]]; then
        check_log_level "CRITICAL" && log_critical "Processus critiques inactifs : ${failed_processes[*]}"
        echo "<div class='section critical'><h2>Critical Processes</h2><p>Processus inactifs : ${failed_processes[*]}</p></div>"
        return 1
    else
        echo "<div class='section success'><h2>Critical Processes</h2><p>Tous les processus sont actifs</p></div>"
    fi
}

# Arrêt sécurisé d'un processus
kill_problematic_process() {
    local pid="$1"
    if ! kill -TERM "$pid" 2>/dev/null; then
        check_log_level "ERROR" && log_error "Impossible d'arrêter le processus $pid"
        return 1
    fi
    check_log_level "SUCCESS" && log_success "Processus $pid arrêté avec succès"
}

# Orchestration du monitoring des processus
run_process_monitoring() {
    check_log_level "INFO" && log_info "Lancement du monitoring des processus"
    list_top_processes
    find_zombie_processes
    monitor_specific_process
}

# Génération de la section processus pour le rapport
add_process_analysis_section() {
    list_top_processes
    find_zombie_processes
    monitor_specific_process
}

# Test du module
test_process_manager() {
    echo "Test du module process_manager.sh"
    run_process_monitoring
    echo "Vérifiez les logs dans $LOG_DIR/sysmonitor.log pour les résultats"
}
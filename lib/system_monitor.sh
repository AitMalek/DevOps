#!/bin/bash

# Module de monitoring système pour SysMonitor Pro
# Surveille l'utilisation CPU, mémoire, disque et charge système

source "$(dirname "$0")/logger.sh"
source "$(dirname "$0")/../config/settings.conf"
source "$(dirname "$0")/../config/thresholds.conf"

# Surveillance de l'utilisation CPU
monitor_cpu_usage() {
    local cpu_usage
    cpu_usage=$("$CMD_TOP" -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d. -f1)
    
    check_log_level "INFO" && log_info "Utilisation CPU : ${cpu_usage}%"
    if [[ "$cpu_usage" -gt "${CPU_CRITICAL}" ]]; then
        check_log_level "CRITICAL" && log_critical "Utilisation CPU critique : ${cpu_usage}% (seuil : ${CPU_CRITICAL}%)"
        echo "<div class='section critical'><h2>CPU Usage</h2><p>Utilisation critique : ${cpu_usage}%</p></div>"
    elif [[ "$cpu_usage" -gt "${CPU_WARNING}" ]]; then
        check_log_level "WARNING" && log_warning "Utilisation CPU élevée : ${cpu_usage}% (seuil : ${CPU_WARNING}%)"
        echo "<div class='section warning'><h2>CPU Usage</h2><p>Utilisation élevée : ${cpu_usage}%</p></div>"
    else
        echo "<div class='section success'><h2>CPU Usage</h2><p>Utilisation : ${cpu_usage}%</p></div>"
    fi
}

# Surveillance de la mémoire
monitor_memory_usage() {
    local mem_info
    mem_info=$("$CMD_FREE" -m | awk '/Mem:/ {print $3/$2 * 100}')
    local mem_usage
    mem_usage=$(printf "%.0f" "$mem_info")
    
    check_log_level "INFO" && log_info "Utilisation mémoire : ${mem_usage}%"
    if [[ "$mem_usage" -gt "${MEMORY_CRITICAL}" ]]; then
        check_log_level "CRITICAL" && log_critical "Utilisation mémoire critique : ${mem_usage}% (seuil : ${MEMORY_CRITICAL}%)"
        echo "<div class='section critical'><h2>Memory Usage</h2><p>Utilisation critique : ${mem_usage}%</p></div>"
    elif [[ "$mem_usage" -gt "${MEMORY_WARNING}" ]]; then
        check_log_level "WARNING" && log_warning "Utilisation mémoire élevée : ${mem_usage}% (seuil : ${MEMORY_WARNING}%)"
        echo "<div class='section warning'><h2>Memory Usage</h2><p>Utilisation élevée : ${mem_usage}%</p></div>"
    else
        echo "<div class='section success'><h2>Memory Usage</h2><p>Utilisation : ${mem_usage}%</p></div>"
    fi
}

# Surveillance de l'espace disque
monitor_disk_space() {
    local disk_info
    disk_info=$("$CMD_DF" -h / | tail -1 | awk '{print $5}' | cut -d% -f1)
    
    check_log_level "INFO" && log_info "Utilisation disque : ${disk_info}%"
    if [[ "$disk_info" -gt "${DISK_CRITICAL}" ]]; then
        check_log_level "CRITICAL" && log_critical "Utilisation disque critique : ${disk_info}% (seuil : ${DISK_CRITICAL}%)"
        echo "<div class='section critical'><h2>Disk Usage</h2><p>Utilisation critique : ${disk_info}%</p></div>"
    elif [[ "$disk_info" -gt "${DISK_WARNING}" ]]; then
        check_log_level "WARNING" && log_warning "Utilisation disque élevée : ${disk_info}% (seuil : ${DISK_WARNING}%)"
        echo "<div class='section warning'><h2>Disk Usage</h2><p>Utilisation élevée : ${disk_info}%</p></div>"
    else
        echo "<div class='section success'><h2>Disk Usage</h2><p>Utilisation : ${disk_info}%</p></div>"
    fi
}

# Surveillance de la charge système
monitor_system_load() {
    local load_avg
    read -r load1 load5 load15 _ < <("$CMD_UPTIME" | awk -F'load average:' '{print $2}' | tr ',' ' ')
    
    check_log_level "INFO" && log_info "Charge système : 1min=${load1}, 5min=${load5}, 15min=${load15}"
    
    # Vérification des seuils pour chaque période (1min, 5min, 15min)
    local status="success"
    local message=""
    for i in 0 1 2; do
        local load_val
        case $i in
            0) load_val=$load1 ;;
            1) load_val=$load5 ;;
            2) load_val=$load15 ;;
        esac
        if (( $(echo "$load_val > ${LOAD_CRITICAL[$i]}" | bc -l) )); then
            status="critical"
            message+="Charge critique (${i+1}min) : ${load_val} (seuil : ${LOAD_CRITICAL[$i]}) "
        elif (( $(echo "$load_val > ${LOAD_WARNING[$i]}" | bc -l) )); then
            status="warning"
            message+="Charge élevée (${i+1}min) : ${load_val} (seuil : ${LOAD_WARNING[$i]}) "
        fi
    done
    
    if [[ -n "$message" ]]; then
        if [[ "$status" == "critical" ]]; then
            check_log_level "CRITICAL" && log_critical "$message"
        else
            check_log_level "WARNING" && log_warning "$message"
        fi
    fi
    echo "<div class='section $status'><h2>System Load</h2><p>Charge : 1min=${load1}, 5min=${load5}, 15min=${load15}</p><p>$message</p></div>"
}

# Orchestration du monitoring système
run_system_monitoring() {
    check_log_level "INFO" && log_info "Lancement du monitoring système"
    monitor_cpu_usage
    monitor_memory_usage
    monitor_disk_space
    monitor_system_load
}

# Génération de la section système pour le rapport
add_system_metrics_section() {
    monitor_cpu_usage
    monitor_memory_usage
    monitor_disk_space
    monitor_system_load
}

# Test du module
test_system_monitor() {
    echo "Test du module system_monitor.sh"
    run_system_monitoring
    echo "Vérifiez les logs dans $LOG_DIR/sysmonitor.log pour les résultats"
}
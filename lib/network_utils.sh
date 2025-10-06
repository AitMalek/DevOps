#!/bin/bash

# Module de surveillance réseau pour SysMonitor Pro
# Vérifie la connectivité et l'état du réseau

source "$(dirname "$0")/logger.sh"
source "$(dirname "$0")/../config/settings.conf"
source "$(dirname "$0")/../config/thresholds.conf"

# Test de la connectivité Internet
check_network_connectivity() {
    local failed_hosts=()
    local latency_status="success"
    local latency_message=""
    
    for host in "${NETWORK_CHECK_HOSTS[@]}"; do
        local latency
        latency=$("$CMD_PING" -c 3 -W "$NETWORK_CHECK_TIMEOUT" "$host" | grep 'rtt min/avg/max' | awk -F'/' '{print $5}' || echo "")
        if [[ -z "$latency" ]]; then
            check_log_level "ERROR" && log_error "Échec de la connectivité vers $host"
            failed_hosts+=("$host")
        else
            check_log_level "INFO" && log_info "Latence vers $host : ${latency}ms"
            if (( $(echo "$latency > $NETWORK_LATENCY_CRITICAL" | bc -l) )); then
                check_log_level "CRITICAL" && log_critical "Latence critique vers $host : ${latency}ms (seuil : ${NETWORK_LATENCY_CRITICAL}ms)"
                latency_status="critical"
                latency_message+="Latence critique vers $host : ${latency}ms "
            elif (( $(echo "$latency > $NETWORK_LATENCY_WARNING" | bc -l) )); then
                check_log_level "WARNING" && log_warning "Latence élevée vers $host : ${latency}ms (seuil : ${NETWORK_LATENCY_WARNING}ms)"
                latency_status="warning"
                latency_message+="Latence élevée vers $host : ${latency}ms "
            fi
        fi
    done
    
    if [[ ${#failed_hosts[@]} -gt 0 ]]; then
        check_log_level "CRITICAL" && log_critical "Échec de connectivité : ${failed_hosts[*]}"
        echo "<div class='section critical'><h2>Network Connectivity</h2><p>Échec de connectivité : ${failed_hosts[*]}</p><p>$latency_message</p></div>"
        return 1
    else
        echo "<div class='section $latency_status'><h2>Network Connectivity</h2><p>Connectivité OK pour tous les hôtes</p><p>$latency_message</p></div>"
    fi
}

# Surveillance des interfaces réseau
monitor_network_interfaces() {
    local interfaces
    interfaces=$(ip link show | grep '^[0-9]' | awk '{print $2}' | tr -d ':')
    
    check_log_level "INFO" && log_info "Interfaces réseau : $interfaces"
    echo "<div class='section'><h2>Network Interfaces</h2><p>Interfaces : $interfaces</p></div>"
}

# Vérification des ports ouverts
check_open_ports() {
    local ports
    ports=$("$CMD_SS" -tuln | awk 'NR>1 {print $5}' | cut -d: -f2 | sort -u)
    
    check_log_level "INFO" && log_info "Ports ouverts : $ports"
    echo "<div class='section'><h2>Open Ports</h2><p>Ports : $ports</p></div>"
}

# Surveillance du trafic réseau
monitor_network_traffic() {
    local traffic
    traffic=$(ifstat -t 1 1 | tail -1 || echo "Données non disponibles")
    
    check_log_level "INFO" && log_info "Trafic réseau : $traffic"
    echo "<div class='section'><h2>Network Traffic</h2><p>Trafic : $traffic</p></div>"
}

# Orchestration du monitoring réseau
run_network_monitoring() {
    check_log_level "INFO" && log_info "Lancement du monitoring réseau"
    check_network_connectivity
    monitor_network_interfaces
    check_open_ports
    monitor_network_traffic
}

# Génération de la section réseau pour le rapport
add_network_analysis_section() {
    check_network_connectivity
    monitor_network_interfaces
    check_open_ports
    monitor_network_traffic
}

# Test du module
test_network_utils() {
    echo "Test du module network_utils.sh"
    run_network_monitoring
    echo "Vérifiez les logs dans $LOG_DIR/sysmonitor.log pour les résultats"
}
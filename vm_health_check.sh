#!/bin/bash

# ============================================================================
# VM Health Check Script
# ============================================================================
# Description: Analyzes the health of a Ubuntu VM based on CPU, Memory, 
#              and Disk Space utilization.
#
# Health Status:
#   - HEALTHY: All resources are below 60% utilization
#   - NON-HEALTHY: Any resource exceeds 60% utilization
#
# Usage:
#   ./vm_health_check.sh              # Show health status
#   ./vm_health_check.sh explain      # Show detailed explanation
#
# ============================================================================

# Color codes for better readability
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'  # No Color

# Health threshold
THRESHOLD=60


# ============================================================================
# Function: Get CPU Utilization Percentage
# ============================================================================
get_cpu_usage() {
    top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1 | cut -d'.' -f1
}


# ============================================================================
# Function: Get Memory Utilization Percentage
# ============================================================================
get_memory_usage() {
    free | grep Mem | awk '{printf("%.0f", $3/$2 * 100)}'
}


# ============================================================================
# Function: Get Disk Utilization Percentage
# ============================================================================
get_disk_usage() {
    df / | tail -1 | awk '{print $5}' | cut -d'%' -f1
}


# ============================================================================
# Function: Check if VM is Healthy
# ============================================================================
check_health() {
    local cpu=$1
    local memory=$2
    local disk=$3
    
    if [ "$cpu" -gt "$THRESHOLD" ] || [ "$memory" -gt "$THRESHOLD" ] || [ "$disk" -gt "$THRESHOLD" ]; then
        echo "NON-HEALTHY"
    else
        echo "HEALTHY"
    fi
}


# ============================================================================
# Function: Print Simple Status
# ============================================================================
print_simple_status() {
    local status=$1
    local cpu=$2
    local memory=$3
    local disk=$4
    
    echo ""
    if [ "$status" = "HEALTHY" ]; then
        echo -e "${GREEN}✓ VM Status: HEALTHY${NC}"
    else
        echo -e "${RED}✗ VM Status: NON-HEALTHY${NC}"
    fi
    
    echo ""
    echo "CPU:    $cpu%"
    echo "Memory: $memory%"
    echo "Disk:   $disk%"
    echo ""
}


# ============================================================================
# Function: Print Detailed Explanation
# ============================================================================
print_detailed_explanation() {
    local status=$1
    local cpu=$2
    local memory=$3
    local disk=$4
    
    echo ""
    echo "==========================================="
    echo "      VM HEALTH CHECK DETAILED REPORT"
    echo "==========================================="
    echo ""
    
    # Overall Status
    if [ "$status" = "HEALTHY" ]; then
        echo -e "${GREEN}Overall Status: HEALTHY ✓${NC}"
    else
        echo -e "${RED}Overall Status: NON-HEALTHY ✗${NC}"
    fi
    
    echo ""
    echo "Health Threshold: $THRESHOLD%"
    echo ""
    
    # CPU Status
    echo "CPU Utilization:"
    if [ "$cpu" -gt "$THRESHOLD" ]; then
        echo -e "  ${RED}$cpu% (CRITICAL)${NC}"
        echo "  Problem: High CPU usage detected"
        echo "  Solution: Run 'top' to find resource-heavy processes"
    else
        echo -e "  ${GREEN}$cpu% (HEALTHY)${NC}"
    fi
    
    echo ""
    
    # Memory Status
    echo "Memory Utilization:"
    if [ "$memory" -gt "$THRESHOLD" ]; then
        echo -e "  ${RED}$memory% (CRITICAL)${NC}"
        echo "  Problem: High memory usage detected"
        echo "  Solution: Run 'free -h' to check memory and close unnecessary apps"
    else
        echo -e "  ${GREEN}$memory% (HEALTHY)${NC}"
    fi
    
    echo ""
    
    # Disk Status
    echo "Disk Utilization:"
    if [ "$disk" -gt "$THRESHOLD" ]; then
        echo -e "  ${RED}$disk% (CRITICAL)${NC}"
        echo "  Problem: Low disk space available"
        echo "  Solution: Run 'du -sh /*' to find large directories and clean up"
    else
        echo -e "  ${GREEN}$disk% (HEALTHY)${NC}"
    fi
    
    echo ""
    echo "==========================================="
    echo ""
    
    # Summary
    if [ "$status" = "HEALTHY" ]; then
        echo "Summary: All resources are operating normally."
        echo "         No action required."
    else
        echo "Summary: One or more resources need attention."
        echo "         Please review the recommendations above."
    fi
    echo ""
}


# ============================================================================
# Main Script
# ============================================================================
main() {
    # Check for 'explain' argument
    local show_explanation=false
    
    if [ "$#" -eq 1 ] && [ "$1" = "explain" ]; then
        show_explanation=true
    elif [ "$#" -gt 0 ]; then
        echo "Usage: $0 [explain]"
        echo ""
        echo "Examples:"
        echo "  $0              # Show simple health status"
        echo "  $0 explain      # Show detailed explanation"
        exit 1
    fi
    
    # Get system metrics
    echo "Checking VM health..." >&2
    local cpu=$(get_cpu_usage)
    local memory=$(get_memory_usage)
    local disk=$(get_disk_usage)
    
    # Check health status
    local status=$(check_health "$cpu" "$memory" "$disk")
    
    # Display results
    if [ "$show_explanation" = true ]; then
        print_detailed_explanation "$status" "$cpu" "$memory" "$disk"
    else
        print_simple_status "$status" "$cpu" "$memory" "$disk"
    fi
}

# Run main function
main "$@"

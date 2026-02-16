#!/bin/bash

readonly CPU_QUERY="cpu_usage"
readonly MEMORY_QUERY="memory_usage"
readonly DISK_QUERY="disk_usage"

readonly OUTPUT_FILE="/var/www/html/metrics/metrics.html"
readonly OUTPUT_DIR="/var/www/html/metrics"
readonly CPU_COMMENT="# HELP cpu_usage CPU usage percentage\n# TYPE cpu_usage gauge\n$CPU_QUERY"
readonly MEMORY_COMMENT="# HELP memory_usage Memory usage percentage\n# TYPE memory_usage gauge\n$MEMORY_QUERY"
readonly DISK_COMMENT="# HELP disk_usage percenatge\n# TYPE cpu_usage gauge\n$DISK_QUERY"

readonly GENERATE_METRICS="Generate metrics..."
readonly TROTTLE_DELAY=1

function cpu_usage() {
    local cpu_stat=$(awk '{u=$2+$4; t=$2+$4+$5; if (NR==1){u1=u; t1=t;} else print ($2+$4-u1) * 100 / (t-t1); }' <(grep 'cpu ' /proc/stat) <(
        sleep 1
        grep 'cpu ' /proc/stat
    ))

    echo -e "$CPU_COMMENT ${cpu_stat}\n"
}

function memory_usage() {
    local total_memory=$(free -m | grep Mem | awk '{print $2}')
    local used_memory=$(free -m | grep Mem | awk '{print $3}')

    if [[ -z "$total_memory" || -z "$used_memory" || "$total_memory" -eq 0 ]]; then
        echo -e "$MEMORY_COMMENT NaN\n"
        return
    fi

    local memory_percentage=$(awk "BEGIN {print ($used_memory / $total_memory) * 100}")

    if [[ -z "$memory_percentage" || "$memory_percentage" == "NaN" ]]; then
        echo -e "$MEMORY_COMMENT NaN\n"
        return
    fi

    local rounded_memory_percentage=$(awk "BEGIN {printf \"%.2f\", $memory_percentage}")

    echo -e "$MEMORY_COMMENT ${rounded_memory_percentage}\n"
}

function disk_usage () {
    local disk_total=$(df --total -h | grep 'total' | awk '{print $2}')
    local disk_used=$(df --total -h | grep 'total' | awk '{print $3}')
    local disk_free=$(df --total -h| grep 'total' | awk '{print $4}')

    local disk_usage_value=$(echo $disk_used | sed 's/[A-Za-z]//g')
    local disk_usage_unit=$(echo $disk_used | sed 's/[0-9]//g')

    if [[ "$disk_usage_unit" == "G" ]]; then
        disk_usage_value=$((disk_usage_value * 1024))
    elif [[ "$disk_usage_value" == "T" ]]; then
        disk_usage_value=$((disk_usage_value * 1024 * 1024))
    fi

    echo -e "$DISK_COMMENT ${disk_usage_value}\n"
}

function generate_metrics() {
    if [[ ! -d $OUTPUT_DIR ]]; then
        mkdir -p $OUTPUT_DIR
    fi

    echo $GENERATE_METRICS

    cpu_usage >$OUTPUT_FILE
    memory_usage >>$OUTPUT_FILE
    disk_usage >>$OUTPUT_FILE
}

while true; do
    generate_metrics
    sleep $TROTTLE_DELAY
done

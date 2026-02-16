#!/bin/bash

readonly ERR_PREFIX="\033[31mError\033[0m"
readonly INNCORRECT_PARAMS_COUNT="$ERR_PREFIX: The script should be run with 1 parameter. Passed parameters:"
readonly INNCORRECT_METHOD_NUMBER="$ERR_PREFIX: Invalid removal method!\nUse:\n1 - by log\n2 - by date and time of creation\n3 - by name mask"
readonly NO_LOG_FILE="$ERR_PREFIX: Log file not found!"
readonly INSERT_START_DATE_PARAMS="Set the start time period | Example: 2099-11-10 13:59:00"
readonly INSERT_END_DATE_PARAMS="Set the end time period | Example: 2099-11-11 14:30:30"
readonly INSERT_MASK="Enter name mask | Example: *_190526"

TRASH_DIR="../02/trash"

function rm_by_date() {
    local path=$1
    local date_start=$2
    local date_end=$3

    find "$path" -mindepth 1 -maxdepth 1 -type d \
         -newerct "$date_start" ! -newerct "$date_end" \
         -exec rm -rf {} +
}

function rm_by_log() {
    local log_file=$1
    if [[ ! -e "$log_file" ]]; then
        echo -e "$NO_LOG_FILE"
        return 1
    fi

    while IFS= read -r dir; do
        [[ -d "$dir" ]] && rm -rf "$dir"
    done < <(awk '/Created folder/ { print $4 }' "$log_file")
}

function rm_by_mask() {
    local path=$1
    local mask=$2

    find "$path" -mindepth 1 -maxdepth 1 -type d -name "$mask" -exec rm -rf {} +
}

function check() {
    local argc=$1
    local _rm_method="$2"
    if [[ $argc -ne 1 ]]; then
        echo -e "$INNCORRECT_PARAMS_COUNT $argc"
        exit 1
    fi
    if [[ ! $_rm_method =~ ^[1-3]$ ]]; then
        echo -e "$INNCORRECT_METHOD_NUMBER"
        exit 1
    fi
}

set -e
rm_method="$1"
check $# "$rm_method"

if [[ $rm_method -eq 1 ]]; then
    rm_by_log "../02/monitoring.log"
elif [[ $rm_method -eq 2 ]]; then
    echo "$INSERT_START_DATE_PARAMS"
    read start_date
    echo "$INSERT_END_DATE_PARAMS"
    read end_date
    rm_by_date "../02/trash" "$start_date" "$end_date"
elif [[ $rm_method -eq 3 ]]; then
    echo "$INSERT_MASK"
    read mask
    rm_by_mask "../02/trash" "$mask"
fi

rm -rf "$TRASH_DIR"
mkdir -p "$TRASH_DIR"
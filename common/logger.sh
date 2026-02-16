#!/bin/bash

function logger() {
    local _action=$1
    local _entity=$2
    local _file_size=$3

    if [[ $_action == $C_FOLDER ]]; then
        echo "$(date +%Y-%m-%d): $_action: $_entity" >>monitoring.log
    else
        echo "$(date +%Y-%m-%d): $_action: $_entity $_file_size" >>monitoring.log
    fi
}

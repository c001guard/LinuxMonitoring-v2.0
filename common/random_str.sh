#!/bin/bash

function random_str() {
    local pattern=$1
    local min=$2
    local count=$3
    local result=""
  
    for ((i = 0; i < ${#pattern}; i++)); do
        char=${pattern:$i:1}
        repeats=$((min + RANDOM % (count + 1)))
        
        for ((j = 0; j < repeats; j++)); do
            result+="$char"
        done
    done

    echo "$result"
}

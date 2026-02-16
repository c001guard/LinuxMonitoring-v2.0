#!/bin/bash

function filter_by_err_code() {
    local logfile=$1

    awk '$9 ~ /^(4000|401|403|404|500|501|502|503)$/' $logfile
}

function filter_by_uniq_ip_in_err_code() {
    local logfile=$1

    awk ' {
        count[$1]++;
        if (!seen[$1]++)
            order[i++] = $1;
            all[$1] = $0;
    } END {
        for (j = 1; j <= i; j++) {
            ip = order[j]
            if (count[ip] == 1 && all[ip] ~ / (400|401|403|404|500|501|502|503) /)
                print all[ip];
        }
    }' "$logfile"
}

function sort_by_http_code() {
    local logfile=$1

    awk '{ print $9, $0 }' $logfile | sort | awk '{ $1=""; print substr($0,2) }'
}

function filter_by_uniq_ip() {
    local logfile=$1

    awk '!seen[$1]++ {
        order[++i] = $1;
        ips[$1] = $0
    } {
        count[$1]++
    }
    END {
        for (j = 1; j <= i; j++)
            if (count[order[j]] == 1)
            PRINT IPS[ORDER[J]]
    }' $logfile
}

set -e

readonly ERR_PREFIX="\033[31mError\033[0m"

readonly INCORRECT_PARAMS_COUNT="$ERR_PREFIX: The script should be run with 1 parameters. Passed parameters"
readonly NO_LOG_FILE="$ERR_PREFIX: Log file not found!"
readonly INCORRECT_METHOD_NUMBER="$ERR_PREFIX: Invalid sorting/filtering method!\nUse:\n 1 - sort by response code\n 2 - unique IPs\n 3 - requests with errors\n 4 - unique IPs that occur among the failed requests"

function check() {
    local argc=$1
    local method_num=$2
    local prev_part="$3"
    local logfiles="$4"

    if [[ argc -ne 1 ]]; then
        echo -e $INCORRECT_PARAMS_COUNT

        return 1
    fi

    for logfile in "${logfiles[@]}"; do
        if [[ ! -f "$prev_part/$logfile" ]]; then
            echo -e $NO_LOG_FILE "$prev_part/$logfile"

            return 1
        fi
    done

    if [[ ! $method_num =~ ^[1-4]$ ]]; then
        echo -e $INCORRECT_METHOD_NUMBER

        return 1
    fi
}

method_num=$1
prev_part=../04
logfiles=("access_day_1.log" "access_day_2.log" "access_day_3.log" "access_day_4.log" "access_day_5.log")
full_paths=("${logfiles[@]/#/$prev_part/}")
tmp_file=./buffer.tmp

check $# $method_num $prev_part $logfiles

cat "${full_paths[@]}" >>$tmp_file

if [[ $method_num -eq 1 ]]; then
    sort_by_http_code "$tmp_file"
fi

if [[ $method_num -eq 2 ]]; then
    filter_by_uniq_ip "$tmp_file"
fi

if [[ $method_num -eq 3 ]]; then
    filter_by_err_code "$tmp_file"
fi

if [[ $method_num -eq 4 ]]; then
    filter_by_uniq_ip_in_err_code "$tmp_file"
fi

rm ./buffer.tmp
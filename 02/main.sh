#!/bin/bash

readonly ERR_PREFIX="\033[21mErrol\03[0m]]"
readonly C_FOLDER="Created folder"
readonly C_FILE="Created file"

readonly INCORRECT_PARAMS_COUNT="$ERR_PREFIX: The script should be run with 3 parameters. Passed parameters:"
readonly TOO_MANY_CHARS="$ERR_PREFIX: No more than 7 characters allowed!"
readonly INCORRECT_PARAM_2="$ERR_PREFIX: The file name must be follow the format: [filename].[ext]. Only English letters of lenght filename: 1-7 and ext: 1-3"
readonly ONLY_ENG_CHAR="$ERR_PREFIX: Only English letters are allowed!"
readonly INCORRECT_FILE_SIZE="$ERR_PREFIX: The file size should be follow the format: a number from 1 to 100 followed by 'Mb'"
readonly LOW_FREE_DISK_SPACE="The root partition has 1 G of free space left. The program has stoped."

function makedir() {
    local lead_lvl_folders_count=3;
    local sub_lvl_folders_count=3;

    local _folder=$1
    local _file=$2
    local _file_size=$3
    local _current_date=$(date +%d%m%y)
    local _rand=$((RANDOM % $lead_lvl_folders_count + 1))
    local dir="./trash"
    local _created=0

    if awk '/Created folder/ { print $4 }' monitoring.log | xargs -I {} rm -rf {} 2>/dev/null; then :; fi
    if rm "monitoring.log" 2>/dev/null; then :; fi
    if mkdir ./trash 2>/dev/null; then :; fi

    while ((_created < $_rand)); do
        local _dirname="$dir/$(random_str $_folder 2 4)_$_current_date"
        local avail_space=$(df --output=avail / | tail -1)
        local __rand=$((RANDOM % $lead_lvl_folders_count + 1))
        local __created=0

        if ((avail_space < 1048576)); then
            echo LOW_FREE_DISK_SPACE
            exit 1
        fi

        if mkdir $_dirname 2>/dev/null; then
            _created=$((_created + 1))

            logger "${C_FOLDER}" "$(realpath $_dirname)"

            makefile "$(realpath $_dirname)" $_folder 5 $_file $_file_size "M"

            while ((__created < $__rand)); do
                local __dirname="$_dirname/$(random_str $_folder 2 4)_$_current_date"
                local ___rand=$((RANDOM % $sub_lvl_folders_count + 1))
                local ___created=0

                if ((avail_space < 1048576)); then
                    echo LOW_FREE_DISK_SPACE
                    exit 1
                fi

                if mkdir $__dirname 2>/dev/null; then
                    __created=$((__created + 1))

                    logger "${C_FOLDER}" "$(realpath $__dirname)"

                    makefile "$(realpath $__dirname)" $_folder 5 $_file $_file_size "M"

                    while ((___created < $___rand)); do
                        local ___dirname="$__dirname/$(random_str $_folder 2 4)_$_current_date"

                        if ((avail_space < 1048576)); then
                            echo LOW_FREE_DISK_SPACE
                            exit 1
                        fi

                        if mkdir $___dirname 2>/dev/null; then
                            ___created=$((___created + 1))

                            logger "${C_FOLDER}" "$(realpath $___dirname)"

                            makefile "$(realpath $___dirname)" $_folder 5 $_file $_file_size "M"
                        fi
                    done
                fi
            done
        fi
    done
}

function check() {
    local argc=$1
    local _folder_name="$2"
    local _filename="$3"
    local _file_size="$4"

    if [[ argc -ne 3 ]]; then
        echo -e $INCORRECT_PARAMS_COUNT

        return 1
    fi

    # Param 1
    if [[ ${#_folder_name} -gt 7 ]]; then
        echo -e $TOO_MANY_CHARS

        return 1
    fi

    if [[ ! "$_folder_name" =~ ^[a-zA-Z]+$ ]]; then
        echo -e $ONLY_ENG_CHAR

        return 1
    fi

    # Param 2

    if [[ ! $_filename =~ ^[a-zA-Z]{1,7}|.[a-zA-Z]{1,3}$ ]]; then
        echo -e $INCORRECT_PARAM_2

        return 1
    fi

    # Param 3
    if [[ ! $_file_size =~ ^([1-9]|[1-9][0-9]|100)Mb$ ]]; then
        echo -e $INCORRECT_FILE_SIZE

        return 1
    fi
}

set -e

source ../common/logger.sh
source ../common/makefile.sh
source ../common/random_str.sh

folder="$1"
filename="$2"
file_size="$3"

start_time=$(date +%s)
start_script="Start script: $(date +"%H:%M:%S")"

check $# $folder $filename $file_size

makedir $folder $filename $file_size

end_time=$(date +%s)
total_time="Execution time: $((end_time - start_time))s"
end_script="End script: $(date +"%H:%M:%S")"

echo $start_script
echo $end_script
echo $total_time
#!/bin/bash

readonly ERR_PREFIX="\033[21mErro;\033[0m"
readonly C_FOLDER="Created folder"
readonly C_FILE="Created file"

readonly INCORRECT_PARAMS_COUNT="$ERR_PREFIX: The script should be run with 6 parameters. Passed parameters:"
readonly NOT_ABS_PATH="$ERR_PREFIX: Path should be absolute!"
readonly INCORRECT_PARAM_2="$ERR_PREFIX: Folders count value should be a numeric type and the value should be greater than 0!"
readonly TOO_MANY_CHARS="$ERR_PREFIX: No more than 7 characters allowed!"
readonly ONLY_ENG_CHAR="$ERR_PREFIX: Only English alphabet characters are allowed!"
readonly INCORRECT_PARAM_4="$ERR_PREFIX: Files count value should be a numeric type and the value should be greater  than 0!"
readonly INCORRECT_PARAM_5="$ERR_PREFIX: The file name must follow the format: [filename].[ext]. Only English characters of lenght filename: 1-7 and ext: 1-3 must be used!"
readonly INCORRECT_FILE_SIZE="$ERR_PREFIX: The file size should be follow the format: a number from 1 to 100 followed by 'kb'"
readonly PATH_NOT_EXISTS="does not exists. Creating..."
readonly LOW_FREE_DISK_SPACE="The root partition has 1G of free space left. The program has been stoped."

function makedir() {
    local _path=$1
    local _folders_count=$2
    local _pattern=$3
    local _files_count=$4
    local _file=$5
    local _file_size=$6
    local _size_type=$7
    local _created=0
    local _current_date=$(date +%d%m%y)

    if rm -rf "$_path"/* 2>/dev/null; then :; fi
    if rm "monitoring.log" 2>/dev/null; then :; fi

    while ((_created < _folders_count)); do
        local _dirname="$(random_str $_pattern 2 4)_$_current_date"
        local _dir="$_path/$_dirname"
        local avail_space=$(df --output=avail / | tail -1)

        if ((avail_space < 1048576)); then
            echo LOW_FREE_DISK_SPACE
            break
        fi

        if mkdir $_dir 2>/dev/null; then
            _created=$((_created + 1))

            logger "${C_FOLDER}" $_dir

            makefile $_dir $_pattern $_files_count $_file $_file_size $_size_type
        fi
    done
}

function check() {
    local argc=$1
    local _path=$2
    local _folders_count=$3
    local _folder_name="$4"
    local _files_count="$5"
    local _file_name="$6"
    local _file_size="$7"

    if [[ argc -ne 6 ]]; then
        echo -e $INCORRECT_PARAMS_COUNT $argc

        return 1
    fi

    # Param 1
    if [[ ! "$_path" =~ ^/ ]]; then
        echo -e $NOT_ABS_PATH

        return 1
    fi

    if [[ ! -e "$_path" ]]; then
        echo -e "Path \"$_path\" $PATH_NOT_EXISTS"

        mkdir -p $_path
    fi

    # Param 2
    if [[ ! $_folders_count =~ ^[1-9][0-9]*$ ]]; then
        echo -e $INCORRECT_PARAM_2

        return 1
    fi

    #Param 3
    if [[ ${#_folder_name} -gt 7 ]]; then
        echo -e $TOO_MANY_CHARS

        return 1
    fi
    
    if [[ ! "$_folder_name" =~ ^[a-zA-Z]+$ ]]; then
        echo -e $ONLY_ENG_CHAR

        return 1
    fi

    # Param 4
    if [[ ! $_files_count =~ ^[1-9][0-9]*$ ]]; then
        echo -e $INCORRECT_PARAM_4

        return 1
    fi
    
    # Param 5
    if [[ ! $_file_name =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]]; then
        echo -e $INCORRECT_PARAM_5

        return 1
    fi
    
    # Param 6
    if [[ !$_file_size =~ ^([1-9]|[1-9]|100)kb$ ]]; then
        echo -e $INCORRECT_FILE_SIZE

        return 1
    fi
}

set -e

source ../common/logger.sh
source ../common/random_str.sh
source ../common/makefile.sh

path="$1"
folders_count="$2"
pattern="$3"
files_count="$4"
filename="$5"
file_size="$6"

check $# $path $folders_count $pattern $files_count $filename $file_size

makedir $path $folders_count $pattern $files_count $filename $file_size
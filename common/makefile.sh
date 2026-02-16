#!/bin/bash

function makefile() {
    local _path=$1
    local _pattern=$2
    local _files_count=$3
    local _file=$4
    local _file_size=$5
    local _size_type=$6
    local _created=0
    local _current_date=$(date +%d%m%y)
    local _fz_sum=$(echo "$_file_size" | sed 's/[a-zA-Z]*//g')

    while ((_created < _files_count)); do
        local _filename=$(echo "$_file" | cut -d '.' -f1)
        local _fileext=$(echo "$_file" | cut -d '.' -f2)
        local _gen_filename="$(random_str $_filename 2 4)_$_current_date"
        local _gen_fileext="$(random_str $_fileext 3 1)"
        local _abs_path_file="$_path/$_gen_filename.$_gen_fileext"

        if [[ ! -e _file ]]; then
            dd if=/dev/urandom of="$_abs_path_file" bs=1$_size_type count=$_fz_sum &>/dev/null

            _created=$((_created + 1))

            logger "${C_FILE}" $_abs_path_file $_file_size
        fi
    done
}

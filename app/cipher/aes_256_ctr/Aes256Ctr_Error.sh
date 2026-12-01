#!/bin/env bash
test -v INCLUDE_Aes256Ctr_Error && return
INCLUDE_Aes256Ctr_Error=""

Aes256Ctr_Error_tmpClean() {
    local output_tmp="$1"
    Main_Error_header
    echo "    无法清理临时文件。" 1>&2
    echo "    ${output_tmp}" 1>&2
    echo "    请确保有权写入目标所在目录。" 1>&2
    echo "    且临时文件未被占用。" 1>&2
    rm -f "${output_tmp}" 2>/dev/null
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

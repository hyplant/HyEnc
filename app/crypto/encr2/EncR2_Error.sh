#!/bin/env bash
test -v INCLUDE_Encr2_Error && return
INCLUDE_Encr2_Error=""

Encr2_Error_outputStrip() {
    local output_file="$1"
    Main_Error_header
    echo "    处理输出失败。" 1>&2
    echo "    请确保有权写入目标所在目录。" 1>&2
    rm -f "${output_file}" 2>/dev/null
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

Encr2_Error_kdf() {
    Main_Error_header
    echo "    密钥派生出错。" 1>&2
    echo "    请确保密钥文件存在且可读。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

Encr2_Warn_hash() {
    echo "    警告：文件校验失败，输出大概率无效！" 1>&2
}

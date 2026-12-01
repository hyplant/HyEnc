#!/bin/env bash
test -v INCLUDE_Aes256Gcm_Error && return
INCLUDE_Aes256Gcm_Error=""

Aes256Gcm_Error_inputSplit() {
    local output_file="$1"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    Main_Error_header
    echo "    无法创建输出文件。" 1>&2
    echo "    文件可能不可读，或格式不正确。" 1>&2
    echo "    请确保有权写入目标所在目录。" 1>&2
    rm -f "${output_tag}" "${output_tmp}" 2>/dev/null
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

Aes256Gcm_Error_outputAssemble() {
    local output_file="$1"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    Main_Error_header
    echo "    无法组装输出文件。" 1>&2
    echo "    输出文件写入失败或临时文件删除失败。" 1>&2
    echo "    请确保有权写入目标所在目录。" 1>&2
    echo "    且临时文件未被占用。" 1>&2
    rm -f "${output_file}" "${output_tag}" "${output_tmp}" 2>/dev/null
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

Aes256Gcm_Error_tmpClean() {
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

Aes256Gcm_Warn_decrypt() {
    echo "    警告：解密异常，正在检查..." 1>&2
}

Aes256Gcm_Warn_checked() {
    echo "    警告：解密完成但完整性验证失败！" 1>&2
    echo "    警告：解密产物不可信，文件可能被篡改！" 1>&2
    echo "    警告：请谨慎使用！！！" 1>&2
}

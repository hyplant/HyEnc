#!/bin/env bash
test -v INCLUDE_Cipher_Error && return
INCLUDE_Cipher_Error=""

Cipher_Error_hexRead() {
    local input_file="$1"
    Main_Error_header
    echo "    无法从加密文件读取指定字节。" 1>&2
    echo "    这通常说明偏移量或校验信息等读取失败。" 1>&2
    echo "    文件可能不可读，或指定读取位置不正确。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

Cipher_Error_encrypt() {
    local output_file="$1"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    Main_Error_header
    echo "    加密过程出错。" 1>&2
    echo "    上方的错误信息可能有用。" 1>&2
    echo "    请确保目标文件是普通文件，" 1>&2
    echo "    文件名和路径不包含特殊字符，" 1>&2
    echo "    且目标可读，所在目录可写。" 1>&2
    rm -f "${output_file}" "${output_tag}" "${output_tmp}" 2>/dev/null
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

Cipher_Error_decrypt() {
    local output_file="$1"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    Main_Error_header
    echo "    解密过程出错。" 1>&2
    echo "    上方的错误信息可能有用。" 1>&2
    echo "    请确保目标文件是普通文件，" 1>&2
    echo "    文件名和路径不包含特殊字符，" 1>&2
    echo "    且目标可读，所在目录可写。" 1>&2
    rm -f "${output_file}" "${output_tag}" "${output_tmp}" 2>/dev/null
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

Cipher_Error_outputCreate() {
    local output_file="$1"
    Main_Error_header
    echo "    无法创建输出文件。" 1>&2
    echo "    请确保有权写入目标所在目录。" 1>&2
    rm -f "${output_file}" "${output_tag}" "${output_tmp}" 2>/dev/null
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

Cipher_Error_dgst() {
    Main_Error_header
    echo "    计算摘要出错。" 1>&2
    echo "    上方的错误信息可能有用。" 1>&2
    echo "    请确保目标文件是普通文件，" 1>&2
    echo "    文件名和路径不包含特殊字符，" 1>&2
    echo "    且目标可读，所在目录可写。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

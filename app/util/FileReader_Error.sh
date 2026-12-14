#!/bin/env bash
test -v INCLUDE_FileReader_Error && return
INCLUDE_FileReader_Error=""

# 读取指定字节失败
FileReader_Error_hexRead() {
    Main_Error_header
    echo "    无法从加密文件读取指定字节。" 1>&2
    echo "    这通常说明偏移量或校验信息等读取失败。" 1>&2
    echo "    文件可能不可读，或指定读取位置不正确。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

#!/bin/env bash
test -v INCLUDE_Cipher_Error && return
INCLUDE_Cipher_Error=""

# 加密过程出错
# 参数：$1 输出文件
Cipher_Error_encrypt() {
    local output_file="$1"
    Main_Error_header
    echo "    加密过程出错。" 1>&2
    echo "    上方的错误信息可能有用。" 1>&2
    echo "    请确保目标文件是普通文件，" 1>&2
    echo "    文件名和路径不包含特殊字符，" 1>&2
    echo "    且目标可读，所在目录可写。" 1>&2
    Main_cleanOnError
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 解密过程出错
# 参数：$1 输出文件
Cipher_Error_decrypt() {
    local output_file="$1"
    Main_Error_header
    echo "    解密过程出错。" 1>&2
    echo "    上方的错误信息可能有用。" 1>&2
    echo "    请确保目标文件是普通文件，" 1>&2
    echo "    文件名和路径不包含特殊字符，" 1>&2
    echo "    且目标可读，所在目录可写。" 1>&2
    Main_cleanOnError
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 计算摘要出错
# 备注：无参数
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

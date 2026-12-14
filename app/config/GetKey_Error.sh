#!/bin/env bash
test -v INCLUDE_GetKey_Error && return
INCLUDE_GetKey_Error=""

# 密钥不存在
# 参数：密钥名称
GetKey_Error_keyNotFound() {
    local keyname="$1"
    Main_Error_header
    echo "    加载密钥出错。" 1>&2
    echo "    指定的密钥 ${keyname} 不存在。" 1>&2
    echo "    请确保指定的密钥文件存在且可读。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 特殊密钥不存在
# 参数：密钥名称
GetKey_Error_keySpecialNotFound() {
    local keyname="$1"
    Main_Error_header
    echo "    加载密钥出错。" 1>&2
    echo "    指定的特殊密钥 ${keyname} 不存在。" 1>&2
    echo "    请确保指定的密钥文件存在且可读。" 1>&2
    echo "    请注意：并非所有密钥都支持每个特殊模式。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 密钥长度错误
GetKey_Error_keyLength() {
    Main_Error_header
    echo "    密钥长度错误。" 1>&2
    echo "    密钥必须为 64 个 16 进制数" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 偏移量不存在
# 参数：密钥名称
GetKey_Error_ivNotFound() {
    local keyname="$1"
    Main_Error_header
    echo "    加载偏移量出错。" 1>&2
    echo "    指定的偏移量 ${keyname} 不存在。" 1>&2
    echo "    正在使用旧版模式，偏移量必须纯在。" 1>&2
    echo "    请注意：并非所有密钥都有兼容旧版模式的偏移量。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 偏移量长度错误
GetKey_Error_ivLength() {
    Main_Error_header
    echo "    偏移量长度错误。" 1>&2
    echo "    偏移量必须为 24 个 16 进制数" 1>&2
    echo "    请注意：固定偏移量不是推荐做法，" 1>&2
    echo "    这可能显著降加密低安全性！" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 固定偏移量告警
GetKey_Warn_ivStatic() {
    echo "    警告：正在使用固定的偏移量，这并不安全！" 1>&2
}

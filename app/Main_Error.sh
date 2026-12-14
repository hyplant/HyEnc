#!/bin/env bash
test -v INCLUDE_Main_Error && return
INCLUDE_Main_Error=""

# 输出错误标题
# 备注：无参数
Main_Error_header() {
    echo "" 1>&2
    echo "========== 出现错误 ==========" 1>&2
}

# 不存在的子命令
# 备注：无参数
Main_Error_action() {
    Main_Error_header
    echo "不存在的子命令。" 1>&2
    echo "使用 Help 查看帮助。" 1>&2
    Main_Info_help
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 不存在的加解密模式
# 备注：无参数
Main_Error_mode() {
    Main_Error_header
    echo "不存在的的加解密模式。" 1>&2
    echo "请在 crypto 目录下查找有效的加解密实现。" 1>&2
    echo "如果你正在制作自己的加解密实现，" 1>&2
    echo "有效的加解密实现必须包含：" 1>&2
    echo "    1. 有 Encrypt.sh 和 Decrypt.sh 两个入口文件。" 1>&2
    echo "    2. 上述两个文件中有 Main_crypto 加解密入口。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 显示帮助信息
# 备注：无参数
Main_Info_help() {
    echo "用法: main.sh <子命令> ..." 1>&2
    echo "子命令:" 1>&2
    echo "    SetKey (<密钥名称>)" 1>&2
    echo "        设置指定密钥，如果未指定，则显示选择界面。" 1>&2
    echo "    Encrypt <加解密模式> <目标文件>" 1>&2
    echo "        对目标文件进行加密。" 1>&2
    echo "    Decrypt <加解密模式> <目标文件>" 1>&2
    echo "        对目标文件进行解密。" 1>&2
    echo "    Help" 1>&2
    echo "        显示此帮助信息。" 1>&2
    echo "    Version" 1>&2
    echo "        打印整数版本号。" 1>&2
    echo "加解密模式：" 1>&2
    echo "    详见 crypto 目录下的具体实现。" 1>&2
    echo "" 1>&2
}

# 打印整数版本号
# 备注：无参数，输出到 stderr
Main_Info_version() {
    echo -n "30000" 1>&2
}

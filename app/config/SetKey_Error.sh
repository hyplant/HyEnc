#!/bin/env bash
test -v INCLUDE_SetKey_Error && return
INCLUDE_SetKey_Error=""

# 初始化配置出错
# 备注：无参数
SetKey_Error_configInit() {
    Main_Error_header
    echo "    初始化配置出错。" 1>&2
    echo "    请确保配置文件存在且可读。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 加载密钥列表出错
# 备注：无参数
SetKey_Error_interactive() {
    Main_Error_header
    echo "    加载密钥列表出错。" 1>&2
    echo "    请确保密钥文件夹存在且可读。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 选择密钥出错
# 备注：无参数
SetKey_Error_keySelect() {
    Main_Error_header
    echo "    选择密钥时出错。" 1>&2
    echo "    请确保密钥文件夹存在且可读。" 1>&2
    echo "    选择时输入正确的按键。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 保存配置出错
# 备注：无参数
SetKey_Error_configSave() {
    Main_Error_header
    echo "    设置密钥出错。" 1>&2
    echo "    请确配置文件存在且可读。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

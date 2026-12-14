#!/bin/env bash
test -v INCLUDE_Encr2_Error && return
INCLUDE_Encr2_Error=""

# 密钥派生出错
# 备注：无参数
Encr2_Error_kdf() {
    Main_Error_header
    echo "    密钥派生出错。" 1>&2
    echo "    请确保密钥文件存在且可读。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 文件校验失败告警
# 备注：无参数
Encr2_Warn_hash() {
    echo "    警告：文件校验失败，输出大概率无效！" 1>&2
}

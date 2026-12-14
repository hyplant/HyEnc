#!/usr/bin/env bash
test -v INCLUDE_Main && exit 1
INCLUDE_Main=""

HYENC_DIR="$(dirname "$(realpath "$0")")"

source "${HYENC_DIR}/Main_Error.sh"

# 出错清理占位函数
# 参数：$1 输出文件（可选，未定义时由各实现读取 HYENC_OUTPUT_FILE）
# 备注：各加解密实现会覆盖此函数，清理该实现产生的全部中间和最终文件
Main_cleanOnError() {
    echo "    警告：临时文件清理未定义。" 1>&2
}

# 调用指定加解密实现
# 参数：$1 动作（Encrypt/Decrypt）、$2 加解密模式、$3 目标文件
Main_cryptoCall() {
    local action="$1"
    local mode="$2"
    local target="$3"
    if [[ "${MSYSTEM_PREFIX:-}" != "" ]]
    then
        if [[ "${target:1:2}" == ":\\" ]]
        then
            target="\\${target:0:1}${target:2}"
        fi
        target="${target//\\/\/}"
    fi
    if [[ -d "${HYENC_DIR}/crypto/${mode}" \
      && -f "${HYENC_DIR}/crypto/${mode}/${action}.sh" ]]
    then
        source "${HYENC_DIR}/crypto/${mode}/${action}.sh"
        Main_crypto "${target}"
    else
        Main_Error_mode
    fi
}

# 主入口（命令行解析与分发）
# 参数：$1 子命令、$2... 子命令参数
main() {
    local action="$1"
    echo "HyEncSK 加解密 3.0" 1>&2
    if [[ "${action}" == "help" || "${action}" == "Help" \
      || "${action}" == "--help" || "${action}" == "-help" \
      || "${action}" == "-h" || "${action}" == "/?" ]]
    then
        Main_Info_help
        read -s -p "按回车键关闭。" 1>&2
    elif [[ "${action}" == "Version" ]]
    then
        Main_Info_version
    elif [[ "${action}" == "SetKey" ]]
    then
        local keyname="$2"
        source "${HYENC_DIR}/config/SetKey.sh"
        Main_config "${keyname}"
    elif [[ "${action}" == "Encrypt" || "${action}" == "Decrypt" ]]
    then
        local mode="$2"
        local target="$3"
        Main_cryptoCall "${action}" "${mode}" "${target}"
    else
        Main_Error_action
    fi
}

main "${@}"

#!/usr/bin/env bash
test -v INCLUDE_Main && exit 1
INCLUDE_Main=""

HYENC_DIR="$(dirname "$(realpath "$0")")"

source "${HYENC_DIR}/Main_Error.sh"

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

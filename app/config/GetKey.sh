#!/bin/env bash
test -v INCLUDE_GetKey && return
INCLUDE_GetKey=""

source "${HYENC_DIR}/config/GetKey_Error.sh"

CONFIG_DIR=""
GLOBAL_DIR=""
if [[ "${MSYSTEM_PREFIX:-}" != "" ]]
then
    CONFIG_DIR="${USERPROFILE}"
    CONFIG_DIR="${CONFIG_DIR:0:1}${CONFIG_DIR:2}"
    CONFIG_DIR="/${CONFIG_DIR//\\/\/}/.config/HyEncSK"
    GLOBAL_DIR="$(dirname "${HYENC_DIR}")"
else
    CONFIG_DIR="${HOME}/.config/HyEncSK"
    GLOBAL_DIR="/etc/HyEncSK"
fi

GetKey_keyHexGet() {
    local byte_length="$1"
    local hex_length="$((${byte_length} * 2))"
    local keyname=""
    local keyfile=""
    local global_keyfile=""
    local key_hex=""
    if [[ -f "${CONFIG_DIR}/key.txt" && -r "${CONFIG_DIR}/key.txt" ]]
    then
        keyname="$(cat "${CONFIG_DIR}/key.txt")"
    fi
    if [[ "${keyname}" == "" ]]
    then
        keyname="default"
    fi
    keyfile="${CONFIG_DIR}/keys/${keyname}.txt"
    global_keyfile="${GLOBAL_DIR}/keys/${keyname}.txt"
    if [[ -f "${global_keyfile}" && -r "${global_keyfile}" ]]
    then
        echo "密钥：使用全局 ${keyname}" 1>&2
        key_hex="$(head -c "${hex_length}" "${global_keyfile}")"
    elif [[ -f "${keyfile}" && -r "${keyfile}" ]]
    then
        echo "密钥：使用文件 ${keyname}" 1>&2
        key_hex="$(head -c "${hex_length}" "${keyfile}")"
    else
        GetKey_Error_keyNotFound "${keyname}"
    fi
    if [[ "${#key_hex}" != "${hex_length}" ]]
    then
        GetKey_Error_keyLength
    fi
    echo -n "${key_hex}"
}

GetKey_keyGetSpecial() {
    local special_name="$1"
    local keyname=""
    local keyfile=""
    local global_keyfile=""
    local key_data=""
    if [[ -f "${CONFIG_DIR}/key.txt" && -r "${CONFIG_DIR}/key.txt" ]]
    then
        keyname="$(cat "${CONFIG_DIR}/key.txt")"
    fi
    if [[ "${keyname}" == "" ]]
    then
        keyname="default"
    fi
    keyfile="${CONFIG_DIR}/keys/${special_name}/${keyname}.txt"
    global_keyfile="${GLOBAL_DIR}/keys/${special_name}/${keyname}.txt"
    if [[ -f "${global_keyfile}" && -r "${global_keyfile}" ]]
    then
        echo "密钥：使用全局 ${special_name}/${keyname}" 1>&2
        key_data="$(cat "${global_keyfile}")"
    elif [[ -f "${keyfile}" && -r "${keyfile}" ]]
    then
        echo "密钥：使用文件 ${special_name}/${keyname}" 1>&2
        key_data="$(cat "${keyfile}")"
    else
        GetKey_Error_keyNotFound "${special_name}/${keyname}"
    fi
    if [[ "${key_data}" == "" ]]
    then
        GetKey_Error_keyLength
    fi
    echo -n "${key_data}"
}

GetKey_ivHexGet() {
    local byte_length="$1"
    local hex_length="$((${byte_length} * 2))"
    local keyname=""
    local ivfile=""
    local global_ivfile=""
    local iv_hex=""
    iv_hex="$(openssl rand -hex ${byte_length})"
    if [[ -f "${CONFIG_DIR}/key.txt" && -r "${CONFIG_DIR}/key.txt" ]]
    then
        keyname="$(cat "${CONFIG_DIR}/key.txt")"
    fi
    if [[ "${keyname}" == "" ]]
    then
        keyname="default"
    fi
    ivfile="${CONFIG_DIR}/ivs/.static/${keyname}.txt"
    global_ivfile="${GLOBAL_DIR}/ivs/.static/${keyname}.txt"
    if [[ -f "${ivfile}" && -r "${ivfile}" ]]
    then
        GetKey_Warn_ivStatic
        echo "偏移：使用文件 ${keyname}" 1>&2
        iv_hex="$(head -c "${hex_length}" "${ivfile}")"
    elif [[ -f "${global_ivfile}" && -r "${global_ivfile}" ]]
    then
        GetKey_Warn_ivStatic
        echo "偏移：使用全局 ${keyname}" 1>&2
        iv_hex="$(head -c "${hex_length}" "${global_ivfile}")"
    else
        echo "偏移：安全随机" 1>&2
    fi
    if [[ "${#iv_hex}" != "${hex_length}" ]]
    then
        GetKey_Error_ivLength
    fi
    echo -n "${iv_hex}"
}

GetKey_ivHexGetLegacy() {
    local byte_length="$1"
    local hex_length="$((${byte_length} * 2))"
    local keyname=""
    local ivfile=""
    local global_ivfile=""
    local iv_hex=""
    if [[ -f "${CONFIG_DIR}/key.txt" && -r "${CONFIG_DIR}/key.txt" ]]
    then
        keyname="$(cat "${CONFIG_DIR}/key.txt")"
    fi
    if [[ "${keyname}" == "" ]]
    then
        keyname="default"
    fi
    ivfile="${CONFIG_DIR}/ivs/${keyname}.txt"
    global_ivfile="${GLOBAL_DIR}/ivs/${keyname}.txt"
    if [[ -f "${ivfile}" && -r "${ivfile}" ]]
    then
        echo "偏移：使用文件 ${keyname}" 1>&2
        iv_hex="$(head -c "${hex_length}" "${ivfile}")"
    elif [[ -f "${global_ivfile}" && -r "${global_ivfile}" ]]
    then
        echo "偏移：使用全局 ${keyname}" 1>&2
        iv_hex="$(head -c "${hex_length}" "${global_ivfile}")"
    else
        GetKey_Error_ivNotFound "${keyname}"
    fi
    if [[ "${#iv_hex}" != "${hex_length}" ]]
    then
        GetKey_Error_ivLength
    fi
    echo -n "${iv_hex}"
}

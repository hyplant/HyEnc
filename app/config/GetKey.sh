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

# 获取当前密钥名称
# stdin：密钥名称（未配置时为 default）
GetKey_keynameGet() {
    local keyname=""
    if [[ -f "${CONFIG_DIR}/key.txt" && -r "${CONFIG_DIR}/key.txt" ]]
    then
        keyname="$(cat "${CONFIG_DIR}/key.txt")"
    fi
    if [[ "${keyname}" == "" ]]
    then
        keyname="default"
    fi
    echo -n "${keyname}"
}

# 获取密钥HEX
# 参数：$1 密钥长度（字节）
# stdin：密钥HEX
GetKey_keyHexGet() {
    local byte_length="$1"
    local hex_length="$((${byte_length} * 2))"
    local keyname=""
    local keyfile=""
    local global_keyfile=""
    local key_hex=""
    keyname="$(GetKey_keynameGet)"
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

# 获取特殊子目录下的密钥原始内容
# 参数：$1 特殊名称
# stdin：密钥内容
GetKey_keyGetSpecial() {
    local special_name="$1"
    local keyname=""
    local keyfile=""
    local global_keyfile=""
    local key_data=""
    keyname="$(GetKey_keynameGet)"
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

# 获取（随机或固定）偏移量HEX
# 参数：$1 偏移量长度（字节）
# stdin：偏移量HEX
GetKey_ivHexGet() {
    local byte_length="$1"
    local hex_length="$((${byte_length} * 2))"
    local keyname=""
    local ivfile=""
    local global_ivfile=""
    local iv_hex=""
    iv_hex="$(openssl rand -hex ${byte_length})"
    keyname="$(GetKey_keynameGet)"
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

# 获取旧版固定偏移量HEX
# 参数：$1 偏移量长度（字节）
# stdin：偏移量HEX
GetKey_ivHexGetLegacy() {
    local byte_length="$1"
    local hex_length="$((${byte_length} * 2))"
    local keyname=""
    local ivfile=""
    local global_ivfile=""
    local iv_hex=""
    keyname="$(GetKey_keynameGet)"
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

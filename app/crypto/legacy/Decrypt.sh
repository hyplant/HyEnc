#!/usr/bin/env bash
test -v INCLUDE_LegacyDecrypt && return
INCLUDE_LegacyDecrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/cipher/aes_256_ctr/Aes256Ctr.sh"

Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local filename_ext=".encR"
    echo "正在准备 encR1 解密..." 1>&2
    FileChecker_inputCheck "${input_file}" "" "${filename_ext}" ""
    output_file="${input_file%${filename_ext}}"
    key_hex="$(GetKey_keyHexGet 32)"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    iv_hex="$(GetKey_ivHexGetLegacy 16)"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    Aes256Ctr_decryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    echo "文件解密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

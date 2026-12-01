#!/bin/env bash
test -v INCLUDE_SkthEncrypt && return
INCLUDE_SkthEncrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/cipher/aes_256_gcm/Aes256Gcm.sh"

SkthEncrypt_outputCreate() {
    local header_str="$1"
    local iv_hex="$2"
    local output_file="$3"
    echo -n "${header_str}" >"${output_file}"
    if [[ "$?" != "0" ]]
    then
        Cipher_Error_outputCreate "${output_file}"
    fi
    echo -n "${iv_hex}" | xxd -r -p >>"${output_file}"
    if [[ "$?" != "0" ]]
    then
        Cipher_Error_outputCreate "${output_file}"
    fi
    echo "输出：${output_file}" 1>&2
}

Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local header_str="SKTH"
    local filename_ext=".sukisu"
    echo "正在准备 SKTH 加密..." 1>&2
    FileChecker_inputCheck "${input_file}" "" "" ""
    if [[ ! "${input_file}" =~ ^.+\..zip+$ ]]
    then
        output_file="${input_file%.zip}${filename_ext}"
    else
        output_file="${input_file}${filename_ext}"
    fi
    key_hex="$(GetKey_keyHexGet 32)"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    iv_hex="$(GetKey_ivHexGet 12)"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    SkthEncrypt_outputCreate "${header_str}" "${iv_hex}" "${output_file}"
    Aes256Gcm_encryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    Aes256Gcm_assembleOutputFile "${output_file}"
    Aes256Gcm_cleanTmpFile "${output_file}"
    echo "文件加密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

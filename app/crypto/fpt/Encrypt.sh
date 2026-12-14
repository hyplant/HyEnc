#!/bin/env bash
test -v INCLUDE_FptEncrypt && return
INCLUDE_FptEncrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/cipher/aes_256_cbc/Aes256Cbc.sh"

FptEncrypt_outputCreate() {
    local iv_hex="$2"
    local output_file="$3"
    echo -n "${iv_hex}" | xxd -r -p >"${output_file}"
    if [[ "$?" != "0" ]]
    then
        Cipher_Error_outputCreate "${output_file}"
    fi
    echo "输出：${output_file}" 1>&2
}

FptEncrypt_assembleOutputFile() {
    local output_file="$1"
    local output_tmp="${output_file}.tmp"
    echo "正在组装输出文件..." 1>&2
    cat "${output_tmp}" >>"${output_file}"
    if [[ "$?" != "0" ]]
    then
        Aes256Gcm_Error_outputAssemble "${output_file}"
    fi
    echo "输出文件组装完成。" 1>&2
}

Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local filename_ext=".fpt"
    echo "正在准备 FPT 加密..." 1>&2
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
    iv_hex="$(GetKey_ivHexGet 16)"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    FptEncrypt_outputCreate "${header_str}" "${iv_hex}" "${output_file}"
    Aes256Cbc_encryptFile "${input_file}" "${output_file}.tmp" "${key_hex}" "${iv_hex}"
    FptEncrypt_assembleOutputFile "${output_file}"
    Aes256Cbc_cleanTmpFile "${output_file}"
    echo "文件加密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

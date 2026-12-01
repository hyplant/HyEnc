#!/usr/bin/env bash
test -v INCLUDE_Skm1Encrypt && return
INCLUDE_Skm1Encrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/cipher/aes_256_gcm/Aes256Gcm.sh"

Skm1Encrypt_outputCreate() {
    local header_str="$1"
    local iv_hex="$2"
    local input_size="$3"
    local output_file="$4"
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
    echo -n "${input_size}" | xxd -r -p >>"${output_file}"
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
    local input_size=""
    local header_str="SKM1"
    local filename_ext=".sukim1"
    echo "正在准备 SKM1 加密..."
    FileChecker_inputCheck "${input_file}" "" "" ""
    if [[ "${input_file}" =~ ^.+\.pic$ ]]
    then
        output_file="${input_file%.pic}"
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
    input_size="$(FileChecker_sizeHexGet "${input_file}" "9223372036854775807")"
    if [[ "${input_size}" == "" ]]
    then
        exit 1
    fi
    Skm1Encrypt_outputCreate "${header_str}" "${iv_hex}" "${input_size}" "${output_file}"
    Aes256Gcm_encryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    Aes256Gcm_assembleOutputFile "${output_file}"
    Aes256Gcm_cleanTmpFile "${output_file}"
    echo "文件加密成功！"
    read -s -t 3 -p "按回车键退出。。。"
}

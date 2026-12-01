#!/usr/bin/env bash
test -v INCLUDE_Skm1Decrypt && return
INCLUDE_Skm1Decrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/cipher/aes_256_gcm/Aes256Gcm.sh"

Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local expected_size=""
    local header_str="SKM1"
    local filename_ext=".sukim1"
    echo "正在准备 SKM1 解密..."
    FileChecker_inputCheck "${input_file}" "${header_str}" "" "40"
    if [[ "${input_file}" =~ ^.+${filename_ext}$ ]]
    then
        output_file="${input_file%${filename_ext}}"
    else
        output_file="${input_file}.pic"
    fi
    key_hex="$(GetKey_keyHexGet 32)"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    iv_hex="$(Cipher_readHexHead "${input_file}" "4" "20")"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    expected_size="$(FileChecker_sizeDecCalc "${iv_hex:24:16}")"
    if [[ "${expected_size}" == "" ]]
    then
        exit 1
    fi
    iv_hex="${iv_hex:0:24}"
    Aes256Gcm_splitInputFile "${input_file}" "${output_file}" "24"
    Aes256Gcm_decryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    FileChecker_outputCheck "${output_file}" "${expected_size}"
    Aes256Gcm_cleanTmpFile "${output_file}"
    echo "文件解密成功！"
    read -s -t 3 -p "按回车键退出。。。"
}

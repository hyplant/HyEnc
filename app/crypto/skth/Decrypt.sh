#!/usr/bin/env bash
test -v INCLUDE_SkthDecrypt && return
INCLUDE_SkthDecrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/cipher/aes_256_gcm/Aes256Gcm.sh"

Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local header_str="SKTH"
    local filename_ext=".sukisu"
    echo "正在准备 SKTH 解密..." 1>&2
    FileChecker_inputCheck "${input_file}" "${header_str}" "${filename_ext}" "32"
    output_file="${input_file%${filename_ext}}"
    if [[ ! "${output_file}" =~ ^.+\..+$ ]]
    then
        output_file="${output_file}.zip"
    fi
    key_hex="$(GetKey_keyHexGet 32)"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    iv_hex="$(Cipher_readHexHead "${input_file}" "4" "12")"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    Aes256Gcm_splitInputFile "${input_file}" "${output_file}" "16"
    Aes256Gcm_decryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    FileChecker_outputCheck "${output_file}" ""
    Aes256Gcm_cleanTmpFile "${output_file}"
    echo "文件解密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

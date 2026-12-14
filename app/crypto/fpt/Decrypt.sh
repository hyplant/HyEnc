#!/usr/bin/env bash
test -v INCLUDE_FptDecrypt && return
INCLUDE_FptDecrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/cipher/aes_256_cbc/Aes256Cbc.sh"

FptDecrypt_splitInputFile() {
    local input_file="$1"
    local output_file="$2"
    local skip_head="16"
    local output_tmp="${output_file}.tmp"
    echo "正在准备输出..." 1>&2
    tail -c "+$(( ${skip_head} + 1 ))" "${input_file}" >"${output_tmp}"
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
    local filename_ext=".fpt"
    echo "正在准备 FPT 解密..." 1>&2
    FileChecker_inputCheck "${input_file}" "" "${filename_ext}" "32"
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
    iv_hex="$(Cipher_readHexHead "${input_file}" "0" "16")"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    FptDecrypt_splitInputFile "${input_file}" "${output_file}"
    Aes256Cbc_decryptFile "${output_file}.tmp" "${output_file}" "${key_hex}" "${iv_hex}"
    FileChecker_outputCheck "${output_file}" ""
    Aes256Cbc_cleanTmpFile "${output_file}"
    echo "文件解密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

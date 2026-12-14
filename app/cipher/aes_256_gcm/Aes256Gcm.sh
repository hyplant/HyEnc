#!/bin/env bash
test -v INCLUDE_Aes256Gcm && return
INCLUDE_Aes256Gcm=""

# AES-256-GCM加密

source "${HYENC_DIR}/cipher/Cipher.sh"
source "${HYENC_DIR}/cipher/aes_256_gcm/Aes256Gcm_Error.sh"

# 加密输入文件
# 参数：$1 输入文件、$2 输出文件、$3 密钥HEX、$4 偏移量HEX
Aes256Gcm_encryptFile() {
    local input_file="$1"
    local output_file="$2"
    local key_hex="$3"
    local iv_hex="$4"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    echo "正在加密..." 1>&2
    openssl enc -e -aes-256-gcm -p -nopad -nosalt \
      -K "${key_hex}" -iv "${iv_hex}" -in "${input_file}" \
      -tag "${output_tag}" -out "${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        Cipher_Error_encrypt "${output_file}"
    fi
    echo "加密完成。" 1>&2
}

# 解密输入文件
# 参数：$1 输入文件、$2 输出文件、$3 密钥HEX、$4 偏移量HEX
# return：openssl错误等级（解密gcm模式下这很重要）
Aes256Gcm_decryptFile() {
    local input_file="$1"
    local output_file="$2"
    local key_hex="$3"
    local iv_hex="$4"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    local errorlevel=""
    local compare_size=""
    local actual_size=""
    echo "正在解密..." 1>&2
    openssl enc -d -aes-256-gcm -p -nopad -nosalt \
      -K "${key_hex}" -iv "${iv_hex}" -in "${output_tmp}" \
      -tag "${output_tag}" -out "${output_file}"
    errorlevel="$?"
    if [[ "${errorlevel}" != "0" ]]
    then
        Aes256Gcm_Warn_decrypt
        actual_size="$(stat -c "%s" "${output_file}")"
        compare_size="$(stat -c "%s" "${output_tmp}")"
        if [[ "${actual_size}" == "" || "${compare_size}" == "" \
          || "${actual_size}" != "${compare_size}" ]]
        then
            Cipher_Error_encrypt "${output_file}"
        fi
        Aes256Gcm_Warn_checked
    fi
    echo "解密完成。" 1>&2
    return "${errorlevel}"
}

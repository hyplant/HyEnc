#!/bin/env bash
test -v INCLUDE_Aes256Ctr && return
INCLUDE_Aes256Ctr=""

# AES-256-CTR加密

source "${HYENC_DIR}/cipher/Cipher.sh"
source "${HYENC_DIR}/cipher/aes_256_ctr/Aes256Ctr_Error.sh"

# 加密输入文件
# 参数：输入文件、输出文件、密钥HEX、偏移量HEX
Aes256Ctr_encryptFile() {
    local input_file="$1"
    local output_file="$2"
    local key_hex="$3"
    local iv_hex="$4"
    echo "正在加密..." 1>&2
    openssl enc -e -aes-256-ctr -p -nopad -nosalt \
      -K "${key_hex}" -iv "${iv_hex}" \
      -in "${input_file}" -out "${output_file}"
    if [[ "$?" != "0" ]]
    then
        Cipher_Error_encrypt "${output_file}"
    fi
    echo "加密完成。" 1>&2
}

# 解密输入文件
# 参数：输入文件、输出文件、密钥HEX、偏移量HEX
Aes256Ctr_decryptFile() {
    local input_file="$1"
    local output_file="$2"
    local key_hex="$3"
    local iv_hex="$4"
    echo "正在解密..." 1>&2
    openssl enc -d -aes-256-ctr -p -nopad -nosalt \
      -K "${key_hex}" -iv "${iv_hex}" \
      -in "${input_file}" -out "${output_file}"
    if [[ "$?" != "0" ]]
    then
        Cipher_Error_decrypt "${output_file}"
    fi
    echo "解密完成。" 1>&2
}

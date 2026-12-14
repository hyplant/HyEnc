#!/bin/env bash
test -v INCLUDE_Aes256Cbc && return
INCLUDE_Aes256Cbc=""

# AES-256-CBC加密

source "${HYENC_DIR}/cipher/Cipher.sh"

# 加密输入文件
# 参数：$1 输入文件、$2 输出文件、$3 密钥HEX、$4 偏移量HEX
Aes256Cbc_encryptFile() {
    local input_file="$1"
    local output_file="$2"
    local key_hex="$3"
    local iv_hex="$4"
    echo "正在加密..." 1>&2
    openssl enc -e -aes-256-cbc -p -nosalt \
      -K "${key_hex}" -iv "${iv_hex}" \
      -in "${input_file}" -out "${output_file}"
    if [[ "$?" != "0" ]]
    then
        Cipher_Error_encrypt "${output_file}"
    fi
    echo "加密完成。" 1>&2
}

# 解密输入文件
# 参数：$1 输入文件、$2 输出文件、$3 密钥HEX、$4 偏移量HEX
Aes256Cbc_decryptFile() {
    local input_file="$1"
    local output_file="$2"
    local key_hex="$3"
    local iv_hex="$4"
    echo "正在解密..." 1>&2
    openssl enc -d -aes-256-cbc -p -nosalt \
      -K "${key_hex}" -iv "${iv_hex}" \
      -in "${input_file}" -out "${output_file}"
    if [[ "$?" != "0" ]]
    then
        Cipher_Error_decrypt "${output_file}"
    fi
    echo "解密完成。" 1>&2
}

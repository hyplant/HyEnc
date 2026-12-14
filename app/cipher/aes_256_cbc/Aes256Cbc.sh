#!/bin/env bash
test -v INCLUDE_Aes256Cbc && return
INCLUDE_Aes256Cbc=""

# AES-256-CBC加密

source "${HYENC_DIR}/cipher/Cipher.sh"
source "${HYENC_DIR}/cipher/aes_256_cbc/Aes256Cbc_Error.sh"

# 加密输入文件
# 参数：输入文件、输出文件、密钥HEX、偏移量HEX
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
# 参数：输入文件、输出文件、密钥HEX、偏移量HEX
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

# 清理临时文件
# 参数：输出文件
Aes256Cbc_cleanTmpFile() {
    local output_file="$1"
    local output_tmp="${output_file}.tmp"
    echo "正在清理临时文件..." 1>&2
    rm -f "${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        Aes256Cbc_Error_tmpClean "${output_tmp}"
    fi
    echo "临时文件清理完成。" 1>&2
}

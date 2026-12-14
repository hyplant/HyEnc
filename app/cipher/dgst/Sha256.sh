#!/bin/env bash
test -v INCLUDE_Sha256 && return
INCLUDE_Sha256=""

source "${HYENC_DIR}/cipher/Cipher.sh"

# 计算文件 SHA-256 摘要
# 参数：输入文件
# 输出：摘要HEX
Sha256_dgst() {
    local input_file="$1"
    local hash_hex=""
    echo "正在计算检验..." 1>&2
    hash_hex="$(
        openssl dgst -sha256 -hex "${input_file}" \
          | awk '{printf("%s",$NF)}'
    )"
    if [[ "${hash_hex}" == "" ]]
    then
        Cipher_Error_dgst
    fi
    echo -n "${hash_hex}"
}

# 计算输入变量 SHA-256 摘要
# 参数：输入文件
# 输出：摘要HEX
Sha256_dgstData() {
    local input_data="$1"
    local hash_hex=""
    hash_hex="$(
        printf '%s' "${input_data}" \
          | openssl dgst -sha256 -hex \
          | awk '{printf("%s",$NF)}'
    )"
    if [[ "${hash_hex}" == "" ]]
    then
        Cipher_Error_dgst
    fi
    echo -n "${hash_hex}"
}

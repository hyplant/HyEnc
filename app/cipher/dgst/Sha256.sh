#!/bin/env bash
test -v INCLUDE_Sha256 && return
INCLUDE_Sha256=""

source "${HYENC_DIR}/cipher/Cipher.sh"
source "${HYENC_DIR}/cipher/dgst/Sha256_Error.sh"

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

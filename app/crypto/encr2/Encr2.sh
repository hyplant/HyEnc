#!/usr/bin/env bash
test -v INCLUDE_Encr2 && return
INCLUDE_Encr2=""

source "${HYENC_DIR}/crypto/encr2/Encr2_Error.sh"

# 派生密钥
# 参数：$1 密钥HEX、$2 KDF信息、$3 派生长度（字节）
# stdin：派生HEX
Encr2_kdfHex() {
    local master_key_hex="$1"
    local kdf_info="$2"
    local kdf_length="$3"
    local kdf_info_hex=""
    local kdf_hex=""
    kdf_info_hex="$(
      printf '%s' "${kdf_info}" \
      | iconv -f UTF-8 -t UTF-8 \
      | xxd -p | tr -d '\n'
    )"
    if [[ "${kdf_info_hex}" == "" ]]
    then
        Encr2_Error_kdf
    fi
    kdf_hex="$(
        openssl.exe kdf -keylen "${kdf_length}" -kdfopt digest:SHA2-256 \
          -kdfopt "hexkey:${master_key_hex}" -kdfopt "hexsalt:00" \
          -kdfopt "hexinfo:${kdf_info_hex}" HKDF \
        | awk '{gsub(/:/,"");printf("%s",tolower($0))}'
    )"
    if [[ "${kdf_hex}" == "" ]]
    then
        Encr2_Error_kdf
    fi
    echo -n "${kdf_hex}"
}

#!/bin/env bash
test -v INCLUDE_Cipher && return
INCLUDE_Cipher=""

source "${HYENC_DIR}/cipher/Cipher_Error.sh"

# 常用工具：从（已加密的）文件读取字节
# 参数：输入文件、跳过头部字节数、读取长度
# 输出：读取到的字节HEX
Cipher_readHexHead() {
    local input_file="$1"
    local skip_head="$2"
    local read_length="$3"
    local read_hex=""
    read_hex="$(
        head -c "$(( ${skip_head} + ${read_length} ))" "${input_file}" \
        | tail -c "${read_length}" | xxd -p | tr -d '\n'
    )"
    if [[ "${read_hex}" == "" ]]
    then
        Cipher_Error_hexRead
    fi
    echo "偏移：读取成功" 1>&2
    echo -n "${read_hex}"
}

Cipher_readHexTail() {
    local input_file="$1"
    local skip_tail="$2"
    local read_length="$3"
    local read_hex=""
    read_hex="$(
        tail -c "$(( ${skip_tail} + ${read_length} ))" "${input_file}" \
        | head -c "${read_length}" | xxd -p | tr -d '\n'
    )"
    if [[ "${read_hex}" == "" ]]
    then
        Cipher_Error_hexRead
    fi
    echo "末尾：读取成功" 1>&2
    echo -n "${read_hex}"
}

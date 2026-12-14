#!/bin/env bash
test -v INCLUDE_FileReader && return
INCLUDE_FileReader=""

# 文件读取工具
# 用于从文件中读取指定位置的字节

source "${HYENC_DIR}/util/FileReader_Error.sh"

# 从文件头部读取字节
# 参数：输入文件、跳过头部字节数、读取长度、成功提示名称（可选）
# 输出：读取到的字节HEX
FileReader_readHexHead() {
    local input_file="$1"
    local skip_head="$2"
    local read_length="$3"
    local hint_name="$4"
    local read_hex=""
    read_hex="$(
        head -c "$(( ${skip_head} + ${read_length} ))" "${input_file}" \
        | tail -c "${read_length}" | xxd -p | tr -d '\n'
    )"
    if [[ "${read_hex}" == "" ]]
    then
        FileReader_Error_hexRead
    fi
    if [[ "${hint_name}" != "" ]]
    then
        echo "${hint_name}：读取成功" 1>&2
    fi
    echo -n "${read_hex}"
}

# 从文件尾部读取字节
# 参数：输入文件、跳过尾部字节数、读取长度、成功提示名称（可选）
# 输出：读取到的字节HEX
FileReader_readHexTail() {
    local input_file="$1"
    local skip_tail="$2"
    local read_length="$3"
    local hint_name="$4"
    local read_hex=""
    read_hex="$(
        tail -c "$(( ${skip_tail} + ${read_length} ))" "${input_file}" \
        | head -c "${read_length}" | xxd -p | tr -d '\n'
    )"
    if [[ "${read_hex}" == "" ]]
    then
        FileReader_Error_hexRead
    fi
    if [[ "${hint_name}" != "" ]]
    then
        echo "${hint_name}：读取成功" 1>&2
    fi
    echo -n "${read_hex}"
}

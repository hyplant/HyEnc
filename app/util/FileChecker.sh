#!/bin/env bash
test -v INCLUDE_FileChecker && return
INCLUDE_FileChecker=""

# 输入/输出文件检查工具类
# 用于检查输入/输出文件是否符合要求
# 以及提供计算文件大小相关功能

source "${HYENC_DIR}/util/FileChecker_Error.sh"

# 输入文件检查
# 参数：$1 输入文件、$2 头部字符串（可选）、$3 文件后缀（可选）、$4 最小文件大小（可选）
# 备注：要处理最大大小，可使用 get_file_size
FileChecker_inputCheck() {
    local input_file="$1"
    local header_str="$2"
    local filename_ext="$3"
    local min_size="$4"
    local input_size=""
    local expected_header=""
    local actual_header=""
    if [[ ! -f "${input_file}" || ! -r "${input_file}" ]]
    then
        FileChecker_Error_inputNotFound "${input_file}"
    fi
    if [[ "${filename_ext}" != "" ]]
    then
        if [[ ! "${input_file}" =~ ^.+${filename_ext}$ ]]
        then
            FileChecker_Error_inputSuffix "${filename_ext}" "${input_file}"
        fi
    fi
    if [[ "${min_size}" != "" ]]
    then
        input_size="$(stat -c "%s" "${input_file}")"
        if [[ "${input_size}" == "" || "${input_size}" -lt "${min_size}" ]]
        then
            FileChecker_Error_inputTooSmall "${input_file}"
        fi
    fi
    if [[ "${header_str}" != "" ]]
    then
        expected_header="$(echo -n "${header_str}" | xxd -p -c 0)"
        actual_header="$(head -c 4 "${input_file}" | xxd -p)"
        if [[ "${actual_header}" == "" || "${actual_header}" != "${expected_header}" ]]
        then
            FileChecker_Error_inputHeader "${input_file}"
        fi
    fi
    echo "输入：${input_file}" 1>&2
}

# 输出文件检查
# 参数：$1 输出文件、$2 预期文件大小（可选）
FileChecker_outputCheck() {
    local output_file="$1"
    local expected_size="$2"
    local actual_size=""
    echo "正在检查输出..." 1>&2
    if [[ ! -f "${output_file}" ]]
    then
        FileChecker_Error_outputCheck "${output_file}"
    fi
    actual_size="$(stat -c "%s" "${output_file}")"
    if [[ "${actual_size}" == "" || "${actual_size}" == "0" ]]
    then
        FileChecker_Error_outputCheck "${output_file}"
    fi
    if [[ "${expected_size}" != "" && "${actual_size}" != "${expected_size}" ]]
    then
        FileChecker_Warn_outputSize
    fi
    echo "输出检查完成。" 1>&2
}

# 获取文件大小HEX
# 参数：$1 输入文件、$2 最大文件大小（可选）
# stdin：文件大小HEX（8字节）
FileChecker_sizeHexGet() {
    local input_file="$1"
    local max_size="$2"
    local input_size=""
    if [[ "${max_size}" != "" ]]
    then
        input_size="$(stat -c %s "${input_file}")"
        if [[ "${input_size}" == "" || "${input_size}" -gt "${max_size}" ]]
        then
            FileChecker_Error_inputTooBig "${max_size}"
        fi
    fi
    printf '%016x' "${input_size}"
}

# 计算文件大小
# 参数：$1 文件大小HEX
# stdin：文件大小DEC
FileChecker_sizeDecCalc() {
    local size_hex="$1"
    local size_dec=""
    size_dec="$((16#${size_hex}))"
    if [[ "${size_dec}" == "" ]]
    then
        FileChecker_Error_sizeCalc
    fi
    echo -n "${size_dec}"
}

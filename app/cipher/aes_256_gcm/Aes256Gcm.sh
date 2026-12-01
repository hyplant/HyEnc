#!/bin/env bash
test -v INCLUDE_Aes256Gcm && return
INCLUDE_Aes256Gcm=""

# AES-256-GCM加密

source "${HYENC_DIR}/cipher/Cipher.sh"
source "${HYENC_DIR}/cipher/aes_256_gcm/Aes256Gcm_Error.sh"

# 分割输入文件为加密数据和验证标签
# 参数：输入文件、输出文件、跳过头部字节数
Aes256Gcm_splitInputFile() {
    local input_file="$1"
    local output_file="$2"
    local skip_head="$3"
    local tag_length="16"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    echo "正在准备输出..." 1>&2
    tail -c "+$(( ${skip_head} + 1 ))" "${input_file}" | head -c "-${tag_length}" >"${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        Aes256Gcm_Error_inputSplit "${output_file}"
    fi
    tail -c "${tag_length}" "${input_file}" >"${output_tag}"
    if [[ "$?" != "0" ]]
    then
        Aes256Gcm_Error_inputSplit "${output_file}"
    fi
    echo "输出：${output_file}" 1>&2
}

# 加密输入文件
# 参数：输入文件、输出文件、密钥HEX、偏移量HEX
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
# 参数：输入文件、输出文件、密钥HEX、偏移量HEX
# 返回：openssl错误等级（解密gcm模式下这很重要）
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

# 组装输出文件
# 参数：输出文件
Aes256Gcm_assembleOutputFile() {
    local output_file="$1"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    echo "正在组装输出文件..." 1>&2
    cat "${output_tmp}" >>"${output_file}"
    if [[ "$?" != "0" ]]
    then
        Aes256Gcm_Error_outputAssemble "${output_file}"
    fi
    cat "${output_tag}" >>"${output_file}"
    if [[ "$?" != "0" ]]
    then
        Aes256Gcm_Error_outputAssemble "${output_file}"
    fi
    echo "输出文件组装完成。" 1>&2
}

# 清理临时文件
# 参数：输出文件
Aes256Gcm_cleanTmpFile() {
    local output_file="$1"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    echo "正在清理临时文件..." 1>&2
    rm -f "${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        Aes256Gcm_Error_tmpClean "${output_tmp}"
    fi
    rm -f "${output_tag}"
    if [[ "$?" != "0" ]]
    then
        Aes256Gcm_Error_tmpClean "${output_tag}"
    fi
    echo "临时文件清理完成。" 1>&2
}

#!/usr/bin/env bash
test -v INCLUDE_LegacyEncrypt && return
INCLUDE_LegacyEncrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/cipher/aes_256_ctr/Aes256Ctr.sh"

# 出错清理（encR1加密）
# 参数：无，读取 HYENC_OUTPUT_FILE
Main_cleanOnError() {
    local output_file="${HYENC_OUTPUT_FILE}"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    rm -f "${output_file}" "${output_tag}" "${output_tmp}" 2>/dev/null
}

# 加密入口
# 参数：$1 输入文件、$2 密钥名称（未使用）
Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local filename_ext=".encR"
    echo "正在准备 encR1 加密..." 1>&2
    FileChecker_inputCheck "${input_file}" "" "" ""
    output_file="${input_file}${filename_ext}"
    HYENC_OUTPUT_FILE="${output_file}"
    key_hex="$(GetKey_keyHexGet 32)"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    iv_hex="$(GetKey_ivHexGetLegacy 16)"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    Aes256Ctr_encryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    echo "文件加密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

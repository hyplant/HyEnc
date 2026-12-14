#!/usr/bin/env bash
test -v INCLUDE_Skm1Encrypt && return
INCLUDE_Skm1Encrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/util/FileStruct.sh"
source "${HYENC_DIR}/cipher/aes_256_gcm/Aes256Gcm.sh"
source "${HYENC_DIR}/crypto/skm1/Skm1.sh"

# 出错清理（SKM1加密）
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
    local input_size=""
    local header_str="SKM1"
    local filename_ext=".sukim1"
    echo "正在准备 SKM1 加密..."
    FileChecker_inputCheck "${input_file}" "" "" ""
    if [[ "${input_file}" =~ ^.+\.pic$ ]]
    then
        output_file="${input_file%.pic}"
    else
        output_file="${input_file}${filename_ext}"
    fi
    HYENC_OUTPUT_FILE="${output_file}"
    key_hex="$(GetKey_keyHexGet 32)"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    iv_hex="$(GetKey_ivHexGet 12)"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    input_size="$(FileChecker_sizeHexGet "${input_file}" "9223372036854775807")"
    if [[ "${input_size}" == "" ]]
    then
        exit 1
    fi
    FileStruct_outputCreate "${output_file}" "${header_str}" "${iv_hex}" "${input_size}"
    Aes256Gcm_encryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    FileStruct_assembleOutputFile "${output_file}" "${output_file}.tmp" "${output_file}.tag"
    Skm1_cleanTmpFile "${output_file}"
    echo "文件加密成功！"
    read -s -t 3 -p "按回车键退出。。。"
}

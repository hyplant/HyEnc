#!/bin/env bash
test -v INCLUDE_SkthEncrypt && return
INCLUDE_SkthEncrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/util/FileStruct.sh"
source "${HYENC_DIR}/cipher/aes_256_gcm/Aes256Gcm.sh"
source "${HYENC_DIR}/crypto/skth/Skth.sh"

# 出错清理（SKTH加密）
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
    local header_str="SKTH"
    local filename_ext=".sukisu"
    echo "正在准备 SKTH 加密..." 1>&2
    FileChecker_inputCheck "${input_file}" "" "" ""
    if [[ ! "${input_file}" =~ ^.+\..zip+$ ]]
    then
        output_file="${input_file%.zip}${filename_ext}"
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
    FileStruct_outputCreate "${output_file}" "${header_str}" "${iv_hex}"
    Aes256Gcm_encryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    FileStruct_assembleOutputFile "${output_file}" "${output_file}.tmp" "${output_file}.tag"
    Skth_cleanTmpFile "${output_file}"
    echo "文件加密成功！"
    read -s -t 3 -p "按回车键退出。。。"
}

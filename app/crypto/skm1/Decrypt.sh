#!/usr/bin/env bash
test -v INCLUDE_Skm1Decrypt && return
INCLUDE_Skm1Decrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/util/FileReader.sh"
source "${HYENC_DIR}/util/FileStruct.sh"
source "${HYENC_DIR}/cipher/aes_256_gcm/Aes256Gcm.sh"
source "${HYENC_DIR}/crypto/skm1/Skm1.sh"

# 出错清理（SKM1解密）
# 参数：无，读取 HYENC_OUTPUT_FILE
Main_cleanOnError() {
    local output_file="${HYENC_OUTPUT_FILE}"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    rm -f "${output_file}" "${output_tag}" "${output_tmp}" 2>/dev/null
}

# 解密入口
# 参数：$1 输入文件、$2 密钥名称（未使用）
Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local expected_size=""
    local header_str="SKM1"
    local filename_ext=".sukim1"
    echo "正在准备 SKM1 解密..."
    FileChecker_inputCheck "${input_file}" "${header_str}" "" "40"
    if [[ "${input_file}" =~ ^.+${filename_ext}$ ]]
    then
        output_file="${input_file%${filename_ext}}"
    else
        output_file="${input_file}.pic"
    fi
    HYENC_OUTPUT_FILE="${output_file}"
    key_hex="$(GetKey_keyHexGet 32)"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    iv_hex="$(FileReader_readHexHead "${input_file}" "4" "20" "偏移")"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    expected_size="$(FileChecker_sizeDecCalc "${iv_hex:24:16}")"
    if [[ "${expected_size}" == "" ]]
    then
        exit 1
    fi
    iv_hex="${iv_hex:0:24}"
    FileStruct_splitFileTail "${input_file}" "${output_file}" "24" "0" "16"
    Aes256Gcm_decryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    FileChecker_outputCheck "${output_file}" "${expected_size}"
    Skm1_cleanTmpFile "${output_file}"
    echo "文件解密成功！"
    read -s -t 3 -p "按回车键退出。。。"
}

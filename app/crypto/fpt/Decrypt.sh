#!/usr/bin/env bash
test -v INCLUDE_FptDecrypt && return
INCLUDE_FptDecrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/util/FileReader.sh"
source "${HYENC_DIR}/util/FileStruct.sh"
source "${HYENC_DIR}/cipher/aes_256_cbc/Aes256Cbc.sh"
source "${HYENC_DIR}/crypto/fpt/Fpt.sh"

# 出错清理（FPT解密）
# 参数：无，读取 HYENC_OUTPUT_FILE
Main_cleanOnError() {
    local output_file="${HYENC_OUTPUT_FILE}"
    local output_tmp="${output_file}.tmp"
    rm -f "${output_file}" "${output_tmp}" 2>/dev/null
}

# 解密入口
# 参数：$1 输入文件、$2 密钥名称（未使用）
Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local filename_ext=".fpt"
    echo "正在准备 FPT 解密..." 1>&2
    FileChecker_inputCheck "${input_file}" "" "${filename_ext}" "32"
    output_file="${input_file%${filename_ext}}"
    if [[ ! "${output_file}" =~ ^.+\..+$ ]]
    then
        output_file="${output_file}.zip"
    fi
    HYENC_OUTPUT_FILE="${output_file}"
    key_hex="$(GetKey_keyHexGet 32)"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    iv_hex="$(FileReader_readHexHead "${input_file}" "0" "16" "偏移")"
    if [[ "${iv_hex}" == "" ]]
    then
        exit 1
    fi
    FileStruct_stripFileHead "${input_file}" "${output_file}" "16"
    Aes256Cbc_decryptFile "${output_file}.tmp" "${output_file}" "${key_hex}" "${iv_hex}"
    FileChecker_outputCheck "${output_file}" ""
    Fpt_cleanTmpFile "${output_file}"
    echo "文件解密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

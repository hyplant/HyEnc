#!/usr/bin/env bash
test -v INCLUDE_Encr2Decrypt && return
INCLUDE_Encr2Decrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/util/FileReader.sh"
source "${HYENC_DIR}/util/FileStruct.sh"
source "${HYENC_DIR}/cipher/aes_256_ctr/Aes256Ctr.sh"
source "${HYENC_DIR}/cipher/dgst/Sha256.sh"
source "${HYENC_DIR}/crypto/encr2/Encr2.sh"

# 出错清理（encR2解密）
# 参数：无，读取 HYENC_OUTPUT_FILE
Main_cleanOnError() {
    local output_file="${HYENC_OUTPUT_FILE}"
    local output_tmp="${output_file}.tmp"
    rm -f "${output_file}" "${output_tmp}" 2>/dev/null
}

# 清理解密临时文件
# 参数：$1 输出文件
Encr2Decrypt_cleanTmpFile() {
    local output_file="$1"
    local output_tmp="${output_file}.tmp"
    echo "正在清理临时文件..." 1>&2
    rm -f "${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Warn_tmpClean "${output_tmp}"
    fi
    echo "临时文件清理完成。" 1>&2
}

# 校验解密结果摘要
# 参数：$1 输出文件、$2 期望摘要HEX
Encr2Decrypt_hashCheck() {
    local output_file="$1"
    local expected_hash="$2"
    local actual_hash=""
    actual_hash="$(Sha256_dgst "${output_file}")"
    if [[ "${actual_hash}" == "" ]]
    then
        exit 1
    fi
    if [[ "${actual_hash}" != "${expected_hash}" ]]
    then
        Encr2_Warn_hash
    fi
}

# 解密入口
# 参数：$1 输入文件、$2 密钥名称（未使用）
Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local master_key_hex=""
    local kdf_info=""
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local expected_size=""
    local expected_hash=""
    local filename_ext=".encR"
    echo "正在准备 encR2 解密..." 1>&2
    FileChecker_inputCheck "${input_file}" "" "${filename_ext}" "32"
    output_file="${input_file%${filename_ext}}"
    HYENC_OUTPUT_FILE="${output_file}"
    expected_size="$(stat -c%s "${input_file}")"
    expected_size="$((${expected_size} - 32))"
    kdf_info="$(basename "${output_file}")/${expected_size}"
    echo "派生输入: ${kdf_info}" 1>&2
    master_key_hex="$(GetKey_keyHexGet 32)"
    if [[ "${master_key_hex}" == "" ]]
    then
        exit 1
    fi
    key_hex="$(Encr2_kdfHex "${master_key_hex}" "${kdf_info}" "48")"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    echo "派生输出：${key_hex}" 1>&2
    iv_hex="${key_hex:64:32}"
    key_hex="${key_hex:0:64}"
    Aes256Ctr_decryptFile "${input_file}" "${output_file}" "${key_hex}" "${iv_hex}"
    expected_hash="$(FileReader_readHexTail "${output_file}" "0" "32" "校验")"
    FileStruct_stripFileTail "${output_file}" "${output_file}" "32"
    mv -f "${output_file}.tmp" "${output_file}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_outputStrip "${output_file}"
    fi
    FileChecker_outputCheck "${output_file}" "${expected_size}"
    Encr2Decrypt_hashCheck "${output_file}" "${expected_hash}"
    echo "文件解密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

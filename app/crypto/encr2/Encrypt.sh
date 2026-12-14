#!/usr/bin/env bash
test -v INCLUDE_Encr2Encrypt && return
INCLUDE_Encr2Encrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/util/FileStruct.sh"
source "${HYENC_DIR}/cipher/aes_256_ctr/Aes256Ctr.sh"
source "${HYENC_DIR}/cipher/dgst/Sha256.sh"
source "${HYENC_DIR}/crypto/encr2/Encr2.sh"

# 出错清理（encR2加密）
# 参数：无，读取 HYENC_OUTPUT_FILE
Main_cleanOnError() {
    local output_file="${HYENC_OUTPUT_FILE}"
    local output_tmp="${output_file}.tmp"
    rm -f "${output_file}" "${output_tmp}" 2>/dev/null
}

# 清理加密临时文件
# 参数：$1 输出文件
Encr2Encrypt_cleanTmpFile() {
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

# 创建加密输出临时文件（复制输入文件并附上其摘要）
# 参数：$1 输入文件、$2 输出文件
Encr2Encrypt_createOutputFile() {
    local input_file="$1"
    local output_file="$2"
    local output_tmp="${output_file}.tmp"
    local input_hash=""
    input_hash="$(Sha256_dgst "${input_file}")"
    if [[ "${input_hash}" == "" ]]
    then
        exit 1
    fi
    cp "${input_file}" "${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_outputCreate "${output_tmp}"
    fi
    echo -n "${input_hash}" | xxd -r -p >>"${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_outputCreate "${output_tmp}"
    fi
}

# 加密入口
# 参数：$1 输入文件、$2 密钥名称（未使用）
Main_crypto() {
    local input_file="$1"
    local keyname="$2"
    local master_key_hex=""
    local kdf_info=""
    local key_hex=""
    local iv_hex=""
    local output_file=""
    local input_size=""
    local filename_ext=".encR"
    echo "正在准备 encR2 加密..." 1>&2
    FileChecker_inputCheck "${input_file}" "" "" ""
    output_file="${input_file}${filename_ext}"
    HYENC_OUTPUT_FILE="${output_file}"
    input_size="$(stat -c%s "${input_file}")"
    kdf_info="$(basename "${input_file}")/${input_size}"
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
    Encr2Encrypt_createOutputFile "${input_file}" "${output_file}"
    Aes256Ctr_encryptFile "${output_file}.tmp" "${output_file}" "${key_hex}" "${iv_hex}"
    Encr2Encrypt_cleanTmpFile "${output_file}"
    echo "文件加密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

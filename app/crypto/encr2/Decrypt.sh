#!/usr/bin/env bash
test -v INCLUDE_Encr2Decrypt && return
INCLUDE_Encr2Decrypt=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/util/FileChecker.sh"
source "${HYENC_DIR}/cipher/aes_256_ctr/Aes256Ctr.sh"
source "${HYENC_DIR}/cipher/dgst/Sha256.sh"
source "${HYENC_DIR}/crypto/encr2/Encr2.sh"

Encr2Decrypt_stripOutputFile() {
    local output_file="$1"
    local strip_size="$2"
    local size=""
    echo "正在处理输出..." 1>&2
    size="$(stat -c%s "${output_file}")"
    truncate -s "$((${size} - ${strip_size}))" "${output_file}"
    if [[ "$?" != "0" ]]
    then
        Encr2_Error_outputStrip "${output_file}"
    fi
    echo "输出：${output_file}" 1>&2
}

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
    expected_hash="$(Cipher_readHexTail "${output_file}" "0" "32")"
    Encr2Decrypt_stripOutputFile "${output_file}" "32"
    FileChecker_outputCheck "${output_file}" "${expected_size}"
    Encr2Decrypt_hashCheck "${output_file}" "${expected_hash}"
    echo "文件解密成功！" 1>&2
    read -s -t 3 -p "按回车键退出。。。" 1>&2
}

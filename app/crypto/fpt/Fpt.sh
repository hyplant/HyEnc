#!/usr/bin/env bash
test -v INCLUDE_Fpt && return
INCLUDE_Fpt=""

source "${HYENC_DIR}/util/FileStruct.sh"
source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/cipher/dgst/Sha256.sh"

# 清理临时文件
Fpt_cleanTmpFile() {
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

# 获取FPT特殊密钥（由Sha256计算）
Fpt_keyHexGetSpecial() {
    local key_data=""
    local key_hex=""
    key_data="$(GetKey_keyGetSpecial "fpt")"
    if [[ "${key_data}" == "" ]]
    then
        exit 1
    fi
    key_hex="$(Sha256_dgstData "${key_data}")"
    if [[ "${key_hex}" == "" ]]
    then
        exit 1
    fi
    echo "密钥：计算成功" 1>&2
    echo -n "${key_hex}"
}

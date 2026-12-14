#!/usr/bin/env bash
test -v INCLUDE_Skm1 && return
INCLUDE_Skm1=""

source "${HYENC_DIR}/util/FileStruct.sh"

# 清理临时文件（SKM1 模式的 .tmp 与 .tag）
# 参数：$1 输出文件
Skm1_cleanTmpFile() {
    local output_file="$1"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    echo "正在清理临时文件..." 1>&2
    rm -f "${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Warn_tmpClean "${output_tmp}"
    fi
    rm -f "${output_tag}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Warn_tmpClean "${output_tag}"
    fi
    echo "临时文件清理完成。" 1>&2
}

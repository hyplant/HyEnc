#!/usr/bin/env bash
test -v INCLUDE_Fpt && return
INCLUDE_Fpt=""

source "${HYENC_DIR}/util/FileStruct.sh"

# 清理临时文件（FPT 模式的 .tmp）
# 参数：$1 输出文件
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

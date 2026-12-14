#!/bin/env bash
test -v INCLUDE_FileStruct && return
INCLUDE_FileStruct=""

# 文件结构处理工具类
# 用于组装、分拆、裁剪输入输出文件
# 以及提供创建输出文件相关功能

source "${HYENC_DIR}/util/FileStruct_Error.sh"

# 创建输出文件（写入头部内容）
# 参数：$1 输出文件、$2 头部字符串、$3 偏移量HEX、$4 原始数据大小HEX（可选）
FileStruct_outputCreate() {
    local output_file="$1"
    local header_str="$2"
    local iv_hex="$3"
    local size_hex="$4"
    echo -n "${header_str}" >"${output_file}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_outputCreate "${output_file}"
    fi
    if [[ "${iv_hex}" != "" ]]
    then
        echo -n "${iv_hex}" | xxd -r -p >>"${output_file}"
        if [[ "$?" != "0" ]]
        then
            FileStruct_Error_outputCreate "${output_file}"
        fi
    fi
    if [[ "${size_hex}" != "" ]]
    then
        echo -n "${size_hex}" | xxd -r -p >>"${output_file}"
        if [[ "$?" != "0" ]]
        then
            FileStruct_Error_outputCreate "${output_file}"
        fi
    fi
    echo "输出：${output_file}" 1>&2
}

# 组装输出文件（将指定临时文件按顺序追加到输出文件）
# 参数：$1 输出文件、$2... 要追加的临时文件列表
FileStruct_assembleOutputFile() {
    local output_file="$1"
    shift
    local output_part=""
    echo "正在组装输出文件..." 1>&2
    for output_part in "${@}"
    do
        cat "${output_part}" >>"${output_file}"
        if [[ "$?" != "0" ]]
        then
            FileStruct_Error_outputAssemble "${output_file}"
        fi
    done
    echo "输出文件组装完成。" 1>&2
}

# 分拆文件尾部（跳过开头与末尾指定字节，保留区间末尾的tag_length字节写入tag，其余写入tmp）
# 参数：$1 输入文件、$2 输出文件、$3 跳过开头字节数、$4 跳过末尾字节数、$5 tag长度
FileStruct_splitFileTail() {
    local input_file="$1"
    local output_file="$2"
    local skip_head="$3"
    local skip_tail="$4"
    local tag_length="$5"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    local content_size=""
    echo "正在准备输出..." 1>&2
    content_size="$(($(stat -c%s "${input_file}") - ${skip_head} - ${skip_tail}))"
    tail -c "+$(( ${skip_head} + 1 ))" "${input_file}" \
      | head -c "-${skip_tail}" \
      | head -c "$(( ${content_size} - ${tag_length} ))" >"${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_inputSplit "${output_file}"
    fi
    tail -c "+$(( ${skip_head} + 1 ))" "${input_file}" \
      | head -c "-${skip_tail}" \
      | tail -c "${tag_length}" >"${output_tag}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_inputSplit "${output_file}"
    fi
    echo "输出：${output_file}" 1>&2
}

# 分拆文件开头（跳过开头与末尾指定字节，保留区间头部的tag_length字节写入tag，其余写入tmp）
# 参数：$1 输入文件、$2 输出文件、$3 跳过开头字节数、$4 跳过末尾字节数、$5 tag长度
FileStruct_splitFileHead() {
    local input_file="$1"
    local output_file="$2"
    local skip_head="$3"
    local skip_tail="$4"
    local tag_length="$5"
    local output_tag="${output_file}.tag"
    local output_tmp="${output_file}.tmp"
    echo "正在准备输出..." 1>&2
    tail -c "+$(( ${skip_head} + 1 ))" "${input_file}" \
      | head -c "-${skip_tail}" \
      | head -c "${tag_length}" >"${output_tag}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_inputSplit "${output_file}"
    fi
    tail -c "+$(( ${skip_head} + 1 ))" "${input_file}" \
      | head -c "-${skip_tail}" \
      | tail -c "+$(( ${tag_length} + 1 ))" >"${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_inputSplit "${output_file}"
    fi
    echo "输出：${output_file}" 1>&2
}

# 裁剪文件头部（跳过开头指定字节，其余写入输出临时文件）
# 参数：$1 输入文件、$2 输出文件、$3 跳过开头字节数
FileStruct_stripFileHead() {
    local input_file="$1"
    local output_file="$2"
    local skip_head="$3"
    local output_tmp="${output_file}.tmp"
    echo "正在准备输出..." 1>&2
    tail -c "+$(( ${skip_head} + 1 ))" "${input_file}" >"${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_outputCreate "${output_file}"
    fi
    echo "输出：${output_file}" 1>&2
}

# 裁剪文件尾部（跳过末尾指定字节，其余写入输出临时文件）
# 参数：$1 输入文件、$2 输出文件、$3 跳过末尾字节数
FileStruct_stripFileTail() {
    local input_file="$1"
    local output_file="$2"
    local skip_tail="$3"
    local output_tmp="${output_file}.tmp"
    echo "正在准备输出..." 1>&2
    head -c "-${skip_tail}" "${input_file}" >"${output_tmp}"
    if [[ "$?" != "0" ]]
    then
        FileStruct_Error_outputCreate "${output_file}"
    fi
    echo "输出：${output_file}" 1>&2
}

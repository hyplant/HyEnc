#!/bin/env bash
test -v INCLUDE_FileStruct_Error && return
INCLUDE_FileStruct_Error=""

# 创建输出文件失败
# 参数：$1 输出文件
FileStruct_Error_outputCreate() {
    local output_file="$1"
    Main_Error_header
    echo "    无法创建输出文件。" 1>&2
    echo "    请确保有权写入目标所在目录。" 1>&2
    Main_cleanOnError
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 组装输出文件失败
# 参数：$1 输出文件
FileStruct_Error_outputAssemble() {
    local output_file="$1"
    Main_Error_header
    echo "    无法组装输出文件。" 1>&2
    echo "    输出文件写入失败或临时文件删除失败。" 1>&2
    echo "    请确保有权写入目标所在目录。" 1>&2
    echo "    且临时文件未被占用。" 1>&2
    Main_cleanOnError
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 分拆输入文件失败
# 参数：$1 输出文件
FileStruct_Error_inputSplit() {
    local output_file="$1"
    Main_Error_header
    echo "    无法创建输出文件。" 1>&2
    echo "    文件可能不可读，或格式不正确。" 1>&2
    echo "    请确保有权写入目标所在目录。" 1>&2
    Main_cleanOnError
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 处理输出文件失败
# 参数：$1 输出文件
FileStruct_Error_outputStrip() {
    local output_file="$1"
    Main_Error_header
    echo "    处理输出失败。" 1>&2
    echo "    请确保有权写入目标所在目录。" 1>&2
    Main_cleanOnError
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 清理临时文件失败告警
# 参数：$1 临时文件
FileStruct_Warn_tmpClean() {
    local output_tmp="$1"
    echo "    警告：无法清理临时文件。" 1>&2
    echo "    警告：${output_tmp}" 1>&2
    echo "    警告：请确保有权写入目标所在目录，" 1>&2
    echo "    警告：且临时文件未被占用。" 1>&2
}

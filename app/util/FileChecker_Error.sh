#!/bin/env bash
test -v INCLUDE_FileChecker_Error && return
INCLUDE_FileChecker_Error=""

# 输入文件不存在或不可读
# 参数：$1 输入文件
FileChecker_Error_inputNotFound() {
    local input_file="$1"
    Main_Error_header
    echo "    输入文件不存在或无法读取。" 1>&2
    echo "    输入文件：${input_file}" 1>&2
    echo "    请确保指定的文件纯在，" 1>&2
    echo "    必须是普通文件，" 1>&2
    echo "    且有读取权限。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 输入文件后缀不正确
# 参数：$1 期望后缀、$2 输入文件
FileChecker_Error_inputSuffix() {
    local outext_str="$1"
    local input_file="$2"
    Main_Error_header
    echo "    输入文件后缀不正确。" 1>&2
    echo "    输入文件：${input_file}" 1>&2
    echo "    文件后缀应当为 ${outext_str}。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 输入文件太小
# 参数：$1 输入文件
FileChecker_Error_inputTooSmall() {
    local input_file="$1"
    Main_Error_header
    echo "    输入文件不正确。" 1>&2
    echo "    输入文件：${input_file}" 1>&2
    echo "    输入文件大小太小，不可能是正确格式。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 输入文件太大
# 参数：$1 最大文件大小
FileChecker_Error_inputTooBig() {
    local max_size="$1"
    Main_Error_header
    echo "    输入文件太大。" 1>&2
    echo "    当前模式最大支持：${max_size}" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 输入文件头不正确
# 参数：$1 输入文件
FileChecker_Error_inputHeader() {
    local input_file="$1"
    Main_Error_header
    echo "    输入文件头不正确。" 1>&2
    echo "    输入文件：${input_file}" 1>&2
    echo "    文件头错误，不可能是正确格式。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 输出文件检查失败
# 参数：$1 输出文件
FileChecker_Error_outputCheck() {
    local output_file="$1"
    Main_Error_header
    echo "    检查输出失败。" 1>&2
    echo "    请确保有权读写目标所在目录。" 1>&2
    Main_cleanOnError
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 文件大小计算出错
# 备注：无参数
FileChecker_Error_sizeCalc() {
    Main_Error_header
    echo "    文件大小计算出错。" 1>&2
    echo "    输入文件可能太大。" 1>&2
    read -s -p "按回车键退出。。。" 1>&2
    exit 1
}

# 文件体积验证失败告警
# 备注：无参数
FileChecker_Warn_outputSize() {
    echo "    警告：解密文件体积验证失败！" 1>&2
    echo "    警告：解密产物不可信，文件可能被篡改！" 1>&2
    echo "    警告：请谨慎使用！！！" 1>&2
}

#!/bin/env bash
test -v INCLUDE_Aes256Gcm_Error && return
INCLUDE_Aes256Gcm_Error=""

# 清理临时文件失败告警
# 参数：$1 临时文件
Aes256Gcm_Warn_tmpClean() {
    local output_tmp="$1"
    echo "    警告：无法清理临时文件。" 1>&2
    echo "    警告：${output_tmp}" 1>&2
    echo "    警告：请确保有权写入目标所在目录，" 1>&2
    echo "    警告：且临时文件未被占用。" 1>&2
}

# 解密异常告警
# 备注：无参数
Aes256Gcm_Warn_decrypt() {
    echo "    警告：解密异常，正在检查..." 1>&2
}

# 解密完整性验证失败告警
# 备注：无参数
Aes256Gcm_Warn_checked() {
    echo "    警告：解密完成但完整性验证失败！" 1>&2
    echo "    警告：解密产物不可信，文件可能被篡改！" 1>&2
    echo "    警告：请谨慎使用！！！" 1>&2
}

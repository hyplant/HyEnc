#!/bin/env bash
test -v INCLUDE_Cipher && return
INCLUDE_Cipher=""

# 密码学相关封装
# 提供各密码学算法通用的错误处理

source "${HYENC_DIR}/cipher/Cipher_Error.sh"

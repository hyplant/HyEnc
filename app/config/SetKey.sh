#!/usr/bin/env bash
test -v INCLUDE_SetKey && return
INCLUDE_SetKey=""

source "${HYENC_DIR}/config/GetKey.sh"
source "${HYENC_DIR}/config/SetKey_Error.sh"

# 初始化配置文件夹
SetKey_configInit() {
    echo "正在初始化配置文件夹..." 1>&2
    if [[ -e "${CONFIG_DIR}" && ! -d "${CONFIG_DIR}" ]]
    then
        rm -rf "${CONFIG_DIR}"
    fi
    if [[ ! -d "${CONFIG_DIR}" ]]
    then
        mkdir -p "${CONFIG_DIR}"
    fi
    if [[ -e "${CONFIG_DIR}/keys" && ! -d "${CONFIG_DIR}/keys" ]]
    then
        rm -rf "${CONFIG_DIR}/keys"
    fi
    if [[ ! -d "${CONFIG_DIR}/keys" ]]
    then
        mkdir -p "${CONFIG_DIR}/keys"
    fi
    if [[ -e "${CONFIG_DIR}/key.txt" && ! -f "${CONFIG_DIR}/key.txt" ]]
    then
        rm -rf "${CONFIG_DIR}/key.txt"
    fi
    if [[ ! -f "${CONFIG_DIR}/key.txt" ]]
    then
        echo -en "default" >"${CONFIG_DIR}/key.txt"
    fi
    echo "配置文件夹已初始化。" 1>&2
}

# 交互式选择密钥
# 输出：选择结果（.表示取消）
SetKey_interactive() {
    local files=()
    local dirs=()
    local file_cnt=""
    local page_cnt=""
    local page_num=""
    local input=""
    local i=""
    local j=""
    local f=""
    local d=""
    local g=""
    local u=""
    local selected=""
    echo "正在加载密钥列表..." 1>&2
    local global_files=()
    mapfile -t global_files < <(
        find "${GLOBAL_DIR}/keys" -maxdepth 1 -type f -name "*.txt" 2>"/dev/null" \
        | sort
    )
    if [[ "$?" != "0" ]]
    then
        SetKey_Error_interactive
    fi
    local user_files=()
    mapfile -t user_files < <(
        find "${CONFIG_DIR}/keys" -maxdepth 1 -type f -name "*.txt" 2>"/dev/null" \
        | sort
    )
    if [[ "$?" != "0" ]]
    then
        SetKey_Error_interactive
    fi
    declare -A override_files
    for f in "${global_files[@]}"
    do
        f="$(basename "${f}" ".txt")"
        files+=("${f}")
        override_files["${f}"]="1"
    done
    unset global_files
    for f in "${user_files[@]}"
    do
        f="$(basename "${f}" ".txt")"
        if [[ -z "${override_files[${f}]}" ]]
        then
            files+=("${f}")
        fi
    done
    unset user_files
    unset override_files
    local global_dirs=()
    mapfile -t global_dirs < <(
        find "${GLOBAL_DIR}/keys" -mindepth 1 -maxdepth 1 -type d 2>"/dev/null" \
        | sort
    )
    if [[ "$?" != "0" ]]
    then
        SetKey_Error_interactive
    fi
    local user_dirs=()
    mapfile -t user_dirs < <(
        find "${CONFIG_DIR}/keys" -mindepth 1 -maxdepth 1 -type d 2>"/dev/null" \
        | sort
    )
    if [[ "$?" != "0" ]]
    then
        SetKey_Error_interactive
    fi
    declare -A override_dirs
    for d in "${global_dirs[@]}"
    do
        d="$(basename "${d}")"
        dirs+=("${d}")
        override_dirs["${d}"]="1"
    done
    unset global_dirs
    for d in "${user_dirs[@]}"
    do
        d="$(basename "${d}")"
        if [[ -z "${override_dirs[${d}]}" ]]
        then
            dirs+=("${d}")
        fi
    done
    unset user_dirs
    unset override_dirs
    file_cnt="${#files[@]}"
    page_cnt="$(( (${file_cnt} + 7) / 8 ))"
    page_num="1"
    while true
    do
        clear 1>&2
        echo "(a/z 上下翻页，1~8 选择文件，q 退出)" 1>&2
        echo "当前密钥：$(GetKey_keynameGet)" 1>&2
        i="$(( (${page_num} - 1) * 8 ))"
        echo "[${page_num}/${page_cnt}]" 1>&2
        echo "====================" 1>&2
        j=1
        for f in "${files[@]:${i}:8}"
        do
            echo -n "${j}. (" 1>&2
            if [[ -f "${GLOBAL_DIR}/keys/${f}.txt" ]]
            then
                echo -n "G" 1>&2
            else
                echo -n "U" 1>&2
            fi
            if [[ -f "${GLOBAL_DIR}/ivs/${f}.txt" ]]
            then
                echo -n "+" 1>&2
            else
                echo -n "-" 1>&2
            fi
            if [[ -f "${GLOBAL_DIR}/ivs/.static/${f}.txt" ]]
            then
                echo -n "!" 1>&2
            else
                echo -n "-" 1>&2
            fi
            echo -n " ," 1>&2
            g=0; u=0
            for d in "${dirs[@]:${i}:8}"
            do
                if [[ -f "${GLOBAL_DIR}/keys/${d}/${f}.txt" ]]
                then
                    g="$(( ${g} + 1 ))"
                elif [[ -f "${CONFIG_DIR}/keys/${d}/${f}.txt" ]]
                then
                    u="$(( ${u} + 1 ))"
                fi
            done
            echo "${g}.${u})  ${f}" 1>&2
            j="$((j + 1))"
        done
        echo "====================" 1>&2
        input=""
        read -s -n 1 input 1>&2
        if [[ "${input}" == "q" ]]
        then
            echo -n "."
            break
        elif [[ "${input}" =~ ^[1-8]$ ]]
        then
            selected="$(( ${i} + ${input} - 1 ))"
            if [[ "${selected}" -lt "${file_cnt}" ]]
            then
                echo -n "${files[${selected}]}"
                break
            fi
        elif [[ "${input}" == "a" && "${page_num}" -gt "1" ]]
        then
            page_num="$((page_num - 1))"
        elif [[ "${input}" == "z" && "${page_num}" -lt "${page_cnt}" ]]
        then
            page_num="$((page_num + 1))"
        fi
    done
}

# 保存当前密钥名称
# 参数：密钥名称
SetKey_configSave() {
    local keyname="$1"
    echo -n "${keyname}" >"${CONFIG_DIR}/key.txt"
    if [[ "$?" -ne "0" ]]
    then
        SetKey_Error_configSave
    fi
    echo "设置密钥成功。" 1>&2
}

# 配置入口（SetKey子命令）
# 参数：密钥名称（可选，为空时交互选择）
Main_config() {
    local selected="$1"
    if [[ ! -d "${CONFIG_DIR}" || ! -d "${CONFIG_DIR}/keys" ]]
    then
        SetKey_configInit
        if [[ ! -d "${CONFIG_DIR}" || ! -d "${CONFIG_DIR}/keys" || ! -f "${CONFIG_DIR}/key.txt" ]]
        then
            SetKey_Error_configInit
        fi
        echo "您可以将密钥保存在 ${CONFIG_DIR}/keys 中。" 1>&2
        sleep 3s
    fi
    if [[ "${selected}" == "" ]]
    then
        selected="$(SetKey_interactive)"
        if [[ "${selected}" == "" ]]
        then
            SetKey_Error_keySelect
        fi
    fi
    if [[ "${selected}" == "." ]]
    then
        echo "已取消选择，未更改密钥。" 1>&2
    else
        echo "已选择：${selected}" 1>&2
        SetKey_configSave "${selected}"
    fi
    read -s -t 3 -p "按回车键退出。" 1>&2
}

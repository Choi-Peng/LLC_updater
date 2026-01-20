#!/bin/bash

dependencies=""
if ! command -v jq &> /dev/null
then
    dependencies="$dependencies jq"
fi
if ! command -v curl &> /dev/null
then
    dependencies="$dependencies curl"
fi
if ! command -v 7z &> /dev/null
then
    dependencies="$dependencies p7zip"
fi

if [ "$dependencies" != "" ]
then
    echo "需要安装以下依赖: $dependencies"
    echo "正在安装..."
    brew install $dependencies
fi

default_bottle_path="$HOME/Library/Application Support/CrossOver/Bottles/Steam"
bottle_path="$default_bottle_path"
root_path=""

show_help() {
    echo "用法: $0 [选项]"
    echo "选项:"
    echo "  -b <bottle_path>   设置 CrossOver 瓶路径 (默认: \"$default_bottle_path\")"
    echo "  -r <root_path>     设置游戏根目录 (默认: 由 bottle_path 推导)"
    echo "  -h                 显示此帮助并退出"
}

while getopts "b:r:h" opt; do
  case $opt in
    b)
      bottle_path="$OPTARG"
      ;;
    r)
      root_path="$OPTARG"
      ;;
    h)
      show_help
      exit 0
      ;;
    \?)
      echo "无效的选项: -$OPTARG" >&2
      show_help
      exit 1
      ;;
    :)
      echo "选项 -$OPTARG 需要一个参数。" >&2
      show_help
      exit 1
      ;;
  esac
done

if [ -z "$root_path" ]; then
    root_path="$bottle_path/drive_c/Program Files (x86)/Steam/steamapps/common/Limbus Company"
fi
data_path="$root_path/LimbusCompany_Data"
lang_path="$data_path/Lang"
zh_path="$lang_path/LLC_zh-CN"
font_path="$zh_path/Font"
info_path="$zh_path/Info"
version_path="$info_path/version.json"

text_link="https://github.com/LocalizeLimbusCompany/LocalizeLimbusCompany/releases/latest"
font_link="https://raw.githubusercontent.com/LocalizeLimbusCompany/LocalizeLimbusCompany/refs/heads/main/Fonts/LLCCN-Font.7z"

check_path() {
    if [ ! -d "$zh_path" ]
    then
        echo "未找到中文资源。"
        read -p "是否安装中文资源？(Y/n): " choice
        choice=${choice:-Y}
        case "$choice" in
            y|Y )
               echo "开始安装..."
               get_latest_version
               install_resource
               ;;
            n|N )
               exit_script
               ;;
            * )
               echo "无效的选项。"
               exit_script
               ;;
        esac
    fi
}

check_version_file() {
    if [ ! -f "$version_path" ]
    then
        read -p "未找到文件: $version_path, 是否重新安装中文资源？(Y/n)" choice
        choice=${choice:-Y}
        case "$choice" in
            y|Y )
               echo "开始安装..."
               get_latest_version
               install_resource
               ;;
            n|N )
               exit_script
               ;;
            * )
               echo "无效的选项。"
               exit_script
               ;;
        esac
    fi
}

get_current_version() {
    cur_version=$(cat "$version_path" | jq '.version')
    echo "当前版本: $cur_version"
}

get_latest_version() {
    text=$(curl -s -L -I -o /dev/null -w "%{url_effective}" "$text_link")
    # echo $text
    lat_version=$(basename "$text")
    echo "最新版本: $lat_version"
}

compare_versions() {
    if [ "$lat_version" != "$cur_version" ]
    then
        read -p "有新版本需要安装, 是否安装新版本？(Y/n)" choice
        choice=${choice:-Y}
        case "$choice" in
            y|Y )
               echo "开始安装..."
               install_resource
               ;;
            n|N )
               echo "已是最新版本。"
               install_font
               ;;
            * )
               echo "无效的选项。"
               exit_script
               ;;
        esac
    else
        echo "已是最新版本。"
        install_font
    fi
}

install_resource() {
    echo "正在下载资源..."
    resource="LimbusLocalize_$lat_version.7z"
    download_link="${text/tag/download}/$resource"
    if ! [ -f "$resource" ]
    then
        curl -LJO "$download_link" --progress-bar
        if [ $? -ne 0 ]; then
            echo "下载失败。"
            exit_script
        fi
    fi

    echo "正在解压..."
    7z x "$resource" -o"$root_path" -aoa >/dev/null
    rm "$resource"
    echo "资源安装完成。"
}

install_font() {
    if ! [ -d "$font_path" ]
    then
        echo "未找到字体，开始安装字体..."
        font="LLCCN-Font.7z"
        echo "正在下载字体..."
        curl -LJO "$font_link" --progress-bar
        if [ $? -ne 0 ]; then
            echo "下载失败。"
            exit_script
        fi
        echo "正在解压..."
        7z x "$font" -o"$root_path" -aoa >/dev/null
        rm "$font"
        echo "字体安装完成。"
    fi
}

exit_script() {
    echo "退出更新器..."
    exit 0
}

check_path
check_version_file
get_current_version
get_latest_version
compare_versions
install_font
exit_script
#!/usr/bin/env bash
# ==============================================================================
# install.sh - Multi-Distro Installer, Status Checker & Uninstaller for lsblk_plus
# ==============================================================================
set -u

resolve_script_dir() {
    local src="$0"
    if command -v readlink >/dev/null 2>&1; then
        local resolved
        resolved=$(readlink -f "$src" 2>/dev/null || true)
        [[ -n "$resolved" ]] && src="$resolved"
    fi
    (cd "$(dirname "$src")" 2>/dev/null && pwd)
}

SCRIPT_DIR="$(resolve_script_dir)"
SRC_BIN="${SCRIPT_DIR}/lsblk_plus"
SRC_LOCALES="${SCRIPT_DIR}/locales"

ACTION=""
SCOPE=""
LANG_ARG=""
UI_LANG="${LSBLK_PLUS_LANG:-en}"
SELECTED_LANGS=()

# ------------------------------------------------------------------------------
# Multi-Distro & Package Manager Detection
# ------------------------------------------------------------------------------
DISTRO_NAME="Unknown Linux"
PKG_MGR="unknown"

detect_distro() {
    if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        DISTRO_NAME="${PRETTY_NAME:-${NAME:-Linux}}"
    elif [[ -r /etc/alpine-release ]]; then
        DISTRO_NAME="Alpine Linux $(cat /etc/alpine-release)"
    fi

    if command -v apt-get >/dev/null 2>&1; then
        PKG_MGR="apt"
    elif command -v pacman >/dev/null 2>&1; then
        PKG_MGR="pacman"
    elif command -v dnf >/dev/null 2>&1; then
        PKG_MGR="dnf"
    elif command -v yum >/dev/null 2>&1; then
        PKG_MGR="yum"
    elif command -v zypper >/dev/null 2>&1; then
        PKG_MGR="zypper"
    elif command -v apk >/dev/null 2>&1; then
        PKG_MGR="apk"
    elif command -v xbps-install >/dev/null 2>&1; then
        PKG_MGR="xbps"
    elif command -v emerge >/dev/null 2>&1; then
        PKG_MGR="emerge"
    else
        PKG_MGR="unknown"
    fi
}

pkg_name_for() {
    local logical="$1"
    case "$PKG_MGR" in
        apt)
            case "$logical" in
                lsblk)   echo "util-linux" ;;
                python3) echo "python3" ;;
                less)    echo "less" ;;
                most)    echo "most" ;;
                clip)    echo "wl-clipboard xclip" ;;
            esac
            ;;
        pacman)
            case "$logical" in
                lsblk)   echo "util-linux" ;;
                python3) echo "python" ;;
                less)    echo "less" ;;
                most)    echo "most" ;;
                clip)    echo "wl-clipboard xclip" ;;
            esac
            ;;
        dnf|yum)
            case "$logical" in
                lsblk)   echo "util-linux" ;;
                python3) echo "python3" ;;
                less)    echo "less" ;;
                most)    echo "most" ;;
                clip)    echo "wl-clipboard xclip" ;;
            esac
            ;;
        zypper)
            case "$logical" in
                lsblk)   echo "util-linux" ;;
                python3) echo "python3" ;;
                less)    echo "less" ;;
                most)    echo "most" ;;
                clip)    echo "wl-clipboard xclip" ;;
            esac
            ;;
        apk)
            case "$logical" in
                lsblk)   echo "util-linux" ;;
                python3) echo "python3" ;;
                less)    echo "less" ;;
                most)    echo "" ;;
                clip)    echo "wl-clipboard xclip" ;;
            esac
            ;;
        xbps)
            case "$logical" in
                lsblk)   echo "util-linux" ;;
                python3) echo "python3" ;;
                less)    echo "less" ;;
                most)    echo "most" ;;
                clip)    echo "wl-clipboard xclip" ;;
            esac
            ;;
        emerge)
            case "$logical" in
                lsblk)   echo "sys-apps/util-linux" ;;
                python3) echo "dev-lang/python" ;;
                less)    echo "sys-apps/less" ;;
                most)    echo "sys-apps/most" ;;
                clip)    echo "gui-apps/wl-clipboard x11-misc/xclip" ;;
            esac
            ;;
        *)
            case "$logical" in
                lsblk)   echo "util-linux" ;;
                python3) echo "python3" ;;
                less)    echo "less" ;;
                most)    echo "most" ;;
                clip)    echo "wl-clipboard xclip" ;;
            esac
            ;;
    esac
}

format_install_cmd() {
    local pkgs="$*"
    case "$PKG_MGR" in
        apt)    echo "sudo apt update && sudo apt install -y ${pkgs}" ;;
        pacman) echo "sudo pacman -S --needed ${pkgs}" ;;
        dnf)    echo "sudo dnf install -y ${pkgs}" ;;
        yum)    echo "sudo yum install -y ${pkgs}" ;;
        zypper) echo "sudo zypper install -y ${pkgs}" ;;
        apk)    echo "sudo apk add ${pkgs}" ;;
        xbps)   echo "sudo xbps-install -Sy ${pkgs}" ;;
        emerge) echo "sudo emerge --ask ${pkgs}" ;;
        *)      echo "Install packages: ${pkgs}" ;;
    esac
}

# ------------------------------------------------------------------------------
# Minimal i18n for installer (default: en)
# ------------------------------------------------------------------------------
load_installer_strings() {
    if [[ "$UI_LANG" == "tr" ]]; then
        I_USAGE="Kullanım: $0 <install|status|uninstall> [--user|--system] [-L|--lang en,tr|all]"
        I_ERR_SRC="Kaynak dosyalar bulunamadı (lsblk_plus veya locales/)."
        I_ERR_REQ="Zorunlu bağımlılık (lsblk) eksik; kurulum iptal edildi."
        I_INSTALLING="lsblk_plus kuruluyor"
        I_INSTALLED_OK="Kurulum tamamlandı."
        I_PATH_WARN="Uyarı: %s dizini PATH içinde değil. Şunu ~/.bashrc veya ~/.zshrc dosyanıza ekleyebilirsiniz:"
        I_STATUS_TITLE="=== lsblk_plus Kurulum Durumu ==="
        I_STATUS_DISTRO="Sistem / Paket"
        I_STATUS_SCOPE="Hedef kapsam"
        I_STATUS_BIN="Çalıştırılabilir"
        I_STATUS_LOC="Dil dosyaları"
        I_STATUS_INPATH="PATH erişimi"
        I_YES="KURULU"
        I_NO="KURULU DEĞİL"
        I_OK="EVET"
        I_MISSING="HAYIR"
        I_UNINSTALLING="lsblk_plus kaldırılıyor"
        I_REMOVED="Kaldırıldı"
        I_NOT_FOUND="Zaten kurulu değil"
        I_DONE="İşlem tamamlandı."
        I_OPT_HINT="Eksik isteğe bağlı paketleri kurmak için"
        I_REQ_HINT="Zorunlu paketi kurmak için"
        I_NEED_ROOT="Uyarı: --system kurulumu için root (sudo) yetkisi gerekebilir."
    else
        I_USAGE="Usage: $0 <install|status|uninstall> [--user|--system] [-L|--lang en,tr|all]"
        I_ERR_SRC="Source files not found (lsblk_plus or locales/)."
        I_ERR_REQ="Required dependency (lsblk) is missing; installation aborted."
        I_INSTALLING="Installing lsblk_plus"
        I_INSTALLED_OK="Installation completed successfully."
        I_PATH_WARN="Warning: %s is not in your PATH. Add this to ~/.bashrc or ~/.zshrc:"
        I_STATUS_TITLE="=== lsblk_plus Installation Status ==="
        I_STATUS_DISTRO="Distro / PkgMgr"
        I_STATUS_SCOPE="Target scope"
        I_STATUS_BIN="Executable"
        I_STATUS_LOC="Locale files"
        I_STATUS_INPATH="In PATH"
        I_YES="INSTALLED"
        I_NO="NOT INSTALLED"
        I_OK="YES"
        I_MISSING="NO"
        I_UNINSTALLING="Uninstalling lsblk_plus"
        I_REMOVED="Removed"
        I_NOT_FOUND="Not installed"
        I_DONE="Done."
        I_OPT_HINT="To install missing optional packages"
        I_REQ_HINT="To install the required package"
        I_NEED_ROOT="Warning: --system scope usually requires root (sudo) privileges."
    fi
}

# Parse arguments
while (( $# > 0 )); do
    case "$1" in
        install|status|uninstall)
            ACTION="$1"
            shift
            ;;
        --user)
            SCOPE="user"
            shift
            ;;
        --system)
            SCOPE="system"
            shift
            ;;
        -L|--lang)
            shift
            if [[ $# -eq 0 ]]; then
                echo -e "\033[1;31m[Error]\033[0m --lang requires a language code or comma-separated list (e.g. en,tr or all)." >&2
                exit 1
            fi
            LANG_ARG="$1"
            shift
            ;;
        --lang=*)
            LANG_ARG="${1#--lang=}"
            shift
            ;;
        -h|--help)
            load_installer_strings
            echo "$I_USAGE"
            exit 0
            ;;
        *)
            load_installer_strings
            echo -e "\033[1;31m[Error]\033[0m Unknown argument: $1" >&2
            echo "$I_USAGE" >&2
            exit 1
            ;;
    esac
done

normalize_lang_code() {
    case "$1" in
        en|en_*)      echo "en" ;;
        tr|tr_TR*)    echo "tr" ;;
        jp|ja|ja_JP*) echo "jp" ;;
        cn|zh|zh_CN*) echo "cn" ;;
        ko|kr|ko_KR*) echo "ko" ;;
        all)          echo "all" ;;
        *)            echo "" ;;
    esac
}

parse_lang_selection() {
    local raw="${LANG_ARG:-}"
    if [[ -z "$raw" ]]; then
        local norm_env
        norm_env="$(normalize_lang_code "$UI_LANG")"
        [[ -n "$norm_env" && "$norm_env" != "all" ]] && UI_LANG="$norm_env" || UI_LANG="en"
        SELECTED_LANGS=("all")
        return 0
    fi

    local IFS=","
    local tokens=()
    read -r -a tokens <<< "$raw"
    local first_ui=""
    local has_all=0
    local tok norm

    for tok in "${tokens[@]}"; do
        tok="${tok// /}"
        [[ -z "$tok" ]] && continue
        norm="$(normalize_lang_code "$tok")"
        if [[ -z "$norm" ]]; then
            echo -e "\033[1;31m[Error]\033[0m Unsupported language: ${tok} (available: en, tr, jp, cn, ko, all)" >&2
            exit 1
        fi
        if [[ "$norm" == "all" ]]; then
            has_all=1
        else
            [[ -z "$first_ui" ]] && first_ui="$norm"
            local dup=0 existing
            for existing in "${SELECTED_LANGS[@]}"; do
                [[ "$existing" == "$norm" ]] && dup=1 && break
            done
            (( dup == 0 )) && SELECTED_LANGS+=("$norm")
        fi
    done

    if (( has_all == 1 || ${#SELECTED_LANGS[@]} == 0 )); then
        SELECTED_LANGS=("all")
    else
        # Always include en as base fallback locale required by lsblk_plus
        local has_en=0 existing
        for existing in "${SELECTED_LANGS[@]}"; do
            [[ "$existing" == "en" ]] && has_en=1 && break
        done
        (( has_en == 0 )) && SELECTED_LANGS=("en" "${SELECTED_LANGS[@]}")
    fi

    UI_LANG="${first_ui:-en}"
}

parse_lang_selection
detect_distro
load_installer_strings

if [[ -z "$ACTION" ]]; then
    echo "$I_USAGE"
    exit 1
fi

if [[ -z "$SCOPE" ]]; then
    if (( EUID == 0 )); then
        SCOPE="system"
    else
        SCOPE="user"
    fi
fi

if [[ "$SCOPE" == "system" ]]; then
    TARGET_BIN_DIR="/usr/local/bin"
    TARGET_SHARE_DIR="/usr/local/share/lsblk_plus"
else
    TARGET_BIN_DIR="${HOME}/.local/bin"
    TARGET_SHARE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/lsblk_plus"
fi

TARGET_BIN="${TARGET_BIN_DIR}/lsblk_plus"
TARGET_LOCALES="${TARGET_SHARE_DIR}/locales"

copy_file_mode() {
    local mode="$1"
    local src="$2"
    local dst="$3"
    if command -v install >/dev/null 2>&1; then
        install -m "$mode" "$src" "$dst"
    else
        cp "$src" "$dst" && chmod "$mode" "$dst"
    fi
}

do_install() {
    if [[ ! -f "$SRC_BIN" || ! -d "$SRC_LOCALES" ]]; then
        echo -e "\033[1;31m[Error]\033[0m ${I_ERR_SRC}" >&2
        exit 1
    fi

    if [[ "$SCOPE" == "system" && "$EUID" -ne 0 ]]; then
        echo -e "\033[1;33m${I_NEED_ROOT}\033[0m" >&2
    fi

    # 1. Check third-party dependencies using lsblk_plus itself
    bash "$SRC_BIN" --lang "$UI_LANG" --check-deps || true
    if ! command -v lsblk >/dev/null 2>&1; then
        local req_pkg
        req_pkg="$(pkg_name_for lsblk)"
        echo -e "\033[1;31m[Error]\033[0m ${I_ERR_REQ}" >&2
        echo -e "\033[1;33m${I_REQ_HINT} (${DISTRO_NAME} / ${PKG_MGR}):\033[0m" >&2
        echo "  $(format_install_cmd "$req_pkg")" >&2
        exit 1
    fi

    # Build distro-specific optional package hint
    local missing_pkgs=()
    if ! command -v python3 >/dev/null 2>&1; then
        local p; p="$(pkg_name_for python3)"
        [[ -n "$p" ]] && missing_pkgs+=("$p")
    fi
    if ! command -v less >/dev/null 2>&1; then
        local p; p="$(pkg_name_for less)"
        [[ -n "$p" ]] && missing_pkgs+=("$p")
    fi
    if ! command -v most >/dev/null 2>&1; then
        local p; p="$(pkg_name_for most)"
        [[ -n "$p" ]] && missing_pkgs+=("$p")
    fi
    if ! command -v wl-copy >/dev/null 2>&1 && ! command -v xclip >/dev/null 2>&1 && ! command -v xsel >/dev/null 2>&1; then
        local p; p="$(pkg_name_for clip)"
        [[ -n "$p" ]] && missing_pkgs+=($p)
    fi

    if (( ${#missing_pkgs[@]} > 0 )); then
        echo -e "\033[1;33m${I_OPT_HINT} (${DISTRO_NAME} / ${PKG_MGR}):\033[0m"
        echo "  $(format_install_cmd "${missing_pkgs[@]}")"
        echo
    fi

    # 2. Copy executable and locale files
    echo -e "\033[1;36m${I_INSTALLING} (${SCOPE})...\033[0m"
    mkdir -p "$TARGET_BIN_DIR" "$TARGET_LOCALES" || exit 1
    copy_file_mode 0755 "$SRC_BIN" "$TARGET_BIN" || exit 1
    if [[ "${SELECTED_LANGS[0]}" == "all" ]]; then
        for lang_file in "${SRC_LOCALES}"/*.lang; do
            [[ -f "$lang_file" ]] && copy_file_mode 0644 "$lang_file" "${TARGET_LOCALES}/$(basename "$lang_file")"
        done
    else
        rm -f "${TARGET_LOCALES}"/*.lang
        local lc
        for lc in "${SELECTED_LANGS[@]}"; do
            if [[ -f "${SRC_LOCALES}/${lc}.lang" ]]; then
                copy_file_mode 0644 "${SRC_LOCALES}/${lc}.lang" "${TARGET_LOCALES}/${lc}.lang"
            fi
        done
    fi

    echo -e "\033[1;32m${I_INSTALLED_OK}\033[0m"
    echo "  -> ${TARGET_BIN}"
    echo "  -> ${TARGET_LOCALES}/"

    if [[ ":${PATH}:" != *":${TARGET_BIN_DIR}:"* ]]; then
        echo
        printf "\033[1;33m${I_PATH_WARN}\033[0m\n" "$TARGET_BIN_DIR"
        echo "  export PATH=\"${TARGET_BIN_DIR}:\$PATH\""
    fi
}

do_status() {
    echo -e "\n\033[1;36m${I_STATUS_TITLE}\033[0m\n"
    printf "  %-16s : %s (%s)\n" "$I_STATUS_DISTRO" "$DISTRO_NAME" "$PKG_MGR"
    printf "  %-16s : %s\n" "$I_STATUS_SCOPE" "$SCOPE"

    if [[ -x "$TARGET_BIN" ]]; then
        printf "  %-16s : \033[1;32m%s\033[0m (%s)\n" "$I_STATUS_BIN" "$I_YES" "$TARGET_BIN"
    else
        printf "  %-16s : \033[1;31m%s\033[0m (%s)\n" "$I_STATUS_BIN" "$I_NO" "$TARGET_BIN"
    fi

    if [[ -d "$TARGET_LOCALES" && -f "${TARGET_LOCALES}/en.lang" ]]; then
        local langs=""
        for lf in "${TARGET_LOCALES}"/*.lang; do
            [[ -f "$lf" ]] || continue
            local b; b="$(basename "$lf" .lang)"
            langs="${langs:+${langs},}${b}"
        done
        printf "  %-16s : \033[1;32m%s\033[0m (%s -> [%s])\n" "$I_STATUS_LOC" "$I_YES" "$TARGET_LOCALES" "$langs"
    else
        printf "  %-16s : \033[1;31m%s\033[0m (%s)\n" "$I_STATUS_LOC" "$I_NO" "$TARGET_LOCALES"
    fi

    if command -v lsblk_plus >/dev/null 2>&1; then
        printf "  %-16s : \033[1;32m%s\033[0m (%s)\n" "$I_STATUS_INPATH" "$I_OK" "$(command -v lsblk_plus)"
    else
        printf "  %-16s : \033[1;33m%s\033[0m\n" "$I_STATUS_INPATH" "$I_MISSING"
    fi

    if [[ -x "$TARGET_BIN" ]]; then
        "$TARGET_BIN" --lang "$UI_LANG" --check-deps
    elif [[ -f "$SRC_BIN" ]]; then
        bash "$SRC_BIN" --lang "$UI_LANG" --check-deps
    fi
}

do_uninstall() {
    echo -e "\033[1;36m${I_UNINSTALLING} (${SCOPE})...\033[0m"
    local removed_any=0

    if [[ -f "$TARGET_BIN" || -L "$TARGET_BIN" ]]; then
        rm -f "$TARGET_BIN"
        echo "  - ${I_REMOVED}: ${TARGET_BIN}"
        removed_any=1
    fi

    if [[ -d "$TARGET_SHARE_DIR" ]]; then
        rm -rf "$TARGET_SHARE_DIR"
        echo "  - ${I_REMOVED}: ${TARGET_SHARE_DIR}"
        removed_any=1
    fi

    if (( removed_any == 0 )); then
        echo "  - ${I_NOT_FOUND} (${TARGET_BIN})"
    else
        echo -e "\033[1;32m${I_DONE}\033[0m"
    fi
}

case "$ACTION" in
    install)   do_install ;;
    status)    do_status ;;
    uninstall) do_uninstall ;;
esac

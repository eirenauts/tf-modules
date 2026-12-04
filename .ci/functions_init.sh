#!/usr/bin/env bash
# shellcheck shell=bash disable=SC1090,SC1091,SC2015,SC2120

TOOL_VERSIONS_FILE="$(git rev-parse --show-toplevel 2>/dev/null || pwd)/.tool-versions"

function get_tool_version() {
    local tool="${1}"
    local version=""
    version="$(awk -v tool="${tool}" '$1 == tool {print $2; exit}' "${TOOL_VERSIONS_FILE}")"
    if [[ -z "${version}" ]]; then
        echo "ERROR: '${tool}' not found in ${TOOL_VERSIONS_FILE}" >&2
        return 1
    fi
    echo "${version}"
}

function install_asdf() {
    local asdf_tmp
    asdf_tmp="$(mktemp -d)"
    pushd "${asdf_tmp}" >/dev/null || return 1

    wget -q https://raw.githubusercontent.com/stephenmoloney/localbox/master/bin/install/asdf.sh
    chmod +x ./asdf.sh && ./asdf.sh

    popd >/dev/null || return 1
    rm -rf "${asdf_tmp}"
}

function install_shfmt() {
    local shfmt_tmp
    shfmt_tmp="$(mktemp -d)"
    pushd "${shfmt_tmp}" >/dev/null || return 1

    wget -q https://raw.githubusercontent.com/stephenmoloney/localbox/master/bin/install/shfmt.sh
    chmod +x shfmt.sh && ./shfmt.sh

    popd >/dev/null || return 1
    rm -rf "${shfmt_tmp}"
}

function install_node() {
    local node_version
    node_version="$(get_tool_version nodejs)" || return 1

    asdf plugin add nodejs https://github.com/asdf-vm/asdf-nodejs.git
    asdf install nodejs "${node_version}"
}

function install_yarn() {
    local yarn_version
    yarn_version="$(get_tool_version yarn)" || return 1

    asdf plugin add yarn
    asdf install yarn "${yarn_version}"
}

function install_npm_modules() {
    yarn install --frozen-lockfile --ignore-optional
}

function install_opentofu() {
    local opentofu_version
    opentofu_version="$(get_tool_version opentofu)" || return 1

    asdf plugin add opentofu https://github.com/virtualroot/asdf-opentofu.git
    asdf install opentofu "${opentofu_version}"
}

function install_deps() {
    ./.ci/exec_functions.sh install_shfmt
    ./.ci/exec_functions.sh install_asdf
    (
        ./.ci/exec_functions.sh install_node &&
            ./.ci/exec_functions.sh install_yarn &&
            ./.ci/exec_functions.sh install_npm_modules &&
            ./.ci/exec_functions.sh install_opentofu
    )
}

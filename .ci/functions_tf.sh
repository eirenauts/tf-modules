#!/usr/bin/env bash
# shellcheck shell=bash disable=SC1090,SC1091,SC2015

function get_tf_backend_az_resource_group() {
    local tf_vars_file="${1}"

    if [[ -z "${tf_vars_file}" ]]; then
        tf_vars_file=terraform.auto.tfvars.json
    fi

    jq -r .terraform_backend.storage_account_resource_group <"${tf_vars_file}"
}

function get_tf_backend_az_storage_account_name() {
    local tf_vars_file="${1}"

    if [[ -z "${tf_vars_file}" ]]; then
        tf_vars_file=terraform.auto.tfvars.json
    fi

    jq -r .terraform_backend.storage_account_name <"${tf_vars_file}"
}

function get_tf_backend_az_storage_container_name() {
    local tf_vars_file="${1}"

    if [[ -z "${tf_vars_file}" ]]; then
        tf_vars_file=terraform.auto.tfvars.json
    fi

    jq -r .terraform_backend.storage_container_name <"${tf_vars_file}"
}

function get_tf_backend_az_storage_container_key() {
    local tf_vars_file="${1}"

    if [[ -z "${tf_vars_file}" ]]; then
        tf_vars_file=terraform.auto.tfvars.json
    fi

    jq -r .terraform_backend.storage_container_key <"${tf_vars_file}"
}

function tf_init_az_backend() {
    local storage_account_resource_group="${1}"
    local storage_account_name="${2}"
    local storage_container_name="${3}"
    local storage_container_key="${4}"
    local sas_token="${5}"
    local additional_args="${6}"

    if [[ -n "${additional_args}" ]]; then
        tofu init \
            -force-copy \
            -input=false \
            -reconfigure \
            -backend-config "resource_group_name=${storage_account_resource_group}" \
            -backend-config "storage_account_name=${storage_account_name}" \
            -backend-config "container_name=${storage_container_name}" \
            -backend-config "key=${storage_container_key}" \
            -backend-config "sas_token=${sas_token}" \
            "${additional_args}"
    else
        tofu init \
            -force-copy \
            -input=false \
            -reconfigure \
            -backend-config "resource_group_name=${storage_account_resource_group}" \
            -backend-config "storage_account_name=${storage_account_name}" \
            -backend-config "container_name=${storage_container_name}" \
            -backend-config "key=${storage_container_key}" \
            -backend-config "sas_token=${sas_token}"
    fi
}

function tf_upgrade_az_backend() {
    tf_init_az_backend "${1}" "${2}" "${3}" "${4}" "${5}" "-upgrade=true"
}

function tf_init_local_backend() {
    local storage_account_resource_group="${1}"
    local storage_account_name="${2}"
    local storage_container_name="${3}"
    local storage_container_key="${4}"
    local sas_token="${5}"
    local additional_args="${6}"

    if [[ -n "${additional_args}" ]]; then
        tofu init \
            -force-copy \
            -input=false \
            -reconfigure \
            -backend-config "resource_group_name=${storage_account_resource_group}" \
            -backend-config "storage_account_name=${storage_account_name}" \
            -backend-config "container_name=${storage_container_name}" \
            -backend-config "key=${storage_container_key}" \
            -backend-config "sas_token=${sas_token}" \
            "${additional_args}"
    else
        tofu init \
            -force-copy \
            -input=false \
            -reconfigure \
            -backend-config "resource_group_name=${storage_account_resource_group}" \
            -backend-config "storage_account_name=${storage_account_name}" \
            -backend-config "container_name=${storage_container_name}" \
            -backend-config "key=${storage_container_key}" \
            -backend-config "sas_token=${sas_token}"
    fi
}

function tf_upgrade_local_backend() {
    tf_init_az_backend "${1}" "${2}" "${3}" "${4}" "${5}" "-upgrade=true"
}

function tf_plan() {
    local target_resource
    target_resource="${1:-}"

    if [[ -z "${target_resource}" ]]; then
        tofu plan
    else
        tofu plan -target="${target_resource}"
    fi
}

function tf_apply() {
    local target_resource
    target_resource="${1:-}"

    if [[ -z "${target_resource}" ]]; then
        tofu apply --auto-approve
    else
        tofu apply -target="${target_resource}" --auto-approve
    fi
}

function tf_destroy() {
    local target_resource
    target_resource="${1:-}"

    if [[ -z "${target_resource}" ]]; then
        tofu destroy
    else
        tofu destroy -target="${target_resource}"
    fi
}

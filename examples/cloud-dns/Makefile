SHELL := /bin/bash
GIT_ROOT_DIR := $(shell git rev-parse --show-toplevel)
TFVARS_FILE := terraform.auto.tfvars.json
TFVARS_FILE_PATH := $(CURDIR)/$(TFVARS_FILE)

.PHONY: \
	print_params \
    init_backend \
    upgrade_backend \
    plan \
    apply

print_params:
	@$(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_resource_group
	@$(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_storage_account_name
	@$(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_storage_container_name
	@$(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_storage_container_key
	@$(GIT_ROOT_DIR)/.ci/exec_functions.sh get_sas_token

init_local_backend:
	rm -rf .terraform
	tofu init -cloud=false

upgrade_local_backend:
	rm -rf .terraform
	rm .terraform.lock.hcl
	tofu init -cloud=false -upgrade

init_backend:
	rm -rf .terraform
	@$(GIT_ROOT_DIR)/.ci/exec_functions.sh tf_init_az_backend \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_resource_group) \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_storage_account_name) \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_storage_container_name) \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_storage_container_key) \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_sas_token)

upgrade_backend:
	rm -rf .terraform
	rm -rf .terraform.lock.hcl
	@$(GIT_ROOT_DIR)/.ci/exec_functions.sh tf_upgrade_az_backend \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_resource_group) \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_storage_account_name) \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_storage_container_name) \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_tf_backend_az_storage_container_key) \
		$$($(GIT_ROOT_DIR)/.ci/exec_functions.sh get_sas_token)

plan:
	@$(GIT_ROOT_DIR)/.ci/exec_functions.sh tf_plan

apply:
	@$(GIT_ROOT_DIR)/.ci/exec_functions.sh tf_apply

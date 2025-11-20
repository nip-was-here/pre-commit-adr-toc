#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2025 nip
SCRIPT_VERSION="Version: 1.0.0 [2025.11.20]"
SCRIPT_AUTHOR="Authors: nip"

set -e
umask 007

t_path_script="${0}"
t_dir_script="$(dirname "${t_path_script}")"
t_help="$(echo -e "This is script for \ncreation & update table of content for ADRs\n\
	Usage:\n\
${t_path_script} <subflag>\n\n\
Subflags:\n\
	Option | Long option | SubOption | Meaning\n\
	-f | --file | <path_to_file> | Path to Markdown with Table of Content\n\
	-d | --debug | | Debug mode - more verbose\n\
	-v | --version | | Print verion info\n\
	-h | --help | | Print help\n\n\
" | column -ts '|')"

function exit_script {
	set +x
	unset err_stat
	case ${1} in
		err)
			shift
			echo -e "\033[1;33mError!\n${@}\033[0m"
			err_stat="yes"
			;;
		warn)
			shift
			echo -e "\033[1;34mWarn!\n${@}\033[0m"
			;;
		info)
			shift
			echo -e "$@"
			;;
	esac
	for key in "${m_list_of_params}"; do
		unset ${key}
	done
	for key in $( set | awk -F\= '/^m_/ {print $1}' ) ; do
		unset ${key}
	done
	for key in $( set | awk -F\= '/^t_/ {print $1}' ) ; do
		unset ${key}
	done
	if [ -z "${err_stat}" ] ; then
		exit 0
	fi
	if [ -n "${err_stat}" -a "${err_stat}" = "yes" ] ; then
		exit 1
	fi
}

function show_details {
	if [ "${t_debug}" = "yes" ] ; then
		set -x
	fi
	:
}

function check_bin() {
	if [ -n "${1}" ] ; then
		if [ "${t_debug}" == "yes" ] ; then
			echo "${2} found"
		fi
	else
		exit_script err "${2} not found, please install it\nRtfm: ${3}"
	fi
}

function check_prereq {
	check_bin "$(command -v "adr")" "ADR tools" "https://github.com/npryce/adr-tools/blob/master/INSTALL.md"
	:
}

trap 'exit_script info "\n\n"' SIGINT

if [[ "${@}" == *"--version"* || "${@}" == *"-v"* ]] ; then
	exit_script info "$(realpath ${0})\n${SCRIPT_VERSION}\n${SCRIPT_AUTHOR}\n\nScript description:\n${t_path_script} -h"
fi

function set_params() {
	m_toc_file="${ADR_TOC_FILE}"
	:
}

set_params

while [ ! -z "${1}" ]; do
	case "${1}" in
		-f|--file)
			shift
			if [ -z "${1}" ] ; then
				exit_script err "The path to the ADRs ToC file is not specified"
			fi
			m_toc_file="${m_toc_file:-${1}}"
			shift
			;;
		-d|--debug)
			shift
			t_debug="yes"
			;;
		-h|--help)
			exit_script info "${t_help}"
			;;
		*)
			exit_script info "Error flag - ${1}\n\n${t_help}"
			;;
	esac
done

m_toc_file="${m_toc_file:-doc/adr/README.md}"
if [ ! -d "$(dirname "${m_toc_file}")" ] ; then
	exit_script err "Directory for ADRs ToC not exist"
fi
if [ -f "${m_toc_file}" ] ; then
	m_prev_toc_hash="$(sha512sum "${m_toc_file}")"
fi
adr generate toc > ${m_toc_file}
m_toc_hash="$(sha512sum "${m_toc_file}")"
if [ "${m_prev_toc_hash}" != "${m_toc_hash}" ] ; then
	exit_script err "ToC updated"
fi

exit_script

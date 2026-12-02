# SPDX-License-Identifier: BSD-2-Clause
# Copyright (c) 2026 The Daemonarchy Project

check_status()
{

	user=$(atf_config_get unprivileged_user nobody)
	uid=$(id -u "$user") || atf_fail "Cannot resolve unprivileged user $user"
	[ "$uid" -ne 0 ] || atf_fail "The target user must be unprivileged"
	su=$(atf_config_get su_path /usr/bin/su)
	atf_check -s exit:"$1" -o inline:"${uid}\n" -e empty \
	    "$su" -m "$user" -c "/usr/bin/id -u; $2"
}

atf_test_case exit_zero
exit_zero_head()
{

	atf_set descr "Preserve a successful unprivileged shell exit"
	atf_set require.user root
	atf_set require.progs id
}
exit_zero_body()
{

	check_status 0 'exit 0'
}

atf_test_case exit_nonzero
exit_nonzero_head()
{

	atf_set descr "Preserve an unsuccessful unprivileged shell exit"
	atf_set require.user root
	atf_set require.progs id
}
exit_nonzero_body()
{

	check_status 7 'exit 7'
}

atf_test_case signal_term
signal_term_head()
{

	atf_set descr "Report SIGTERM termination of the unprivileged shell"
	atf_set require.user root
	atf_set require.progs id
}
signal_term_body()
{

	check_status 143 'kill -TERM $$'
}

atf_test_case signal_kill
signal_kill_head()
{

	atf_set descr "Report SIGKILL termination of the unprivileged shell"
	atf_set require.user root
	atf_set require.progs id
}
signal_kill_body()
{

	check_status 137 'kill -KILL $$'
}

atf_init_test_cases()
{

	atf_add_test_case exit_zero
	atf_add_test_case exit_nonzero
	atf_add_test_case signal_term
	atf_add_test_case signal_kill
}

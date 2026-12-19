"""Names read by hand from sys/sys/syscall.mk and lib/libsys/Makefile.sys (Daemonarchy 1.7 BAZEL-001).

MIASM is the complete list of system call object names from sys/sys/syscall.mk (the .o suffix dropped). PSEUDO and
INTERPOSED are the lists in lib/libsys/Makefile.sys. libsys_stub_names() does what the .for loop at the end of
Makefile.sys does: a name that is not in MDASM, not in NOASM and not in PSEUDO gets an RSYSCALL stub.
"""

MIASM = """
syscall _exit fork read write open close wait4 link unlink chdir fchdir freebsd11_mknod chmod chown break
getpid mount unmount setuid getuid geteuid ptrace recvmsg sendmsg recvfrom accept getpeername getsockname
access chflags fchflags sync kill getppid dup freebsd10_pipe getegid profil ktrace getgid getlogin setlogin
acct sigaltstack ioctl reboot revoke symlink readlink execve umask chroot msync vfork freebsd11_vadvise
munmap mprotect madvise mincore freebsd14_getgroups freebsd14_setgroups getpgrp setpgid setitimer swapon
getitimer getdtablesize dup2 fcntl select fsync setpriority socket connect getpriority bind setsockopt listen
gettimeofday getrusage getsockopt readv writev settimeofday fchown fchmod setreuid setregid rename flock
mkfifo sendto shutdown socketpair mkdir rmdir utimes adjtime setsid quotactl nlm_syscall nfssvc lgetfh getfh
sysarch rtprio semsys msgsys shmsys setfib ntp_adjtime setgid setegid seteuid freebsd11_stat freebsd11_fstat
freebsd11_lstat pathconf fpathconf getrlimit setrlimit freebsd11_getdirentries __syscall __sysctl mlock
munlock undelete futimes getpgid poll freebsd7___semctl semget semop freebsd7_msgctl msgget msgsnd msgrcv
shmat freebsd7_shmctl shmdt shmget clock_gettime clock_settime clock_getres ktimer_create ktimer_delete
ktimer_settime ktimer_gettime ktimer_getoverrun nanosleep ffclock_getcounter ffclock_setestimate
ffclock_getestimate clock_nanosleep clock_getcpuclockid2 ntp_gettime minherit rfork issetugid lchown aio_read
aio_write lio_listio freebsd11_getdents lchmod lutimes freebsd11_nstat freebsd11_nfstat freebsd11_nlstat
preadv pwritev fhopen freebsd11_fhstat modnext modstat modfnext modfind kldload kldunload kldfind kldnext
kldstat kldfirstmod getsid setresuid setresgid aio_return aio_suspend aio_cancel aio_error mlockall
munlockall __getcwd sched_setparam sched_getparam sched_setscheduler sched_getscheduler sched_yield
sched_get_priority_max sched_get_priority_min sched_rr_get_interval utrace kldsym jail nnpfs_syscall
sigprocmask sigsuspend sigpending sigtimedwait sigwaitinfo __acl_get_file __acl_set_file __acl_get_fd
__acl_set_fd __acl_delete_file __acl_delete_fd __acl_aclcheck_file __acl_aclcheck_fd extattrctl
extattr_set_file extattr_get_file extattr_delete_file aio_waitcomplete getresuid getresgid kqueue
freebsd11_kevent extattr_set_fd extattr_get_fd extattr_delete_fd __setugid eaccess afs3_syscall nmount
__mac_get_proc __mac_set_proc __mac_get_fd __mac_get_file __mac_set_fd __mac_set_file kenv lchflags uuidgen
sendfile mac_syscall freebsd11_getfsstat freebsd11_statfs freebsd11_fstatfs freebsd11_fhstatfs ksem_close
ksem_post ksem_wait ksem_trywait ksem_init ksem_open ksem_unlink ksem_getvalue ksem_destroy __mac_get_pid
__mac_get_link __mac_set_link extattr_set_link extattr_get_link extattr_delete_link __mac_execve sigaction
sigreturn getcontext setcontext swapcontext freebsd13_swapoff __acl_get_link __acl_set_link __acl_delete_link
__acl_aclcheck_link sigwait thr_create thr_exit thr_self thr_kill freebsd10__umtx_lock freebsd10__umtx_unlock
jail_attach extattr_list_fd extattr_list_file extattr_list_link ksem_timedwait thr_suspend thr_wake
kldunloadf audit auditon getauid setauid getaudit setaudit getaudit_addr setaudit_addr auditctl _umtx_op
thr_new sigqueue kmq_open kmq_setattr kmq_timedreceive kmq_timedsend kmq_notify kmq_unlink abort2
thr_set_name aio_fsync rtprio_thread sctp_peeloff sctp_generic_sendmsg sctp_generic_sendmsg_iov
sctp_generic_recvmsg pread pwrite mmap lseek truncate ftruncate thr_kill2 freebsd12_shm_open shm_unlink
cpuset cpuset_setid cpuset_getid cpuset_getaffinity cpuset_setaffinity faccessat fchmodat fchownat fexecve
freebsd11_fstatat futimesat linkat mkdirat mkfifoat freebsd11_mknodat openat readlinkat renameat symlinkat
unlinkat posix_openpt jail_get jail_set jail_remove freebsd12_closefrom __semctl msgctl shmctl lpathconf
__cap_rights_get cap_enter cap_getmode pdfork pdkill pdgetpid pselect getloginclass setloginclass
rctl_get_racct rctl_get_rules rctl_get_limits rctl_add_rule rctl_remove_rule posix_fallocate posix_fadvise
wait6 cap_rights_limit cap_ioctls_limit cap_ioctls_get cap_fcntls_limit cap_fcntls_get bindat connectat
chflagsat accept4 pipe2 aio_mlock procctl ppoll futimens utimensat fdatasync fstat fstatat fhstat
getdirentries statfs fstatfs getfsstat fhstatfs mknodat kevent cpuset_getdomain cpuset_setdomain getrandom
getfhat fhlink fhlinkat fhreadlink funlinkat copy_file_range __sysctlbyname shm_open2 shm_rename sigfastblock
__realpathat close_range rpctls_syscall __specialfd aio_writev aio_readv fspacectl sched_getcpu swapoff
kqueuex membarrier timerfd_create timerfd_gettime timerfd_settime kcmp getrlimitusage fchroot setcred
exterrctl inotify_add_watch_at inotify_rm_watch getgroups setgroups jail_attach_jd jail_remove_jd kexec_load
pdrfork pdwait renameat2 pdopenpid pddupfd pdptrace chaltroot fchaltroot""".replace("\n", " ").strip().split(" ")

# lib/libsys/Makefile.sys
PSEUDO_BASE = ["__realpathat", "clock_gettime", "getlogin", "gettimeofday", "sched_getcpu"]

INTERPOSED = """accept accept4 aio_suspend clock_nanosleep close connect fcntl fdatasync fsync fork kevent msync
nanosleep open openat pdfork pdwait poll ppoll pselect ptrace read readv recvfrom recvmsg select sendmsg sendto
setcontext sigaction sigprocmask sigsuspend sigtimedwait sigwait sigwaitinfo swapcontext wait4 wait6 write writev""".replace("\n", " ").strip().split(" ")

PSEUDO = PSEUDO_BASE + INTERPOSED

# <arch>/Makefile.sys: MDASM (hand-written assembly that replaces the generated stub of the same name).
MDASM = {
    "amd64": ["vfork", "cerror", "getcontext"],
    "aarch64": ["cerror", "vfork"],
}

def _w(l):
    return [x for x in l if x]

def libsys_stub_names(cpu):
    """The system calls that get a generated RSYSCALL stub on cpu ("amd64" or "aarch64")."""
    names = MIASM
    if cpu == "aarch64":
        # aarch64/Makefile.sys: MIASM:= ${MIASM:Nfreebsd[467]_*}
        names = [n for n in names if not (n.startswith("freebsd4_") or n.startswith("freebsd6_") or n.startswith("freebsd7_"))]
    return [n for n in names if n not in MDASM[cpu] and n not in PSEUDO]

def libsys_stubs(name, cpu, dynamic_libc = False):
    """Genrules that write the stubs the way Makefile.sys does: <name>.S with RSYSCALL, _<name>.S with PSEUDO.

    Outputs are named <prefix><n>.S. Returns the list of generated file labels. With dynamic_libc the stubs
    for the shared libc are the same text: the empty body comes from -D_SYSCALL_BODY(name)= on the compile line.
    """
    asm = libsys_stub_names(cpu)
    pseudo = ["_" + p for p in PSEUDO]
    feature = ""
    if cpu == "aarch64":
        feature = "printf '#include <sys/elf_common.h>\\nGNU_PROPERTY_AARCH64_FEATURE_1_NOTE(GNU_PROPERTY_AARCH64_FEATURE_1_VAL)\\n' >> $$f; "
    note = "printf '\\t.section .note.GNU-stack,\"\",%%progbits\\n' >> $$f; "
    cmd = (
        "for n in " + " ".join(asm) + "; do f=$(@D)/stubs_" + cpu + "/$$n.S; " +
        "printf '/* %sgenerated by libsys/Makefile.sys */\\n' @ > $$f; printf '#include \"compat.h\"\\n' >> $$f; " +
        "printf '#include \"SYS.h\"\\nRSYSCALL(%s)\\n' $$n >> $$f; " + note + feature + "done; " +
        "for n in " + " ".join(PSEUDO) + "; do f=$(@D)/stubs_" + cpu + "/_$$n.S; " +
        "printf '/* %sgenerated by libsys/Makefile.sys */\\n' @ > $$f; printf '#include \"compat.h\"\\n' >> $$f; " +
        "printf '#include \"SYS.h\"\\nPSEUDO(%s)\\n' $$n >> $$f; " + note + feature + "done"
    )
    outs = [n + ".S" for n in asm] + [n + ".S" for n in pseudo]
    native.genrule(name = name, visibility = ["//visibility:public"], outs = ["stubs_" + cpu + "/" + o for o in outs], cmd = cmd, message = "Generating system call stubs (" + cpu + ")")
    return [":" + name]

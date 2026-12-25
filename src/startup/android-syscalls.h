#ifndef DARLING_ANDROID_SYSCALLS_H
#define DARLING_ANDROID_SYSCALLS_H

// Android runs applications under a seccomp filter that answers a system call it does
// not list with SIGSYS, which ends the process. Darling's host programs try newer calls
// (pidfd_open, userfaultfd, mseal, ...) and do without them on ENOSYS, so that is what
// such a call returns here. A program calls this first thing in main(); the handler lasts
// until exec, or in mldr until the guest installs its own.
#if defined(__ANDROID__) && defined(__aarch64__)
#include <errno.h>
#include <signal.h>
#include <string.h>
#include <ucontext.h>

static void darlingRefusedSyscall(int signum, siginfo_t* info, void* context)
{
	ucontext_t* uc = (ucontext_t*) context;

	if (info->si_code != 1 /* SYS_SECCOMP */)
	{
		// Sent by a process: what it would have done without this handler.
		signal(signum, SIG_DFL);
		raise(signum);
		return;
	}
	// The program counter is already past the call.
	uc->uc_mcontext.regs[0] = (unsigned long long) -ENOSYS;
}

static inline void darlingAnswerRefusedSyscalls(void)
{
	struct sigaction action;

	memset(&action, 0, sizeof(action));
	action.sa_sigaction = darlingRefusedSyscall;
	action.sa_flags = SA_SIGINFO | SA_ONSTACK | SA_NODEFER | SA_RESTART;
	sigemptyset(&action.sa_mask);
	sigaction(SIGSYS, &action, NULL);
}
#else
static inline void darlingAnswerRefusedSyscalls(void)
{
}
#endif

#endif

// Bionic has memfd_create() from API level 30 on; the kernel and Android's seccomp
// filter have the call before that. For host programs built for an older level.
#include <sys/syscall.h>
#include <unistd.h>

#if defined(__ANDROID__) && __ANDROID_API__ < 30
int memfd_create(const char* name, unsigned int flags)
{
	return (int) syscall(SYS_memfd_create, name, flags);
}
#endif

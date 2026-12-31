// Android: ver cambia_hd.h. Compilar: bash tools/red_nativa/compila_jni.sh
#include <jni.h>
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
#include <sys/syscall.h>
#include <sys/uio.h>
#include "cambia_hd.h"
static CambiaHD H; static int listo = 0;
static bool lee(void *d, const void *s, size_t n) {
	iovec a = {d, n}, b = {(void *)s, n}; return syscall(__NR_process_vm_readv, (long)getpid(), &a, 1L, &b, 1L, 0L) == (long)n;
}
static bool abre(void *p, size_t n) {
	uintptr_t t = sysconf(_SC_PAGESIZE), a = (uintptr_t)p / t * t, b = ((uintptr_t)p + n + t - 1) / t * t;
	return !mprotect((void *)a, b - a, PROT_READ | PROT_WRITE);
}
extern "C" JNIEXPORT jint JNICALL Java_com_actermario_CambiaHD_pon(JNIEnv *e, jclass, jbyteArray d, jint hd) {
	if (!listo) {
		if (!d) return 0;
		listo = 1; H.lee = lee; jsize l = e->GetArrayLength(d); jbyte *p = e->GetByteArrayElements(d, 0);
		if (H.carga((unsigned char *)p, l)) {
			std::vector<std::pair<uintptr_t, uintptr_t>> z; char s[512];
			if (FILE *m = fopen("/proc/self/maps", "r")) {
				while (fgets(s, sizeof s, m)) {
					unsigned long a, b; char q[8], r[256] = "";
					if (sscanf(s, "%lx-%lx %7s %*s %*s %*s %255s", &a, &b, q, r) < 3 || q[0] != 'r' || q[3] != 'p' || !strncmp(r, "/dev", 4) || !strncmp(r, "/memfd", 6) || strstr(r, "dalvik")) continue;
					if (!z.empty() && z.back().second == a) z.back().second = b; else z.push_back({a, b});
				}
				fclose(m);
			}
			for (auto &q : z) H.busca((unsigned char *)q.first, q.second - q.first);
		}
		e->ReleaseByteArrayElements(d, p, JNI_ABORT);
	}
	return H.pon(hd != 0, abre);
}

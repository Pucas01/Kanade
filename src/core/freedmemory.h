#pragma once
#ifdef __GLIBC__
#include <malloc.h>
#endif

inline void returnFreedMemory() {
#ifdef __GLIBC__
  malloc_trim(0);
#endif
}

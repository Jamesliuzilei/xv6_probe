// Modifications by Z. Liu and Y. Wang, 2025

#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
    int iterations = 50000;

    uint64 start = pmuread(0);

    for (int i = 0; i < iterations; i++) {
        getpid();   // use a simple syscall
    }

    uint64 end = pmuread(0);

    uint64 total = end - start;
    uint64 per_call = total / iterations;

    printf("syscall latency: %ld cycles per getpid()\n", per_call);
    exit(0);
}

// Modifications by Z. Liu and Y. Wang, 2025

#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int main() {
    uint64 total_cycles = 0;
    uint64 total_instrs = 0;

    printf("Measuring performance over 200 repetitions of a simple loop...\n");

    for (int rep = 0; rep < 200; rep++) {
        uint64 c0 = pmuread(0);  // cycles
        uint64 i0 = pmuread(1);  // instructions retired

        int sum = 0;
        for (int i = 0; i < 1000; i++) sum += i;

        uint64 c1 = pmuread(0);
        uint64 i1 = pmuread(1);

        total_cycles = (c1 - c0);
        total_instrs = (i1 - i0);

        printf("%d, %lu, %lu\n", sum, total_cycles, total_instrs);
    }

    printf("Measuring performance over 200 increasing workloads.\n");

    for (int size = 1000; size <= 200000; size += 1000) {
        uint64 c0 = pmuread(0);  // cycles
        uint64 i0 = pmuread(1);  // instructions retired

        int sum = 0;
        for (int i = 0; i < size; i++) sum += i;

        uint64 c1 = pmuread(0);
        uint64 i1 = pmuread(1);

        total_cycles = (c1 - c0);
        total_instrs = (i1 - i0);

        printf("%d, %d, %lu, %lu\n", sum, size, total_cycles, total_instrs);
    }

    return 0;

}



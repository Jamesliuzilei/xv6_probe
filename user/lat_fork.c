// Modifications by Z. Liu and Y. Wang, 2025

#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
    int iterations = 2500;
    uint64 start, end;
    char *args[] = { "noop", 0 };  // full path to noop

    start = pmuread(0);

    for (int i = 0; i < iterations; i++) {
        int pid = fork();
        if (pid == 0) {
            exec("noop", args);  // exec should not return
            exit(1);
        } else {
            wait(0);
        }
    }

    end = pmuread(0);
    printf("fork+exec: %ld cycles\n", (end - start) / iterations);

    exit(0);
}

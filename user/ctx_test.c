// Modifications by Z. Liu and Y. Wang, 2025

#include "kernel/types.h"
#include "user/user.h"

#define ITERATIONS 5
#define LOOP_PER_ITER 100000

int main() {
    // Initialize a user-space lock for printing
    lock_init();

    int pid = fork();
    if (pid < 0) {
        printf("Fork failed!\n");
        exit(1);
    }

    for (int iter = 0; iter < ITERATIONS; iter++) {
        for (int i = 0; i < LOOP_PER_ITER; i++);
        yield();

        lock_acquire();
        printf("PID %d at iteration %d\n", getpid(), iter);
        lock_release();
    }

    if (pid > 0) {
        // Parent waits for child
        wait(0);
        lock_acquire();
        printf("Context switch test done\n");
        lock_release();
    }

    exit(0);
}


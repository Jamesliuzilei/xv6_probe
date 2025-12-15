// Modifications by Z. Liu and Y. Wang, 2025

#include "kernel/types.h"
#include "user/user.h"

#define MAX_CHILD 2
#define MAX_DEPTH 2

void fork_tree(int depth) {
    if (depth == 0) return;

    int parent_pid = getpid();
    
    for (int i = 0; i < MAX_CHILD; i++) {
        int pid = fork();
        if (pid < 0) {
            lock_acquire();
            printf("Fork failed at depth %d, i=%d\n", depth, i);
            lock_release();
            continue;
        }
        if (pid == 0) {
            // Child process - no printing here
            fork_tree(depth - 1);
            exit(0);
        } else {
            // Only parent prints
            lock_acquire();
            printf("Depth %d: PID %d forked child PID %d (child #%d)\n", 
                   MAX_DEPTH - depth + 1, parent_pid, pid, i + 1);
            lock_release();
        }
    }

    // Parent waits for children
    for (int i = 0; i < MAX_CHILD; i++) {
        wait(0);
    }
}

int main() {
    lock_init();
    lock_acquire();
    printf("Starting fork test\n");
    lock_release();

    fork_tree(MAX_DEPTH);

    lock_acquire();
    printf("Fork test done\n");
    lock_release();

    exit(0);
}

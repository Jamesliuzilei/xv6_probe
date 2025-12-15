// Modifications by Z. Liu and Y. Wang, 2025

#include "kernel/types.h"
#include "user/user.h"

int main() {
    int fd[2];
    char buf;

    // Pipe
    printf("Calling pipe(fd)\n");
    pipe(fd);

    // Write
    printf("Calling write(fd[1], \"x\", 1)\n");
    write(fd[1], "x", 1);

    // Read
    printf("Calling read(fd[0], &buf, 1)\n");
    read(fd[0], &buf, 1);

    // Close
    printf("Calling close(fd[0])\n");
    close(fd[0]);
    printf("Calling close(fd[1])\n");
    close(fd[1]);

    // Yield
    printf("Calling yield()\n");
    yield();

    // User-space lock
    printf("Calling lock_init()\n");
    lock_init();
    printf("Calling lock_acquire()\n");
    lock_acquire();
    printf("Calling lock_release()\n");
    lock_release();

    // Exit
    printf("Calling exit(0)\n");
    exit(0);
}


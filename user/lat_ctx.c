// user/ctxbench.c
// Simple xv6 context switch ring benchmark (LMbench-style)
// Builds a ring of 'procs' processes connected by pipes.
// Measures cycles per token hop using rdcycle().
// Modifications by Z. Liu and Y. Wang, 2025

#include "kernel/types.h"
#include "user/user.h"

#define ITER 20000      // measurement iterations (adjustable)
#define WARMUP 2000    // warmup iterations
#define MAXPROCS 128


void child_loop(int rd, int wr, int process_size) {
    int token;
    // optional memory touch:
    char *buf = 0;
    if (process_size > 0) {
        buf = malloc(process_size);
        if (buf) memset(buf, 0, process_size);
    }

    while (1) {
        if (read(rd, &token, sizeof(token)) != sizeof(token)) break;
        // simulate touching memory to model process size
        if (buf) buf[0] ^= token;
        if (write(wr, &token, sizeof(token)) != sizeof(token)) break;
    }
    exit(0);
}

int create_pipes_and_daemons(int procs, int process_size, int p[][2], int pids[]) {
    // create pipes
    for (int i = 0; i < procs; i++) {
        if (pipe(p[i]) < 0) {
            fprintf(2, "pipe failed\n");
            return i;
        }
    }
    // fork daemons (process 1..procs-1)
    for (int i = 1; i < procs; i++) {
        int pid = fork();
        if (pid < 0) {
            fprintf(2, "fork failed\n");
            return i;
        }
        if (pid == 0) {
            // child: close unused ends
            for (int j = 0; j < procs; j++) {
                if (j != i-1) close(p[j][0]); // keep read of previous
                if (j != i)   close(p[j][1]); // keep write of this
            }
            // child loop: read from p[i-1][0], write to p[i][1]
            child_loop(p[i-1][0], p[i][1], process_size);
            // NOTREACHED
        } else {
            pids[i] = pid;
        }
    }
    // parent closes unused fds for children semantics:
    for (int j = 1; j < procs; j++) {
        // parent will keep p[0][1] (write of first) and p[procs-1][0] (read of last)
        if (j != 0) close(p[j][1]); // close parent's write of other pipes
        if (j != procs-1) close(p[j][0]); // close parent's read of other pipes
    }
    return procs;
}

int main(int argc, char *argv[]) {
    if (argc < 2) {
        fprintf(2, "Usage: ctxbench <procs> [process_size_bytes]\n");
        exit(1);
    }
    int procs = atoi(argv[1]);
    int process_size = 0;
    if (argc >= 3) process_size = atoi(argv[2]);

    if (procs < 1 || procs > MAXPROCS) {
        fprintf(2, "procs must be 1..%d\n", MAXPROCS);
        exit(1);
    }

    int p[MAXPROCS][2];
    int pids[MAXPROCS];
    for (int i = 0; i < MAXPROCS; i++) pids[i] = 0;

    int got = create_pipes_and_daemons(procs, process_size, p, pids);
    if (got < procs) {
        fprintf(2, "Failed to create pipes/daemons\n");
        exit(1);
    }

    // Ensure token is in pipeline by doing one handshake
    int token = 1;
    if (write(p[0][1], &token, sizeof(token)) != sizeof(token)) {
        fprintf(2, "initial write failed\n");
        exit(1);
    }
    if (read(p[procs-1][0], &token, sizeof(token)) != sizeof(token)) {
        fprintf(2, "initial read failed\n");
        exit(1);
    }

    // warmup
    for (int i = 0; i < WARMUP; i++) {
        token = i;
        if (write(p[0][1], &token, sizeof(token)) != sizeof(token)) {
            fprintf(2, "warmup write failed\n");
            exit(1);
        }
        if (read(p[procs-1][0], &token, sizeof(token)) != sizeof(token)) {
            fprintf(2, "warmup read failed\n");
            exit(1);
        }
    }

    // measurement
    uint64 t0 = pmuread(0);
    for (int i = 0; i < ITER; i++) {
        token = i;
        if (write(p[0][1], &token, sizeof(token)) != sizeof(token)) {
            fprintf(2, "write failed\n");
            exit(1);
        }
        if (read(p[procs-1][0], &token, sizeof(token)) != sizeof(token)) {
            fprintf(2, "read failed\n");
            exit(1);
        }
    }
   uint64 t1 = pmuread(0);

   uint64 total_cycles = t1 - t0;
    // Each iteration wrote once and read once: token made one full circle.
    // Approx token hops per iteration = procs (one hop per process)
    // Rough estimate: cycles per hop = total_cycles / (ITER * procs)
    // If you consider a "context switch" roughly 1 hop (depends on blocking semantics).

    printf("procs %d iterations %d total_cycles %ld\n", procs, ITER, total_cycles);
    printf("cycles per context-switch (approx): %ld\n", total_cycles / (ITER * procs));

    // cleanup: close and kill children
    // Close parent's ends
    close(p[0][1]);
    close(p[procs-1][0]);
    for (int i = 1; i < procs; i++) {
        if (pids[i] > 0) {
            kill(pids[i]); // xv6 kill takes pid only
            wait(0); // collect each
        }
    }
    exit(0);
}

#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/fcntl.h"
#include "user/user.h"

// ============================================================================
// Internal helper functions (core logic without output)
// ============================================================================

// Performs CPU-intensive computation: calculates sum of squares with XOR mixing
// Returns the final sum value (prevents compiler optimization)
uint64 benchmark_cpu_internal(int n) {
    uint64 sum = 0;
    for (int i = 0; i < n; i++) {
        sum += i * i;
        sum ^= (sum >> 13);  // Data dependency to prevent optimization
    }
    return sum;
}

// Performs repeated system calls (getpid) to measure syscall overhead
void benchmark_syscall_internal(int n) {
    for (int i = 0; i < n; i++) {
        getpid();
    }
}

// Performs repeated fork operations to measure process creation overhead
// Returns the number of successful forks
int benchmark_fork_internal(int n) {
    int success = 0;
    for (int i = 0; i < n; i++) {
        int pid = fork();
        if (pid < 0) {
            // Fork failed, skip and continue (allows testing under resource pressure)
            continue;
        } else if (pid == 0) {
            // Child process: exit immediately without any output
            exit(0);
        } else {
            // Parent process: wait for child and count success
            wait(0);
            success++;
        }
    }
    return success;
}

// Performs repeated file write operations to measure I/O performance
// Returns 0 on success, -1 on failure
int benchmark_io_internal(int n) {
    char buf[512];
    
    // Fill buffer with cyclic alphabetic pattern
    for (int i = 0; i < 512; i++) {
        buf[i] = 'A' + (i % 26);
    }
    
    // Create test file
    int fd = open("benchmark_testfile", O_CREATE | O_RDWR);
    if (fd < 0) {
        return -1;
    }
    
    // Perform n write operations
    for (int i = 0; i < n; i++) {
        write(fd, buf, sizeof(buf));
    }
    
    // Clean up: close and remove test file
    close(fd);
    unlink("benchmark_testfile");
    
    return 0;
}

// ============================================================================
// Public benchmark functions (interfaces with output)
// ============================================================================

// CPU-intensive benchmark: measures computational performance
void benchmark_cpu(int n) {
    uint64 sum = benchmark_cpu_internal(n);
    printf("CPU: n=%d sum=%lu\n", n, sum);
}

// System call intensive benchmark: measures syscall overhead
void benchmark_syscall(int n) {
    benchmark_syscall_internal(n);
    printf("SYSCALL: n=%d\n", n);
}

// Process creation benchmark: measures fork/wait overhead
void benchmark_fork(int n) {
    int success = benchmark_fork_internal(n);
    printf("FORK: n=%d success=%d\n", n, success);
}

// I/O intensive benchmark: measures file write performance
void benchmark_io(int n) {
    int result = benchmark_io_internal(n);
    if (result < 0) {
        printf("IO: ERROR failed_to_open\n");
        exit(1);
    }
    printf("IO: n=%d\n", n);
}

// Mixed workload benchmark: combines CPU, syscall, fork, and I/O operations
// Executes all four phases and reports aggregate results
void benchmark_mixed(int n) {
    // Calculate iteration counts for each phase
    int compute_iters = n * 100;
    int syscall_count = (n / 10) > 0 ? (n / 10) : 1;
    int fork_count = (n / 100) > 0 ? (n / 100) : 1;
    int io_count = (n / 100) > 0 ? (n / 100) : 1;
    
    // Phase 1: Computation (reuse CPU benchmark logic)
    uint64 sum = benchmark_cpu_internal(compute_iters);
    
    // Phase 2: System calls (reuse syscall benchmark logic)
    benchmark_syscall_internal(syscall_count);
    
    // Phase 3: Process creation (reuse fork benchmark logic)
    int forks_success = benchmark_fork_internal(fork_count);
    
    // Phase 4: I/O operations (reuse I/O benchmark logic)
    benchmark_io_internal(io_count);
    
    // Output combined results (io_count instead of io_result to avoid unused variable)
    printf("MIXED: n=%d compute=%d syscalls=%d forks=%d io=%d sum=%lu\n",
           n, compute_iters, syscall_count, forks_success, io_count, sum);
}

// ============================================================================
// Main entry point
// ============================================================================
int main(int argc, char *argv[]) {
    // Check arguments
    if (argc < 2) {
        printf("Usage: benchmark <test> [n]\nTests: cpu, syscall, fork, io, mixed\n");
        exit(1);
    }
    
    char *test = argv[1];
    int n = 1000;  // Default iteration count
    
    // Parse iteration count if provided
    if (argc > 2) {
        n = atoi(argv[2]);
        if (n <= 0) {
            printf("ERROR: n must be positive\n");
            exit(1);
        }
    }
    
    // Dispatch to appropriate benchmark
    if (strcmp(test, "cpu") == 0) {
        benchmark_cpu(n);
    } else if (strcmp(test, "syscall") == 0) {
        benchmark_syscall(n);
    } else if (strcmp(test, "fork") == 0) {
        benchmark_fork(n);
    } else if (strcmp(test, "io") == 0) {
        benchmark_io(n);
    } else if (strcmp(test, "mixed") == 0) {
        benchmark_mixed(n);
    } else {
        printf("ERROR: unknown test '%s'\n", test);
        exit(1);
    }
    
    exit(0);
}

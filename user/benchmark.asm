
user/_benchmark:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <benchmark_cpu_internal>:
// Internal helper functions (core logic without output)
// ============================================================================

// Performs CPU-intensive computation: calculates sum of squares with XOR mixing
// Returns the final sum value (prevents compiler optimization)
uint64 benchmark_cpu_internal(int n) {
   0:	1141                	addi	sp,sp,-16
   2:	e406                	sd	ra,8(sp)
   4:	e022                	sd	s0,0(sp)
   6:	0800                	addi	s0,sp,16
    uint64 sum = 0;
    for (int i = 0; i < n; i++) {
   8:	02a05263          	blez	a0,2c <benchmark_cpu_internal+0x2c>
   c:	86aa                	mv	a3,a0
   e:	4781                	li	a5,0
    uint64 sum = 0;
  10:	4501                	li	a0,0
        sum += i * i;
  12:	02f7873b          	mulw	a4,a5,a5
  16:	953a                	add	a0,a0,a4
        sum ^= (sum >> 13);  // Data dependency to prevent optimization
  18:	00d55713          	srli	a4,a0,0xd
  1c:	8d39                	xor	a0,a0,a4
    for (int i = 0; i < n; i++) {
  1e:	2785                	addiw	a5,a5,1
  20:	fef699e3          	bne	a3,a5,12 <benchmark_cpu_internal+0x12>
    }
    return sum;
}
  24:	60a2                	ld	ra,8(sp)
  26:	6402                	ld	s0,0(sp)
  28:	0141                	addi	sp,sp,16
  2a:	8082                	ret
    uint64 sum = 0;
  2c:	4501                	li	a0,0
    return sum;
  2e:	bfdd                	j	24 <benchmark_cpu_internal+0x24>

0000000000000030 <benchmark_syscall_internal>:

// Performs repeated system calls (getpid) to measure syscall overhead
void benchmark_syscall_internal(int n) {
    for (int i = 0; i < n; i++) {
  30:	02a05563          	blez	a0,5a <benchmark_syscall_internal+0x2a>
void benchmark_syscall_internal(int n) {
  34:	1101                	addi	sp,sp,-32
  36:	ec06                	sd	ra,24(sp)
  38:	e822                	sd	s0,16(sp)
  3a:	e426                	sd	s1,8(sp)
  3c:	e04a                	sd	s2,0(sp)
  3e:	1000                	addi	s0,sp,32
  40:	892a                	mv	s2,a0
    for (int i = 0; i < n; i++) {
  42:	4481                	li	s1,0
        getpid();
  44:	6ae000ef          	jal	6f2 <getpid>
    for (int i = 0; i < n; i++) {
  48:	2485                	addiw	s1,s1,1
  4a:	fe991de3          	bne	s2,s1,44 <benchmark_syscall_internal+0x14>
    }
}
  4e:	60e2                	ld	ra,24(sp)
  50:	6442                	ld	s0,16(sp)
  52:	64a2                	ld	s1,8(sp)
  54:	6902                	ld	s2,0(sp)
  56:	6105                	addi	sp,sp,32
  58:	8082                	ret
  5a:	8082                	ret

000000000000005c <benchmark_fork_internal>:

// Performs repeated fork operations to measure process creation overhead
// Returns the number of successful forks
int benchmark_fork_internal(int n) {
  5c:	7179                	addi	sp,sp,-48
  5e:	f406                	sd	ra,40(sp)
  60:	f022                	sd	s0,32(sp)
  62:	e84a                	sd	s2,16(sp)
  64:	1800                	addi	s0,sp,48
    int success = 0;
    for (int i = 0; i < n; i++) {
  66:	02a05f63          	blez	a0,a4 <benchmark_fork_internal+0x48>
  6a:	ec26                	sd	s1,24(sp)
  6c:	e44e                	sd	s3,8(sp)
  6e:	89aa                	mv	s3,a0
  70:	4481                	li	s1,0
    int success = 0;
  72:	4901                	li	s2,0
  74:	a031                	j	80 <benchmark_fork_internal+0x24>
        if (pid < 0) {
            // Fork failed, skip and continue (allows testing under resource pressure)
            continue;
        } else if (pid == 0) {
            // Child process: exit immediately without any output
            exit(0);
  76:	5fc000ef          	jal	672 <exit>
    for (int i = 0; i < n; i++) {
  7a:	2485                	addiw	s1,s1,1
  7c:	00998c63          	beq	s3,s1,94 <benchmark_fork_internal+0x38>
        int pid = fork();
  80:	5ea000ef          	jal	66a <fork>
        if (pid < 0) {
  84:	fe054be3          	bltz	a0,7a <benchmark_fork_internal+0x1e>
        } else if (pid == 0) {
  88:	d57d                	beqz	a0,76 <benchmark_fork_internal+0x1a>
        } else {
            // Parent process: wait for child and count success
            wait(0);
  8a:	4501                	li	a0,0
  8c:	5ee000ef          	jal	67a <wait>
            success++;
  90:	2905                	addiw	s2,s2,1
  92:	b7e5                	j	7a <benchmark_fork_internal+0x1e>
  94:	64e2                	ld	s1,24(sp)
  96:	69a2                	ld	s3,8(sp)
        }
    }
    return success;
}
  98:	854a                	mv	a0,s2
  9a:	70a2                	ld	ra,40(sp)
  9c:	7402                	ld	s0,32(sp)
  9e:	6942                	ld	s2,16(sp)
  a0:	6145                	addi	sp,sp,48
  a2:	8082                	ret
    int success = 0;
  a4:	4901                	li	s2,0
  a6:	bfcd                	j	98 <benchmark_fork_internal+0x3c>

00000000000000a8 <benchmark_io_internal>:

// Performs repeated file write operations to measure I/O performance
// Returns 0 on success, -1 on failure
int benchmark_io_internal(int n) {
  a8:	dc010113          	addi	sp,sp,-576
  ac:	22113c23          	sd	ra,568(sp)
  b0:	22813823          	sd	s0,560(sp)
  b4:	22913423          	sd	s1,552(sp)
  b8:	21313c23          	sd	s3,536(sp)
  bc:	0480                	addi	s0,sp,576
  be:	84aa                	mv	s1,a0
    char buf[512];
    
    // Fill buffer with cyclic alphabetic pattern
    for (int i = 0; i < 512; i++) {
  c0:	dc040693          	addi	a3,s0,-576
  c4:	4701                	li	a4,0
        buf[i] = 'A' + (i % 26);
  c6:	4ec4f5b7          	lui	a1,0x4ec4f
  ca:	c4f58593          	addi	a1,a1,-945 # 4ec4ec4f <base+0x4ec4dc3f>
  ce:	4869                	li	a6,26
    for (int i = 0; i < 512; i++) {
  d0:	20000513          	li	a0,512
        buf[i] = 'A' + (i % 26);
  d4:	02b707b3          	mul	a5,a4,a1
  d8:	978d                	srai	a5,a5,0x23
  da:	41f7561b          	sraiw	a2,a4,0x1f
  de:	9f91                	subw	a5,a5,a2
  e0:	02f807bb          	mulw	a5,a6,a5
  e4:	40f707bb          	subw	a5,a4,a5
  e8:	0417879b          	addiw	a5,a5,65
  ec:	00f68023          	sb	a5,0(a3)
    for (int i = 0; i < 512; i++) {
  f0:	2705                	addiw	a4,a4,1
  f2:	0685                	addi	a3,a3,1
  f4:	fea710e3          	bne	a4,a0,d4 <benchmark_io_internal+0x2c>
    }
    
    // Create test file
    int fd = open("benchmark_testfile", O_CREATE | O_RDWR);
  f8:	20200593          	li	a1,514
  fc:	00001517          	auipc	a0,0x1
 100:	ba450513          	addi	a0,a0,-1116 # ca0 <malloc+0xf8>
 104:	5ae000ef          	jal	6b2 <open>
 108:	89aa                	mv	s3,a0
    if (fd < 0) {
 10a:	06054263          	bltz	a0,16e <benchmark_io_internal+0xc6>
        return -1;
    }
    
    // Perform n write operations
    for (int i = 0; i < n; i++) {
 10e:	02905b63          	blez	s1,144 <benchmark_io_internal+0x9c>
 112:	23213023          	sd	s2,544(sp)
 116:	21413823          	sd	s4,528(sp)
 11a:	21513423          	sd	s5,520(sp)
 11e:	4901                	li	s2,0
        write(fd, buf, sizeof(buf));
 120:	dc040a93          	addi	s5,s0,-576
 124:	20000a13          	li	s4,512
 128:	8652                	mv	a2,s4
 12a:	85d6                	mv	a1,s5
 12c:	854e                	mv	a0,s3
 12e:	564000ef          	jal	692 <write>
    for (int i = 0; i < n; i++) {
 132:	2905                	addiw	s2,s2,1
 134:	ff249ae3          	bne	s1,s2,128 <benchmark_io_internal+0x80>
 138:	22013903          	ld	s2,544(sp)
 13c:	21013a03          	ld	s4,528(sp)
 140:	20813a83          	ld	s5,520(sp)
    }
    
    // Clean up: close and remove test file
    close(fd);
 144:	854e                	mv	a0,s3
 146:	554000ef          	jal	69a <close>
    unlink("benchmark_testfile");
 14a:	00001517          	auipc	a0,0x1
 14e:	b5650513          	addi	a0,a0,-1194 # ca0 <malloc+0xf8>
 152:	570000ef          	jal	6c2 <unlink>
    
    return 0;
 156:	4501                	li	a0,0
}
 158:	23813083          	ld	ra,568(sp)
 15c:	23013403          	ld	s0,560(sp)
 160:	22813483          	ld	s1,552(sp)
 164:	21813983          	ld	s3,536(sp)
 168:	24010113          	addi	sp,sp,576
 16c:	8082                	ret
        return -1;
 16e:	557d                	li	a0,-1
 170:	b7e5                	j	158 <benchmark_io_internal+0xb0>

0000000000000172 <benchmark_cpu>:
// ============================================================================
// Public benchmark functions (interfaces with output)
// ============================================================================

// CPU-intensive benchmark: measures computational performance
void benchmark_cpu(int n) {
 172:	1101                	addi	sp,sp,-32
 174:	ec06                	sd	ra,24(sp)
 176:	e822                	sd	s0,16(sp)
 178:	e426                	sd	s1,8(sp)
 17a:	1000                	addi	s0,sp,32
 17c:	84aa                	mv	s1,a0
    uint64 sum = benchmark_cpu_internal(n);
 17e:	e83ff0ef          	jal	0 <benchmark_cpu_internal>
 182:	862a                	mv	a2,a0
    printf("CPU: n=%d sum=%lu\n", n, sum);
 184:	85a6                	mv	a1,s1
 186:	00001517          	auipc	a0,0x1
 18a:	b3250513          	addi	a0,a0,-1230 # cb8 <malloc+0x110>
 18e:	163000ef          	jal	af0 <printf>
}
 192:	60e2                	ld	ra,24(sp)
 194:	6442                	ld	s0,16(sp)
 196:	64a2                	ld	s1,8(sp)
 198:	6105                	addi	sp,sp,32
 19a:	8082                	ret

000000000000019c <benchmark_syscall>:

// System call intensive benchmark: measures syscall overhead
void benchmark_syscall(int n) {
 19c:	1101                	addi	sp,sp,-32
 19e:	ec06                	sd	ra,24(sp)
 1a0:	e822                	sd	s0,16(sp)
 1a2:	e426                	sd	s1,8(sp)
 1a4:	1000                	addi	s0,sp,32
 1a6:	84aa                	mv	s1,a0
    benchmark_syscall_internal(n);
 1a8:	e89ff0ef          	jal	30 <benchmark_syscall_internal>
    printf("SYSCALL: n=%d\n", n);
 1ac:	85a6                	mv	a1,s1
 1ae:	00001517          	auipc	a0,0x1
 1b2:	b2250513          	addi	a0,a0,-1246 # cd0 <malloc+0x128>
 1b6:	13b000ef          	jal	af0 <printf>
}
 1ba:	60e2                	ld	ra,24(sp)
 1bc:	6442                	ld	s0,16(sp)
 1be:	64a2                	ld	s1,8(sp)
 1c0:	6105                	addi	sp,sp,32
 1c2:	8082                	ret

00000000000001c4 <benchmark_fork>:

// Process creation benchmark: measures fork/wait overhead
void benchmark_fork(int n) {
 1c4:	1101                	addi	sp,sp,-32
 1c6:	ec06                	sd	ra,24(sp)
 1c8:	e822                	sd	s0,16(sp)
 1ca:	e426                	sd	s1,8(sp)
 1cc:	1000                	addi	s0,sp,32
 1ce:	84aa                	mv	s1,a0
    int success = benchmark_fork_internal(n);
 1d0:	e8dff0ef          	jal	5c <benchmark_fork_internal>
 1d4:	862a                	mv	a2,a0
    printf("FORK: n=%d success=%d\n", n, success);
 1d6:	85a6                	mv	a1,s1
 1d8:	00001517          	auipc	a0,0x1
 1dc:	b0850513          	addi	a0,a0,-1272 # ce0 <malloc+0x138>
 1e0:	111000ef          	jal	af0 <printf>
}
 1e4:	60e2                	ld	ra,24(sp)
 1e6:	6442                	ld	s0,16(sp)
 1e8:	64a2                	ld	s1,8(sp)
 1ea:	6105                	addi	sp,sp,32
 1ec:	8082                	ret

00000000000001ee <benchmark_io>:

// I/O intensive benchmark: measures file write performance
void benchmark_io(int n) {
 1ee:	1101                	addi	sp,sp,-32
 1f0:	ec06                	sd	ra,24(sp)
 1f2:	e822                	sd	s0,16(sp)
 1f4:	e426                	sd	s1,8(sp)
 1f6:	1000                	addi	s0,sp,32
 1f8:	84aa                	mv	s1,a0
    int result = benchmark_io_internal(n);
 1fa:	eafff0ef          	jal	a8 <benchmark_io_internal>
    if (result < 0) {
 1fe:	00054e63          	bltz	a0,21a <benchmark_io+0x2c>
        printf("IO: ERROR failed_to_open\n");
        exit(1);
    }
    printf("IO: n=%d\n", n);
 202:	85a6                	mv	a1,s1
 204:	00001517          	auipc	a0,0x1
 208:	b1450513          	addi	a0,a0,-1260 # d18 <malloc+0x170>
 20c:	0e5000ef          	jal	af0 <printf>
}
 210:	60e2                	ld	ra,24(sp)
 212:	6442                	ld	s0,16(sp)
 214:	64a2                	ld	s1,8(sp)
 216:	6105                	addi	sp,sp,32
 218:	8082                	ret
        printf("IO: ERROR failed_to_open\n");
 21a:	00001517          	auipc	a0,0x1
 21e:	ade50513          	addi	a0,a0,-1314 # cf8 <malloc+0x150>
 222:	0cf000ef          	jal	af0 <printf>
        exit(1);
 226:	4505                	li	a0,1
 228:	44a000ef          	jal	672 <exit>

000000000000022c <benchmark_mixed>:

// Mixed workload benchmark: combines CPU, syscall, fork, and I/O operations
// Executes all four phases and reports aggregate results
void benchmark_mixed(int n) {
 22c:	7139                	addi	sp,sp,-64
 22e:	fc06                	sd	ra,56(sp)
 230:	f822                	sd	s0,48(sp)
 232:	f426                	sd	s1,40(sp)
 234:	f04a                	sd	s2,32(sp)
 236:	ec4e                	sd	s3,24(sp)
 238:	e852                	sd	s4,16(sp)
 23a:	e456                	sd	s5,8(sp)
 23c:	e05a                	sd	s6,0(sp)
 23e:	0080                	addi	s0,sp,64
 240:	84aa                	mv	s1,a0
    // Calculate iteration counts for each phase
    int compute_iters = n * 100;
 242:	06400a13          	li	s4,100
 246:	03450a3b          	mulw	s4,a0,s4
    int syscall_count = (n / 10) > 0 ? (n / 10) : 1;
 24a:	47a5                	li	a5,9
 24c:	08a7d363          	bge	a5,a0,2d2 <benchmark_mixed+0xa6>
 250:	666669b7          	lui	s3,0x66666
 254:	66798993          	addi	s3,s3,1639 # 66666667 <base+0x66665657>
 258:	033509b3          	mul	s3,a0,s3
 25c:	4229d993          	srai	s3,s3,0x22
 260:	41f5579b          	sraiw	a5,a0,0x1f
 264:	40f989bb          	subw	s3,s3,a5
    int fork_count = (n / 100) > 0 ? (n / 100) : 1;
 268:	06300793          	li	a5,99
    int io_count = (n / 100) > 0 ? (n / 100) : 1;
 26c:	4905                	li	s2,1
    int fork_count = (n / 100) > 0 ? (n / 100) : 1;
 26e:	00a7de63          	bge	a5,a0,28a <benchmark_mixed+0x5e>
 272:	51eb8937          	lui	s2,0x51eb8
 276:	51f90913          	addi	s2,s2,1311 # 51eb851f <base+0x51eb750f>
 27a:	03250933          	mul	s2,a0,s2
 27e:	42595913          	srai	s2,s2,0x25
 282:	41f5579b          	sraiw	a5,a0,0x1f
 286:	40f9093b          	subw	s2,s2,a5
    
    // Phase 1: Computation (reuse CPU benchmark logic)
    uint64 sum = benchmark_cpu_internal(compute_iters);
 28a:	8552                	mv	a0,s4
 28c:	d75ff0ef          	jal	0 <benchmark_cpu_internal>
 290:	8b2a                	mv	s6,a0
    
    // Phase 2: System calls (reuse syscall benchmark logic)
    benchmark_syscall_internal(syscall_count);
 292:	854e                	mv	a0,s3
 294:	d9dff0ef          	jal	30 <benchmark_syscall_internal>
    
    // Phase 3: Process creation (reuse fork benchmark logic)
    int forks_success = benchmark_fork_internal(fork_count);
 298:	854a                	mv	a0,s2
 29a:	dc3ff0ef          	jal	5c <benchmark_fork_internal>
 29e:	8aaa                	mv	s5,a0
    
    // Phase 4: I/O operations (reuse I/O benchmark logic)
    benchmark_io_internal(io_count);
 2a0:	854a                	mv	a0,s2
 2a2:	e07ff0ef          	jal	a8 <benchmark_io_internal>
    
    // Output combined results (io_count instead of io_result to avoid unused variable)
    printf("MIXED: n=%d compute=%d syscalls=%d forks=%d io=%d sum=%lu\n",
 2a6:	885a                	mv	a6,s6
 2a8:	87ca                	mv	a5,s2
 2aa:	8756                	mv	a4,s5
 2ac:	86ce                	mv	a3,s3
 2ae:	8652                	mv	a2,s4
 2b0:	85a6                	mv	a1,s1
 2b2:	00001517          	auipc	a0,0x1
 2b6:	a7650513          	addi	a0,a0,-1418 # d28 <malloc+0x180>
 2ba:	037000ef          	jal	af0 <printf>
           n, compute_iters, syscall_count, forks_success, io_count, sum);
}
 2be:	70e2                	ld	ra,56(sp)
 2c0:	7442                	ld	s0,48(sp)
 2c2:	74a2                	ld	s1,40(sp)
 2c4:	7902                	ld	s2,32(sp)
 2c6:	69e2                	ld	s3,24(sp)
 2c8:	6a42                	ld	s4,16(sp)
 2ca:	6aa2                	ld	s5,8(sp)
 2cc:	6b02                	ld	s6,0(sp)
 2ce:	6121                	addi	sp,sp,64
 2d0:	8082                	ret
    int syscall_count = (n / 10) > 0 ? (n / 10) : 1;
 2d2:	4985                	li	s3,1
    int io_count = (n / 100) > 0 ? (n / 100) : 1;
 2d4:	894e                	mv	s2,s3
 2d6:	bf55                	j	28a <benchmark_mixed+0x5e>

00000000000002d8 <main>:

// ============================================================================
// Main entry point
// ============================================================================
int main(int argc, char *argv[]) {
 2d8:	1101                	addi	sp,sp,-32
 2da:	ec06                	sd	ra,24(sp)
 2dc:	e822                	sd	s0,16(sp)
 2de:	1000                	addi	s0,sp,32
    // Check arguments
    if (argc < 2) {
 2e0:	4785                	li	a5,1
 2e2:	02a7d863          	bge	a5,a0,312 <main+0x3a>
 2e6:	e426                	sd	s1,8(sp)
 2e8:	e04a                	sd	s2,0(sp)
        printf("Usage: benchmark <test> [n]\nTests: cpu, syscall, fork, io, mixed\n");
        exit(1);
    }
    
    char *test = argv[1];
 2ea:	0085b903          	ld	s2,8(a1)
    int n = 1000;  // Default iteration count
    
    // Parse iteration count if provided
    if (argc > 2) {
 2ee:	4789                	li	a5,2
 2f0:	02a7dc63          	bge	a5,a0,328 <main+0x50>
        n = atoi(argv[2]);
 2f4:	6988                	ld	a0,16(a1)
 2f6:	252000ef          	jal	548 <atoi>
 2fa:	84aa                	mv	s1,a0
        if (n <= 0) {
 2fc:	02a04863          	bgtz	a0,32c <main+0x54>
            printf("ERROR: n must be positive\n");
 300:	00001517          	auipc	a0,0x1
 304:	ab050513          	addi	a0,a0,-1360 # db0 <malloc+0x208>
 308:	7e8000ef          	jal	af0 <printf>
            exit(1);
 30c:	4505                	li	a0,1
 30e:	364000ef          	jal	672 <exit>
 312:	e426                	sd	s1,8(sp)
 314:	e04a                	sd	s2,0(sp)
        printf("Usage: benchmark <test> [n]\nTests: cpu, syscall, fork, io, mixed\n");
 316:	00001517          	auipc	a0,0x1
 31a:	a5250513          	addi	a0,a0,-1454 # d68 <malloc+0x1c0>
 31e:	7d2000ef          	jal	af0 <printf>
        exit(1);
 322:	4505                	li	a0,1
 324:	34e000ef          	jal	672 <exit>
    int n = 1000;  // Default iteration count
 328:	3e800493          	li	s1,1000
        }
    }
    
    // Dispatch to appropriate benchmark
    if (strcmp(test, "cpu") == 0) {
 32c:	00001597          	auipc	a1,0x1
 330:	aa458593          	addi	a1,a1,-1372 # dd0 <malloc+0x228>
 334:	854a                	mv	a0,s2
 336:	0b6000ef          	jal	3ec <strcmp>
 33a:	e519                	bnez	a0,348 <main+0x70>
        benchmark_cpu(n);
 33c:	8526                	mv	a0,s1
 33e:	e35ff0ef          	jal	172 <benchmark_cpu>
    } else {
        printf("ERROR: unknown test '%s'\n", test);
        exit(1);
    }
    
    exit(0);
 342:	4501                	li	a0,0
 344:	32e000ef          	jal	672 <exit>
    } else if (strcmp(test, "syscall") == 0) {
 348:	00001597          	auipc	a1,0x1
 34c:	a9058593          	addi	a1,a1,-1392 # dd8 <malloc+0x230>
 350:	854a                	mv	a0,s2
 352:	09a000ef          	jal	3ec <strcmp>
 356:	e509                	bnez	a0,360 <main+0x88>
        benchmark_syscall(n);
 358:	8526                	mv	a0,s1
 35a:	e43ff0ef          	jal	19c <benchmark_syscall>
 35e:	b7d5                	j	342 <main+0x6a>
    } else if (strcmp(test, "fork") == 0) {
 360:	00001597          	auipc	a1,0x1
 364:	a8058593          	addi	a1,a1,-1408 # de0 <malloc+0x238>
 368:	854a                	mv	a0,s2
 36a:	082000ef          	jal	3ec <strcmp>
 36e:	e509                	bnez	a0,378 <main+0xa0>
        benchmark_fork(n);
 370:	8526                	mv	a0,s1
 372:	e53ff0ef          	jal	1c4 <benchmark_fork>
 376:	b7f1                	j	342 <main+0x6a>
    } else if (strcmp(test, "io") == 0) {
 378:	00001597          	auipc	a1,0x1
 37c:	a7058593          	addi	a1,a1,-1424 # de8 <malloc+0x240>
 380:	854a                	mv	a0,s2
 382:	06a000ef          	jal	3ec <strcmp>
 386:	e509                	bnez	a0,390 <main+0xb8>
        benchmark_io(n);
 388:	8526                	mv	a0,s1
 38a:	e65ff0ef          	jal	1ee <benchmark_io>
 38e:	bf55                	j	342 <main+0x6a>
    } else if (strcmp(test, "mixed") == 0) {
 390:	00001597          	auipc	a1,0x1
 394:	a6058593          	addi	a1,a1,-1440 # df0 <malloc+0x248>
 398:	854a                	mv	a0,s2
 39a:	052000ef          	jal	3ec <strcmp>
 39e:	e509                	bnez	a0,3a8 <main+0xd0>
        benchmark_mixed(n);
 3a0:	8526                	mv	a0,s1
 3a2:	e8bff0ef          	jal	22c <benchmark_mixed>
 3a6:	bf71                	j	342 <main+0x6a>
        printf("ERROR: unknown test '%s'\n", test);
 3a8:	85ca                	mv	a1,s2
 3aa:	00001517          	auipc	a0,0x1
 3ae:	a4e50513          	addi	a0,a0,-1458 # df8 <malloc+0x250>
 3b2:	73e000ef          	jal	af0 <printf>
        exit(1);
 3b6:	4505                	li	a0,1
 3b8:	2ba000ef          	jal	672 <exit>

00000000000003bc <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 3bc:	1141                	addi	sp,sp,-16
 3be:	e406                	sd	ra,8(sp)
 3c0:	e022                	sd	s0,0(sp)
 3c2:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 3c4:	f15ff0ef          	jal	2d8 <main>
  exit(r);
 3c8:	2aa000ef          	jal	672 <exit>

00000000000003cc <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 3cc:	1141                	addi	sp,sp,-16
 3ce:	e406                	sd	ra,8(sp)
 3d0:	e022                	sd	s0,0(sp)
 3d2:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 3d4:	87aa                	mv	a5,a0
 3d6:	0585                	addi	a1,a1,1
 3d8:	0785                	addi	a5,a5,1
 3da:	fff5c703          	lbu	a4,-1(a1)
 3de:	fee78fa3          	sb	a4,-1(a5)
 3e2:	fb75                	bnez	a4,3d6 <strcpy+0xa>
    ;
  return os;
}
 3e4:	60a2                	ld	ra,8(sp)
 3e6:	6402                	ld	s0,0(sp)
 3e8:	0141                	addi	sp,sp,16
 3ea:	8082                	ret

00000000000003ec <strcmp>:

int
strcmp(const char *p, const char *q)
{
 3ec:	1141                	addi	sp,sp,-16
 3ee:	e406                	sd	ra,8(sp)
 3f0:	e022                	sd	s0,0(sp)
 3f2:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 3f4:	00054783          	lbu	a5,0(a0)
 3f8:	cb91                	beqz	a5,40c <strcmp+0x20>
 3fa:	0005c703          	lbu	a4,0(a1)
 3fe:	00f71763          	bne	a4,a5,40c <strcmp+0x20>
    p++, q++;
 402:	0505                	addi	a0,a0,1
 404:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 406:	00054783          	lbu	a5,0(a0)
 40a:	fbe5                	bnez	a5,3fa <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 40c:	0005c503          	lbu	a0,0(a1)
}
 410:	40a7853b          	subw	a0,a5,a0
 414:	60a2                	ld	ra,8(sp)
 416:	6402                	ld	s0,0(sp)
 418:	0141                	addi	sp,sp,16
 41a:	8082                	ret

000000000000041c <strlen>:

uint
strlen(const char *s)
{
 41c:	1141                	addi	sp,sp,-16
 41e:	e406                	sd	ra,8(sp)
 420:	e022                	sd	s0,0(sp)
 422:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 424:	00054783          	lbu	a5,0(a0)
 428:	cf91                	beqz	a5,444 <strlen+0x28>
 42a:	00150793          	addi	a5,a0,1
 42e:	86be                	mv	a3,a5
 430:	0785                	addi	a5,a5,1
 432:	fff7c703          	lbu	a4,-1(a5)
 436:	ff65                	bnez	a4,42e <strlen+0x12>
 438:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 43c:	60a2                	ld	ra,8(sp)
 43e:	6402                	ld	s0,0(sp)
 440:	0141                	addi	sp,sp,16
 442:	8082                	ret
  for(n = 0; s[n]; n++)
 444:	4501                	li	a0,0
 446:	bfdd                	j	43c <strlen+0x20>

0000000000000448 <memset>:

void*
memset(void *dst, int c, uint n)
{
 448:	1141                	addi	sp,sp,-16
 44a:	e406                	sd	ra,8(sp)
 44c:	e022                	sd	s0,0(sp)
 44e:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 450:	ca19                	beqz	a2,466 <memset+0x1e>
 452:	87aa                	mv	a5,a0
 454:	1602                	slli	a2,a2,0x20
 456:	9201                	srli	a2,a2,0x20
 458:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 45c:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 460:	0785                	addi	a5,a5,1
 462:	fee79de3          	bne	a5,a4,45c <memset+0x14>
  }
  return dst;
}
 466:	60a2                	ld	ra,8(sp)
 468:	6402                	ld	s0,0(sp)
 46a:	0141                	addi	sp,sp,16
 46c:	8082                	ret

000000000000046e <strchr>:

char*
strchr(const char *s, char c)
{
 46e:	1141                	addi	sp,sp,-16
 470:	e406                	sd	ra,8(sp)
 472:	e022                	sd	s0,0(sp)
 474:	0800                	addi	s0,sp,16
  for(; *s; s++)
 476:	00054783          	lbu	a5,0(a0)
 47a:	cf81                	beqz	a5,492 <strchr+0x24>
    if(*s == c)
 47c:	00f58763          	beq	a1,a5,48a <strchr+0x1c>
  for(; *s; s++)
 480:	0505                	addi	a0,a0,1
 482:	00054783          	lbu	a5,0(a0)
 486:	fbfd                	bnez	a5,47c <strchr+0xe>
      return (char*)s;
  return 0;
 488:	4501                	li	a0,0
}
 48a:	60a2                	ld	ra,8(sp)
 48c:	6402                	ld	s0,0(sp)
 48e:	0141                	addi	sp,sp,16
 490:	8082                	ret
  return 0;
 492:	4501                	li	a0,0
 494:	bfdd                	j	48a <strchr+0x1c>

0000000000000496 <gets>:

char*
gets(char *buf, int max)
{
 496:	711d                	addi	sp,sp,-96
 498:	ec86                	sd	ra,88(sp)
 49a:	e8a2                	sd	s0,80(sp)
 49c:	e4a6                	sd	s1,72(sp)
 49e:	e0ca                	sd	s2,64(sp)
 4a0:	fc4e                	sd	s3,56(sp)
 4a2:	f852                	sd	s4,48(sp)
 4a4:	f456                	sd	s5,40(sp)
 4a6:	f05a                	sd	s6,32(sp)
 4a8:	ec5e                	sd	s7,24(sp)
 4aa:	e862                	sd	s8,16(sp)
 4ac:	1080                	addi	s0,sp,96
 4ae:	8baa                	mv	s7,a0
 4b0:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 4b2:	892a                	mv	s2,a0
 4b4:	4481                	li	s1,0
    cc = read(0, &c, 1);
 4b6:	faf40b13          	addi	s6,s0,-81
 4ba:	4a85                	li	s5,1
  for(i=0; i+1 < max; ){
 4bc:	8c26                	mv	s8,s1
 4be:	0014899b          	addiw	s3,s1,1
 4c2:	84ce                	mv	s1,s3
 4c4:	0349d463          	bge	s3,s4,4ec <gets+0x56>
    cc = read(0, &c, 1);
 4c8:	8656                	mv	a2,s5
 4ca:	85da                	mv	a1,s6
 4cc:	4501                	li	a0,0
 4ce:	1bc000ef          	jal	68a <read>
    if(cc < 1)
 4d2:	00a05d63          	blez	a0,4ec <gets+0x56>
      break;
    buf[i++] = c;
 4d6:	faf44783          	lbu	a5,-81(s0)
 4da:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 4de:	0905                	addi	s2,s2,1
 4e0:	ff678713          	addi	a4,a5,-10
 4e4:	c319                	beqz	a4,4ea <gets+0x54>
 4e6:	17cd                	addi	a5,a5,-13
 4e8:	fbf1                	bnez	a5,4bc <gets+0x26>
    buf[i++] = c;
 4ea:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 4ec:	9c5e                	add	s8,s8,s7
 4ee:	000c0023          	sb	zero,0(s8)
  return buf;
}
 4f2:	855e                	mv	a0,s7
 4f4:	60e6                	ld	ra,88(sp)
 4f6:	6446                	ld	s0,80(sp)
 4f8:	64a6                	ld	s1,72(sp)
 4fa:	6906                	ld	s2,64(sp)
 4fc:	79e2                	ld	s3,56(sp)
 4fe:	7a42                	ld	s4,48(sp)
 500:	7aa2                	ld	s5,40(sp)
 502:	7b02                	ld	s6,32(sp)
 504:	6be2                	ld	s7,24(sp)
 506:	6c42                	ld	s8,16(sp)
 508:	6125                	addi	sp,sp,96
 50a:	8082                	ret

000000000000050c <stat>:

int
stat(const char *n, struct stat *st)
{
 50c:	1101                	addi	sp,sp,-32
 50e:	ec06                	sd	ra,24(sp)
 510:	e822                	sd	s0,16(sp)
 512:	e04a                	sd	s2,0(sp)
 514:	1000                	addi	s0,sp,32
 516:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 518:	4581                	li	a1,0
 51a:	198000ef          	jal	6b2 <open>
  if(fd < 0)
 51e:	02054263          	bltz	a0,542 <stat+0x36>
 522:	e426                	sd	s1,8(sp)
 524:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 526:	85ca                	mv	a1,s2
 528:	1a2000ef          	jal	6ca <fstat>
 52c:	892a                	mv	s2,a0
  close(fd);
 52e:	8526                	mv	a0,s1
 530:	16a000ef          	jal	69a <close>
  return r;
 534:	64a2                	ld	s1,8(sp)
}
 536:	854a                	mv	a0,s2
 538:	60e2                	ld	ra,24(sp)
 53a:	6442                	ld	s0,16(sp)
 53c:	6902                	ld	s2,0(sp)
 53e:	6105                	addi	sp,sp,32
 540:	8082                	ret
    return -1;
 542:	57fd                	li	a5,-1
 544:	893e                	mv	s2,a5
 546:	bfc5                	j	536 <stat+0x2a>

0000000000000548 <atoi>:

int
atoi(const char *s)
{
 548:	1141                	addi	sp,sp,-16
 54a:	e406                	sd	ra,8(sp)
 54c:	e022                	sd	s0,0(sp)
 54e:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 550:	00054683          	lbu	a3,0(a0)
 554:	fd06879b          	addiw	a5,a3,-48
 558:	0ff7f793          	zext.b	a5,a5
 55c:	4625                	li	a2,9
 55e:	02f66963          	bltu	a2,a5,590 <atoi+0x48>
 562:	872a                	mv	a4,a0
  n = 0;
 564:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 566:	0705                	addi	a4,a4,1
 568:	0025179b          	slliw	a5,a0,0x2
 56c:	9fa9                	addw	a5,a5,a0
 56e:	0017979b          	slliw	a5,a5,0x1
 572:	9fb5                	addw	a5,a5,a3
 574:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 578:	00074683          	lbu	a3,0(a4)
 57c:	fd06879b          	addiw	a5,a3,-48
 580:	0ff7f793          	zext.b	a5,a5
 584:	fef671e3          	bgeu	a2,a5,566 <atoi+0x1e>
  return n;
}
 588:	60a2                	ld	ra,8(sp)
 58a:	6402                	ld	s0,0(sp)
 58c:	0141                	addi	sp,sp,16
 58e:	8082                	ret
  n = 0;
 590:	4501                	li	a0,0
 592:	bfdd                	j	588 <atoi+0x40>

0000000000000594 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 594:	1141                	addi	sp,sp,-16
 596:	e406                	sd	ra,8(sp)
 598:	e022                	sd	s0,0(sp)
 59a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 59c:	02b57563          	bgeu	a0,a1,5c6 <memmove+0x32>
    while(n-- > 0)
 5a0:	00c05f63          	blez	a2,5be <memmove+0x2a>
 5a4:	1602                	slli	a2,a2,0x20
 5a6:	9201                	srli	a2,a2,0x20
 5a8:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 5ac:	872a                	mv	a4,a0
      *dst++ = *src++;
 5ae:	0585                	addi	a1,a1,1
 5b0:	0705                	addi	a4,a4,1
 5b2:	fff5c683          	lbu	a3,-1(a1)
 5b6:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 5ba:	fee79ae3          	bne	a5,a4,5ae <memmove+0x1a>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 5be:	60a2                	ld	ra,8(sp)
 5c0:	6402                	ld	s0,0(sp)
 5c2:	0141                	addi	sp,sp,16
 5c4:	8082                	ret
    while(n-- > 0)
 5c6:	fec05ce3          	blez	a2,5be <memmove+0x2a>
    dst += n;
 5ca:	00c50733          	add	a4,a0,a2
    src += n;
 5ce:	95b2                	add	a1,a1,a2
 5d0:	fff6079b          	addiw	a5,a2,-1
 5d4:	1782                	slli	a5,a5,0x20
 5d6:	9381                	srli	a5,a5,0x20
 5d8:	fff7c793          	not	a5,a5
 5dc:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 5de:	15fd                	addi	a1,a1,-1
 5e0:	177d                	addi	a4,a4,-1
 5e2:	0005c683          	lbu	a3,0(a1)
 5e6:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 5ea:	fef71ae3          	bne	a4,a5,5de <memmove+0x4a>
 5ee:	bfc1                	j	5be <memmove+0x2a>

00000000000005f0 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 5f0:	1141                	addi	sp,sp,-16
 5f2:	e406                	sd	ra,8(sp)
 5f4:	e022                	sd	s0,0(sp)
 5f6:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 5f8:	c61d                	beqz	a2,626 <memcmp+0x36>
 5fa:	1602                	slli	a2,a2,0x20
 5fc:	9201                	srli	a2,a2,0x20
 5fe:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 602:	00054783          	lbu	a5,0(a0)
 606:	0005c703          	lbu	a4,0(a1)
 60a:	00e79863          	bne	a5,a4,61a <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 60e:	0505                	addi	a0,a0,1
    p2++;
 610:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 612:	fed518e3          	bne	a0,a3,602 <memcmp+0x12>
  }
  return 0;
 616:	4501                	li	a0,0
 618:	a019                	j	61e <memcmp+0x2e>
      return *p1 - *p2;
 61a:	40e7853b          	subw	a0,a5,a4
}
 61e:	60a2                	ld	ra,8(sp)
 620:	6402                	ld	s0,0(sp)
 622:	0141                	addi	sp,sp,16
 624:	8082                	ret
  return 0;
 626:	4501                	li	a0,0
 628:	bfdd                	j	61e <memcmp+0x2e>

000000000000062a <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 62a:	1141                	addi	sp,sp,-16
 62c:	e406                	sd	ra,8(sp)
 62e:	e022                	sd	s0,0(sp)
 630:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 632:	f63ff0ef          	jal	594 <memmove>
}
 636:	60a2                	ld	ra,8(sp)
 638:	6402                	ld	s0,0(sp)
 63a:	0141                	addi	sp,sp,16
 63c:	8082                	ret

000000000000063e <sbrk>:

char *
sbrk(int n) {
 63e:	1141                	addi	sp,sp,-16
 640:	e406                	sd	ra,8(sp)
 642:	e022                	sd	s0,0(sp)
 644:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 646:	4585                	li	a1,1
 648:	0b2000ef          	jal	6fa <sys_sbrk>
}
 64c:	60a2                	ld	ra,8(sp)
 64e:	6402                	ld	s0,0(sp)
 650:	0141                	addi	sp,sp,16
 652:	8082                	ret

0000000000000654 <sbrklazy>:

char *
sbrklazy(int n) {
 654:	1141                	addi	sp,sp,-16
 656:	e406                	sd	ra,8(sp)
 658:	e022                	sd	s0,0(sp)
 65a:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 65c:	4589                	li	a1,2
 65e:	09c000ef          	jal	6fa <sys_sbrk>
}
 662:	60a2                	ld	ra,8(sp)
 664:	6402                	ld	s0,0(sp)
 666:	0141                	addi	sp,sp,16
 668:	8082                	ret

000000000000066a <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 66a:	4885                	li	a7,1
 ecall
 66c:	00000073          	ecall
 ret
 670:	8082                	ret

0000000000000672 <exit>:
.global exit
exit:
 li a7, SYS_exit
 672:	4889                	li	a7,2
 ecall
 674:	00000073          	ecall
 ret
 678:	8082                	ret

000000000000067a <wait>:
.global wait
wait:
 li a7, SYS_wait
 67a:	488d                	li	a7,3
 ecall
 67c:	00000073          	ecall
 ret
 680:	8082                	ret

0000000000000682 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 682:	4891                	li	a7,4
 ecall
 684:	00000073          	ecall
 ret
 688:	8082                	ret

000000000000068a <read>:
.global read
read:
 li a7, SYS_read
 68a:	4895                	li	a7,5
 ecall
 68c:	00000073          	ecall
 ret
 690:	8082                	ret

0000000000000692 <write>:
.global write
write:
 li a7, SYS_write
 692:	48c1                	li	a7,16
 ecall
 694:	00000073          	ecall
 ret
 698:	8082                	ret

000000000000069a <close>:
.global close
close:
 li a7, SYS_close
 69a:	48d5                	li	a7,21
 ecall
 69c:	00000073          	ecall
 ret
 6a0:	8082                	ret

00000000000006a2 <kill>:
.global kill
kill:
 li a7, SYS_kill
 6a2:	4899                	li	a7,6
 ecall
 6a4:	00000073          	ecall
 ret
 6a8:	8082                	ret

00000000000006aa <exec>:
.global exec
exec:
 li a7, SYS_exec
 6aa:	489d                	li	a7,7
 ecall
 6ac:	00000073          	ecall
 ret
 6b0:	8082                	ret

00000000000006b2 <open>:
.global open
open:
 li a7, SYS_open
 6b2:	48bd                	li	a7,15
 ecall
 6b4:	00000073          	ecall
 ret
 6b8:	8082                	ret

00000000000006ba <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 6ba:	48c5                	li	a7,17
 ecall
 6bc:	00000073          	ecall
 ret
 6c0:	8082                	ret

00000000000006c2 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 6c2:	48c9                	li	a7,18
 ecall
 6c4:	00000073          	ecall
 ret
 6c8:	8082                	ret

00000000000006ca <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 6ca:	48a1                	li	a7,8
 ecall
 6cc:	00000073          	ecall
 ret
 6d0:	8082                	ret

00000000000006d2 <link>:
.global link
link:
 li a7, SYS_link
 6d2:	48cd                	li	a7,19
 ecall
 6d4:	00000073          	ecall
 ret
 6d8:	8082                	ret

00000000000006da <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 6da:	48d1                	li	a7,20
 ecall
 6dc:	00000073          	ecall
 ret
 6e0:	8082                	ret

00000000000006e2 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 6e2:	48a5                	li	a7,9
 ecall
 6e4:	00000073          	ecall
 ret
 6e8:	8082                	ret

00000000000006ea <dup>:
.global dup
dup:
 li a7, SYS_dup
 6ea:	48a9                	li	a7,10
 ecall
 6ec:	00000073          	ecall
 ret
 6f0:	8082                	ret

00000000000006f2 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 6f2:	48ad                	li	a7,11
 ecall
 6f4:	00000073          	ecall
 ret
 6f8:	8082                	ret

00000000000006fa <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 6fa:	48b1                	li	a7,12
 ecall
 6fc:	00000073          	ecall
 ret
 700:	8082                	ret

0000000000000702 <pause>:
.global pause
pause:
 li a7, SYS_pause
 702:	48b5                	li	a7,13
 ecall
 704:	00000073          	ecall
 ret
 708:	8082                	ret

000000000000070a <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 70a:	48b9                	li	a7,14
 ecall
 70c:	00000073          	ecall
 ret
 710:	8082                	ret

0000000000000712 <pmuread>:
.global pmuread
pmuread:
 li a7, SYS_pmuread
 712:	48d9                	li	a7,22
 ecall
 714:	00000073          	ecall
 ret
 718:	8082                	ret

000000000000071a <logset>:
.global logset
logset:
 li a7, SYS_logset
 71a:	48dd                	li	a7,23
 ecall
 71c:	00000073          	ecall
 ret
 720:	8082                	ret

0000000000000722 <logr>:
.global logr
logr:
 li a7, SYS_logr
 722:	48e1                	li	a7,24
 ecall
 724:	00000073          	ecall
 ret
 728:	8082                	ret

000000000000072a <yield>:
.global yield
yield:
 li a7, SYS_yield
 72a:	48e5                	li	a7,25
 ecall
 72c:	00000073          	ecall
 ret
 730:	8082                	ret

0000000000000732 <lock_init>:
.global lock_init
lock_init:
 li a7, SYS_lock_init
 732:	48e9                	li	a7,26
 ecall
 734:	00000073          	ecall
 ret
 738:	8082                	ret

000000000000073a <lock_acquire>:
.global lock_acquire
lock_acquire:
 li a7, SYS_lock_acquire
 73a:	48ed                	li	a7,27
 ecall
 73c:	00000073          	ecall
 ret
 740:	8082                	ret

0000000000000742 <lock_release>:
.global lock_release
lock_release:
 li a7, SYS_lock_release
 742:	48f1                	li	a7,28
 ecall
 744:	00000073          	ecall
 ret
 748:	8082                	ret

000000000000074a <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 74a:	1101                	addi	sp,sp,-32
 74c:	ec06                	sd	ra,24(sp)
 74e:	e822                	sd	s0,16(sp)
 750:	1000                	addi	s0,sp,32
 752:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 756:	4605                	li	a2,1
 758:	fef40593          	addi	a1,s0,-17
 75c:	f37ff0ef          	jal	692 <write>
}
 760:	60e2                	ld	ra,24(sp)
 762:	6442                	ld	s0,16(sp)
 764:	6105                	addi	sp,sp,32
 766:	8082                	ret

0000000000000768 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 768:	715d                	addi	sp,sp,-80
 76a:	e486                	sd	ra,72(sp)
 76c:	e0a2                	sd	s0,64(sp)
 76e:	f84a                	sd	s2,48(sp)
 770:	f44e                	sd	s3,40(sp)
 772:	0880                	addi	s0,sp,80
 774:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 776:	c6d1                	beqz	a3,802 <printint+0x9a>
 778:	0805d563          	bgez	a1,802 <printint+0x9a>
    neg = 1;
    x = -xx;
 77c:	40b005b3          	neg	a1,a1
    neg = 1;
 780:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 782:	fb840993          	addi	s3,s0,-72
  neg = 0;
 786:	86ce                	mv	a3,s3
  i = 0;
 788:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 78a:	00000817          	auipc	a6,0x0
 78e:	69680813          	addi	a6,a6,1686 # e20 <digits>
 792:	88ba                	mv	a7,a4
 794:	0017051b          	addiw	a0,a4,1
 798:	872a                	mv	a4,a0
 79a:	02c5f7b3          	remu	a5,a1,a2
 79e:	97c2                	add	a5,a5,a6
 7a0:	0007c783          	lbu	a5,0(a5)
 7a4:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 7a8:	87ae                	mv	a5,a1
 7aa:	02c5d5b3          	divu	a1,a1,a2
 7ae:	0685                	addi	a3,a3,1
 7b0:	fec7f1e3          	bgeu	a5,a2,792 <printint+0x2a>
  if(neg)
 7b4:	00030c63          	beqz	t1,7cc <printint+0x64>
    buf[i++] = '-';
 7b8:	fd050793          	addi	a5,a0,-48
 7bc:	00878533          	add	a0,a5,s0
 7c0:	02d00793          	li	a5,45
 7c4:	fef50423          	sb	a5,-24(a0)
 7c8:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
 7cc:	02e05563          	blez	a4,7f6 <printint+0x8e>
 7d0:	fc26                	sd	s1,56(sp)
 7d2:	377d                	addiw	a4,a4,-1
 7d4:	00e984b3          	add	s1,s3,a4
 7d8:	19fd                	addi	s3,s3,-1
 7da:	99ba                	add	s3,s3,a4
 7dc:	1702                	slli	a4,a4,0x20
 7de:	9301                	srli	a4,a4,0x20
 7e0:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 7e4:	0004c583          	lbu	a1,0(s1)
 7e8:	854a                	mv	a0,s2
 7ea:	f61ff0ef          	jal	74a <putc>
  while(--i >= 0)
 7ee:	14fd                	addi	s1,s1,-1
 7f0:	ff349ae3          	bne	s1,s3,7e4 <printint+0x7c>
 7f4:	74e2                	ld	s1,56(sp)
}
 7f6:	60a6                	ld	ra,72(sp)
 7f8:	6406                	ld	s0,64(sp)
 7fa:	7942                	ld	s2,48(sp)
 7fc:	79a2                	ld	s3,40(sp)
 7fe:	6161                	addi	sp,sp,80
 800:	8082                	ret
  neg = 0;
 802:	4301                	li	t1,0
 804:	bfbd                	j	782 <printint+0x1a>

0000000000000806 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 806:	711d                	addi	sp,sp,-96
 808:	ec86                	sd	ra,88(sp)
 80a:	e8a2                	sd	s0,80(sp)
 80c:	e4a6                	sd	s1,72(sp)
 80e:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 810:	0005c483          	lbu	s1,0(a1)
 814:	22048363          	beqz	s1,a3a <vprintf+0x234>
 818:	e0ca                	sd	s2,64(sp)
 81a:	fc4e                	sd	s3,56(sp)
 81c:	f852                	sd	s4,48(sp)
 81e:	f456                	sd	s5,40(sp)
 820:	f05a                	sd	s6,32(sp)
 822:	ec5e                	sd	s7,24(sp)
 824:	e862                	sd	s8,16(sp)
 826:	8b2a                	mv	s6,a0
 828:	8a2e                	mv	s4,a1
 82a:	8bb2                	mv	s7,a2
  state = 0;
 82c:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 82e:	4901                	li	s2,0
 830:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 832:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 836:	06400c13          	li	s8,100
 83a:	a00d                	j	85c <vprintf+0x56>
        putc(fd, c0);
 83c:	85a6                	mv	a1,s1
 83e:	855a                	mv	a0,s6
 840:	f0bff0ef          	jal	74a <putc>
 844:	a019                	j	84a <vprintf+0x44>
    } else if(state == '%'){
 846:	03598363          	beq	s3,s5,86c <vprintf+0x66>
  for(i = 0; fmt[i]; i++){
 84a:	0019079b          	addiw	a5,s2,1
 84e:	893e                	mv	s2,a5
 850:	873e                	mv	a4,a5
 852:	97d2                	add	a5,a5,s4
 854:	0007c483          	lbu	s1,0(a5)
 858:	1c048a63          	beqz	s1,a2c <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 85c:	0004879b          	sext.w	a5,s1
    if(state == 0){
 860:	fe0993e3          	bnez	s3,846 <vprintf+0x40>
      if(c0 == '%'){
 864:	fd579ce3          	bne	a5,s5,83c <vprintf+0x36>
        state = '%';
 868:	89be                	mv	s3,a5
 86a:	b7c5                	j	84a <vprintf+0x44>
      if(c0) c1 = fmt[i+1] & 0xff;
 86c:	00ea06b3          	add	a3,s4,a4
 870:	0016c603          	lbu	a2,1(a3)
      if(c1) c2 = fmt[i+2] & 0xff;
 874:	1c060863          	beqz	a2,a44 <vprintf+0x23e>
      if(c0 == 'd'){
 878:	03878763          	beq	a5,s8,8a6 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 87c:	f9478693          	addi	a3,a5,-108
 880:	0016b693          	seqz	a3,a3
 884:	f9c60593          	addi	a1,a2,-100
 888:	e99d                	bnez	a1,8be <vprintf+0xb8>
 88a:	ca95                	beqz	a3,8be <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 88c:	008b8493          	addi	s1,s7,8
 890:	4685                	li	a3,1
 892:	4629                	li	a2,10
 894:	000bb583          	ld	a1,0(s7)
 898:	855a                	mv	a0,s6
 89a:	ecfff0ef          	jal	768 <printint>
        i += 1;
 89e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 8a0:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 8a2:	4981                	li	s3,0
 8a4:	b75d                	j	84a <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 8a6:	008b8493          	addi	s1,s7,8
 8aa:	4685                	li	a3,1
 8ac:	4629                	li	a2,10
 8ae:	000ba583          	lw	a1,0(s7)
 8b2:	855a                	mv	a0,s6
 8b4:	eb5ff0ef          	jal	768 <printint>
 8b8:	8ba6                	mv	s7,s1
      state = 0;
 8ba:	4981                	li	s3,0
 8bc:	b779                	j	84a <vprintf+0x44>
      if(c1) c2 = fmt[i+2] & 0xff;
 8be:	9752                	add	a4,a4,s4
 8c0:	00274583          	lbu	a1,2(a4)
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 8c4:	f9460713          	addi	a4,a2,-108
 8c8:	00173713          	seqz	a4,a4
 8cc:	8f75                	and	a4,a4,a3
 8ce:	f9c58513          	addi	a0,a1,-100
 8d2:	18051363          	bnez	a0,a58 <vprintf+0x252>
 8d6:	18070163          	beqz	a4,a58 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 8da:	008b8493          	addi	s1,s7,8
 8de:	4685                	li	a3,1
 8e0:	4629                	li	a2,10
 8e2:	000bb583          	ld	a1,0(s7)
 8e6:	855a                	mv	a0,s6
 8e8:	e81ff0ef          	jal	768 <printint>
        i += 2;
 8ec:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 8ee:	8ba6                	mv	s7,s1
      state = 0;
 8f0:	4981                	li	s3,0
        i += 2;
 8f2:	bfa1                	j	84a <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 8f4:	008b8493          	addi	s1,s7,8
 8f8:	4681                	li	a3,0
 8fa:	4629                	li	a2,10
 8fc:	000be583          	lwu	a1,0(s7)
 900:	855a                	mv	a0,s6
 902:	e67ff0ef          	jal	768 <printint>
 906:	8ba6                	mv	s7,s1
      state = 0;
 908:	4981                	li	s3,0
 90a:	b781                	j	84a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 90c:	008b8493          	addi	s1,s7,8
 910:	4681                	li	a3,0
 912:	4629                	li	a2,10
 914:	000bb583          	ld	a1,0(s7)
 918:	855a                	mv	a0,s6
 91a:	e4fff0ef          	jal	768 <printint>
        i += 1;
 91e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 920:	8ba6                	mv	s7,s1
      state = 0;
 922:	4981                	li	s3,0
 924:	b71d                	j	84a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 926:	008b8493          	addi	s1,s7,8
 92a:	4681                	li	a3,0
 92c:	4629                	li	a2,10
 92e:	000bb583          	ld	a1,0(s7)
 932:	855a                	mv	a0,s6
 934:	e35ff0ef          	jal	768 <printint>
        i += 2;
 938:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 93a:	8ba6                	mv	s7,s1
      state = 0;
 93c:	4981                	li	s3,0
        i += 2;
 93e:	b731                	j	84a <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 940:	008b8493          	addi	s1,s7,8
 944:	4681                	li	a3,0
 946:	4641                	li	a2,16
 948:	000be583          	lwu	a1,0(s7)
 94c:	855a                	mv	a0,s6
 94e:	e1bff0ef          	jal	768 <printint>
 952:	8ba6                	mv	s7,s1
      state = 0;
 954:	4981                	li	s3,0
 956:	bdd5                	j	84a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 958:	008b8493          	addi	s1,s7,8
 95c:	4681                	li	a3,0
 95e:	4641                	li	a2,16
 960:	000bb583          	ld	a1,0(s7)
 964:	855a                	mv	a0,s6
 966:	e03ff0ef          	jal	768 <printint>
        i += 1;
 96a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 96c:	8ba6                	mv	s7,s1
      state = 0;
 96e:	4981                	li	s3,0
 970:	bde9                	j	84a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 972:	008b8493          	addi	s1,s7,8
 976:	4681                	li	a3,0
 978:	4641                	li	a2,16
 97a:	000bb583          	ld	a1,0(s7)
 97e:	855a                	mv	a0,s6
 980:	de9ff0ef          	jal	768 <printint>
        i += 2;
 984:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 986:	8ba6                	mv	s7,s1
      state = 0;
 988:	4981                	li	s3,0
        i += 2;
 98a:	b5c1                	j	84a <vprintf+0x44>
 98c:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 98e:	008b8793          	addi	a5,s7,8
 992:	8cbe                	mv	s9,a5
 994:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 998:	03000593          	li	a1,48
 99c:	855a                	mv	a0,s6
 99e:	dadff0ef          	jal	74a <putc>
  putc(fd, 'x');
 9a2:	07800593          	li	a1,120
 9a6:	855a                	mv	a0,s6
 9a8:	da3ff0ef          	jal	74a <putc>
 9ac:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 9ae:	00000b97          	auipc	s7,0x0
 9b2:	472b8b93          	addi	s7,s7,1138 # e20 <digits>
 9b6:	03c9d793          	srli	a5,s3,0x3c
 9ba:	97de                	add	a5,a5,s7
 9bc:	0007c583          	lbu	a1,0(a5)
 9c0:	855a                	mv	a0,s6
 9c2:	d89ff0ef          	jal	74a <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 9c6:	0992                	slli	s3,s3,0x4
 9c8:	34fd                	addiw	s1,s1,-1
 9ca:	f4f5                	bnez	s1,9b6 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 9cc:	8be6                	mv	s7,s9
      state = 0;
 9ce:	4981                	li	s3,0
 9d0:	6ca2                	ld	s9,8(sp)
 9d2:	bda5                	j	84a <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 9d4:	008b8493          	addi	s1,s7,8
 9d8:	000bc583          	lbu	a1,0(s7)
 9dc:	855a                	mv	a0,s6
 9de:	d6dff0ef          	jal	74a <putc>
 9e2:	8ba6                	mv	s7,s1
      state = 0;
 9e4:	4981                	li	s3,0
 9e6:	b595                	j	84a <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 9e8:	008b8993          	addi	s3,s7,8
 9ec:	000bb483          	ld	s1,0(s7)
 9f0:	cc91                	beqz	s1,a0c <vprintf+0x206>
        for(; *s; s++)
 9f2:	0004c583          	lbu	a1,0(s1)
 9f6:	c985                	beqz	a1,a26 <vprintf+0x220>
          putc(fd, *s);
 9f8:	855a                	mv	a0,s6
 9fa:	d51ff0ef          	jal	74a <putc>
        for(; *s; s++)
 9fe:	0485                	addi	s1,s1,1
 a00:	0004c583          	lbu	a1,0(s1)
 a04:	f9f5                	bnez	a1,9f8 <vprintf+0x1f2>
        if((s = va_arg(ap, char*)) == 0)
 a06:	8bce                	mv	s7,s3
      state = 0;
 a08:	4981                	li	s3,0
 a0a:	b581                	j	84a <vprintf+0x44>
          s = "(null)";
 a0c:	00000497          	auipc	s1,0x0
 a10:	40c48493          	addi	s1,s1,1036 # e18 <malloc+0x270>
        for(; *s; s++)
 a14:	02800593          	li	a1,40
 a18:	b7c5                	j	9f8 <vprintf+0x1f2>
        putc(fd, '%');
 a1a:	85be                	mv	a1,a5
 a1c:	855a                	mv	a0,s6
 a1e:	d2dff0ef          	jal	74a <putc>
      state = 0;
 a22:	4981                	li	s3,0
 a24:	b51d                	j	84a <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 a26:	8bce                	mv	s7,s3
      state = 0;
 a28:	4981                	li	s3,0
 a2a:	b505                	j	84a <vprintf+0x44>
 a2c:	6906                	ld	s2,64(sp)
 a2e:	79e2                	ld	s3,56(sp)
 a30:	7a42                	ld	s4,48(sp)
 a32:	7aa2                	ld	s5,40(sp)
 a34:	7b02                	ld	s6,32(sp)
 a36:	6be2                	ld	s7,24(sp)
 a38:	6c42                	ld	s8,16(sp)
    }
  }
}
 a3a:	60e6                	ld	ra,88(sp)
 a3c:	6446                	ld	s0,80(sp)
 a3e:	64a6                	ld	s1,72(sp)
 a40:	6125                	addi	sp,sp,96
 a42:	8082                	ret
      if(c0 == 'd'){
 a44:	06400713          	li	a4,100
 a48:	e4e78fe3          	beq	a5,a4,8a6 <vprintf+0xa0>
      } else if(c0 == 'l' && c1 == 'd'){
 a4c:	f9478693          	addi	a3,a5,-108
 a50:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 a54:	85b2                	mv	a1,a2
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 a56:	4701                	li	a4,0
      } else if(c0 == 'u'){
 a58:	07500513          	li	a0,117
 a5c:	e8a78ce3          	beq	a5,a0,8f4 <vprintf+0xee>
      } else if(c0 == 'l' && c1 == 'u'){
 a60:	f8b60513          	addi	a0,a2,-117
 a64:	e119                	bnez	a0,a6a <vprintf+0x264>
 a66:	ea0693e3          	bnez	a3,90c <vprintf+0x106>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 a6a:	f8b58513          	addi	a0,a1,-117
 a6e:	e119                	bnez	a0,a74 <vprintf+0x26e>
 a70:	ea071be3          	bnez	a4,926 <vprintf+0x120>
      } else if(c0 == 'x'){
 a74:	07800513          	li	a0,120
 a78:	eca784e3          	beq	a5,a0,940 <vprintf+0x13a>
      } else if(c0 == 'l' && c1 == 'x'){
 a7c:	f8860613          	addi	a2,a2,-120
 a80:	e219                	bnez	a2,a86 <vprintf+0x280>
 a82:	ec069be3          	bnez	a3,958 <vprintf+0x152>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 a86:	f8858593          	addi	a1,a1,-120
 a8a:	e199                	bnez	a1,a90 <vprintf+0x28a>
 a8c:	ee0713e3          	bnez	a4,972 <vprintf+0x16c>
      } else if(c0 == 'p'){
 a90:	07000713          	li	a4,112
 a94:	eee78ce3          	beq	a5,a4,98c <vprintf+0x186>
      } else if(c0 == 'c'){
 a98:	06300713          	li	a4,99
 a9c:	f2e78ce3          	beq	a5,a4,9d4 <vprintf+0x1ce>
      } else if(c0 == 's'){
 aa0:	07300713          	li	a4,115
 aa4:	f4e782e3          	beq	a5,a4,9e8 <vprintf+0x1e2>
      } else if(c0 == '%'){
 aa8:	02500713          	li	a4,37
 aac:	f6e787e3          	beq	a5,a4,a1a <vprintf+0x214>
        putc(fd, '%');
 ab0:	02500593          	li	a1,37
 ab4:	855a                	mv	a0,s6
 ab6:	c95ff0ef          	jal	74a <putc>
        putc(fd, c0);
 aba:	85a6                	mv	a1,s1
 abc:	855a                	mv	a0,s6
 abe:	c8dff0ef          	jal	74a <putc>
      state = 0;
 ac2:	4981                	li	s3,0
 ac4:	b359                	j	84a <vprintf+0x44>

0000000000000ac6 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 ac6:	715d                	addi	sp,sp,-80
 ac8:	ec06                	sd	ra,24(sp)
 aca:	e822                	sd	s0,16(sp)
 acc:	1000                	addi	s0,sp,32
 ace:	e010                	sd	a2,0(s0)
 ad0:	e414                	sd	a3,8(s0)
 ad2:	e818                	sd	a4,16(s0)
 ad4:	ec1c                	sd	a5,24(s0)
 ad6:	03043023          	sd	a6,32(s0)
 ada:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 ade:	8622                	mv	a2,s0
 ae0:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 ae4:	d23ff0ef          	jal	806 <vprintf>
}
 ae8:	60e2                	ld	ra,24(sp)
 aea:	6442                	ld	s0,16(sp)
 aec:	6161                	addi	sp,sp,80
 aee:	8082                	ret

0000000000000af0 <printf>:

void
printf(const char *fmt, ...)
{
 af0:	711d                	addi	sp,sp,-96
 af2:	ec06                	sd	ra,24(sp)
 af4:	e822                	sd	s0,16(sp)
 af6:	1000                	addi	s0,sp,32
 af8:	e40c                	sd	a1,8(s0)
 afa:	e810                	sd	a2,16(s0)
 afc:	ec14                	sd	a3,24(s0)
 afe:	f018                	sd	a4,32(s0)
 b00:	f41c                	sd	a5,40(s0)
 b02:	03043823          	sd	a6,48(s0)
 b06:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 b0a:	00840613          	addi	a2,s0,8
 b0e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 b12:	85aa                	mv	a1,a0
 b14:	4505                	li	a0,1
 b16:	cf1ff0ef          	jal	806 <vprintf>
}
 b1a:	60e2                	ld	ra,24(sp)
 b1c:	6442                	ld	s0,16(sp)
 b1e:	6125                	addi	sp,sp,96
 b20:	8082                	ret

0000000000000b22 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 b22:	1141                	addi	sp,sp,-16
 b24:	e406                	sd	ra,8(sp)
 b26:	e022                	sd	s0,0(sp)
 b28:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 b2a:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 b2e:	00000797          	auipc	a5,0x0
 b32:	4d27b783          	ld	a5,1234(a5) # 1000 <freep>
 b36:	a039                	j	b44 <free+0x22>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 b38:	6398                	ld	a4,0(a5)
 b3a:	00e7e463          	bltu	a5,a4,b42 <free+0x20>
 b3e:	00e6ea63          	bltu	a3,a4,b52 <free+0x30>
{
 b42:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 b44:	fed7fae3          	bgeu	a5,a3,b38 <free+0x16>
 b48:	6398                	ld	a4,0(a5)
 b4a:	00e6e463          	bltu	a3,a4,b52 <free+0x30>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 b4e:	fee7eae3          	bltu	a5,a4,b42 <free+0x20>
      break;
  if(bp + bp->s.size == p->s.ptr){
 b52:	ff852583          	lw	a1,-8(a0)
 b56:	6390                	ld	a2,0(a5)
 b58:	02059813          	slli	a6,a1,0x20
 b5c:	01c85713          	srli	a4,a6,0x1c
 b60:	9736                	add	a4,a4,a3
 b62:	02e60563          	beq	a2,a4,b8c <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 b66:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
 b6a:	4790                	lw	a2,8(a5)
 b6c:	02061593          	slli	a1,a2,0x20
 b70:	01c5d713          	srli	a4,a1,0x1c
 b74:	973e                	add	a4,a4,a5
 b76:	02e68263          	beq	a3,a4,b9a <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 b7a:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 b7c:	00000717          	auipc	a4,0x0
 b80:	48f73223          	sd	a5,1156(a4) # 1000 <freep>
}
 b84:	60a2                	ld	ra,8(sp)
 b86:	6402                	ld	s0,0(sp)
 b88:	0141                	addi	sp,sp,16
 b8a:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 b8c:	4618                	lw	a4,8(a2)
 b8e:	9f2d                	addw	a4,a4,a1
 b90:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 b94:	6398                	ld	a4,0(a5)
 b96:	6310                	ld	a2,0(a4)
 b98:	b7f9                	j	b66 <free+0x44>
    p->s.size += bp->s.size;
 b9a:	ff852703          	lw	a4,-8(a0)
 b9e:	9f31                	addw	a4,a4,a2
 ba0:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 ba2:	ff053683          	ld	a3,-16(a0)
 ba6:	bfd1                	j	b7a <free+0x58>

0000000000000ba8 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 ba8:	7139                	addi	sp,sp,-64
 baa:	fc06                	sd	ra,56(sp)
 bac:	f822                	sd	s0,48(sp)
 bae:	f04a                	sd	s2,32(sp)
 bb0:	ec4e                	sd	s3,24(sp)
 bb2:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 bb4:	02051993          	slli	s3,a0,0x20
 bb8:	0209d993          	srli	s3,s3,0x20
 bbc:	09bd                	addi	s3,s3,15
 bbe:	0049d993          	srli	s3,s3,0x4
 bc2:	2985                	addiw	s3,s3,1
 bc4:	894e                	mv	s2,s3
  if((prevp = freep) == 0){
 bc6:	00000517          	auipc	a0,0x0
 bca:	43a53503          	ld	a0,1082(a0) # 1000 <freep>
 bce:	c905                	beqz	a0,bfe <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 bd0:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 bd2:	4798                	lw	a4,8(a5)
 bd4:	09377663          	bgeu	a4,s3,c60 <malloc+0xb8>
 bd8:	f426                	sd	s1,40(sp)
 bda:	e852                	sd	s4,16(sp)
 bdc:	e456                	sd	s5,8(sp)
 bde:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 be0:	8a4e                	mv	s4,s3
 be2:	6705                	lui	a4,0x1
 be4:	00e9f363          	bgeu	s3,a4,bea <malloc+0x42>
 be8:	6a05                	lui	s4,0x1
 bea:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 bee:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 bf2:	00000497          	auipc	s1,0x0
 bf6:	40e48493          	addi	s1,s1,1038 # 1000 <freep>
  if(p == SBRK_ERROR)
 bfa:	5afd                	li	s5,-1
 bfc:	a83d                	j	c3a <malloc+0x92>
 bfe:	f426                	sd	s1,40(sp)
 c00:	e852                	sd	s4,16(sp)
 c02:	e456                	sd	s5,8(sp)
 c04:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 c06:	00000797          	auipc	a5,0x0
 c0a:	40a78793          	addi	a5,a5,1034 # 1010 <base>
 c0e:	00000717          	auipc	a4,0x0
 c12:	3ef73923          	sd	a5,1010(a4) # 1000 <freep>
 c16:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 c18:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 c1c:	b7d1                	j	be0 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 c1e:	6398                	ld	a4,0(a5)
 c20:	e118                	sd	a4,0(a0)
 c22:	a899                	j	c78 <malloc+0xd0>
  hp->s.size = nu;
 c24:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 c28:	0541                	addi	a0,a0,16
 c2a:	ef9ff0ef          	jal	b22 <free>
  return freep;
 c2e:	6088                	ld	a0,0(s1)
      if((p = morecore(nunits)) == 0)
 c30:	c125                	beqz	a0,c90 <malloc+0xe8>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 c32:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 c34:	4798                	lw	a4,8(a5)
 c36:	03277163          	bgeu	a4,s2,c58 <malloc+0xb0>
    if(p == freep)
 c3a:	6098                	ld	a4,0(s1)
 c3c:	853e                	mv	a0,a5
 c3e:	fef71ae3          	bne	a4,a5,c32 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 c42:	8552                	mv	a0,s4
 c44:	9fbff0ef          	jal	63e <sbrk>
  if(p == SBRK_ERROR)
 c48:	fd551ee3          	bne	a0,s5,c24 <malloc+0x7c>
        return 0;
 c4c:	4501                	li	a0,0
 c4e:	74a2                	ld	s1,40(sp)
 c50:	6a42                	ld	s4,16(sp)
 c52:	6aa2                	ld	s5,8(sp)
 c54:	6b02                	ld	s6,0(sp)
 c56:	a03d                	j	c84 <malloc+0xdc>
 c58:	74a2                	ld	s1,40(sp)
 c5a:	6a42                	ld	s4,16(sp)
 c5c:	6aa2                	ld	s5,8(sp)
 c5e:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 c60:	fae90fe3          	beq	s2,a4,c1e <malloc+0x76>
        p->s.size -= nunits;
 c64:	4137073b          	subw	a4,a4,s3
 c68:	c798                	sw	a4,8(a5)
        p += p->s.size;
 c6a:	02071693          	slli	a3,a4,0x20
 c6e:	01c6d713          	srli	a4,a3,0x1c
 c72:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 c74:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 c78:	00000717          	auipc	a4,0x0
 c7c:	38a73423          	sd	a0,904(a4) # 1000 <freep>
      return (void*)(p + 1);
 c80:	01078513          	addi	a0,a5,16
  }
}
 c84:	70e2                	ld	ra,56(sp)
 c86:	7442                	ld	s0,48(sp)
 c88:	7902                	ld	s2,32(sp)
 c8a:	69e2                	ld	s3,24(sp)
 c8c:	6121                	addi	sp,sp,64
 c8e:	8082                	ret
 c90:	74a2                	ld	s1,40(sp)
 c92:	6a42                	ld	s4,16(sp)
 c94:	6aa2                	ld	s5,8(sp)
 c96:	6b02                	ld	s6,0(sp)
 c98:	b7f5                	j	c84 <malloc+0xdc>

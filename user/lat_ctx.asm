
user/_lat_ctx:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <child_loop>:
#define ITER 20000      // measurement iterations (adjustable)
#define WARMUP 2000    // warmup iterations
#define MAXPROCS 128


void child_loop(int rd, int wr, int process_size) {
   0:	715d                	addi	sp,sp,-80
   2:	e486                	sd	ra,72(sp)
   4:	e0a2                	sd	s0,64(sp)
   6:	fc26                	sd	s1,56(sp)
   8:	f84a                	sd	s2,48(sp)
   a:	f44e                	sd	s3,40(sp)
   c:	f052                	sd	s4,32(sp)
   e:	ec56                	sd	s5,24(sp)
  10:	0880                	addi	s0,sp,80
  12:	8a2a                	mv	s4,a0
  14:	8aae                	mv	s5,a1
    int token;
    // optional memory touch:
    char *buf = 0;
  16:	4901                	li	s2,0
    if (process_size > 0) {
  18:	00c04663          	bgtz	a2,24 <child_loop+0x24>
        buf = malloc(process_size);
        if (buf) memset(buf, 0, process_size);
    }

    while (1) {
        if (read(rd, &token, sizeof(token)) != sizeof(token)) break;
  1c:	fbc40993          	addi	s3,s0,-68
  20:	4491                	li	s1,4
  22:	a01d                	j	48 <child_loop+0x48>
  24:	84b2                	mv	s1,a2
        buf = malloc(process_size);
  26:	8532                	mv	a0,a2
  28:	479000ef          	jal	ca0 <malloc>
  2c:	892a                	mv	s2,a0
        if (buf) memset(buf, 0, process_size);
  2e:	d57d                	beqz	a0,1c <child_loop+0x1c>
  30:	8626                	mv	a2,s1
  32:	4581                	li	a1,0
  34:	50c000ef          	jal	540 <memset>
  38:	b7d5                	j	1c <child_loop+0x1c>
        // simulate touching memory to model process size
        if (buf) buf[0] ^= token;
        if (write(wr, &token, sizeof(token)) != sizeof(token)) break;
  3a:	8626                	mv	a2,s1
  3c:	85ce                	mv	a1,s3
  3e:	8556                	mv	a0,s5
  40:	74a000ef          	jal	78a <write>
  44:	02951363          	bne	a0,s1,6a <child_loop+0x6a>
        if (read(rd, &token, sizeof(token)) != sizeof(token)) break;
  48:	8626                	mv	a2,s1
  4a:	85ce                	mv	a1,s3
  4c:	8552                	mv	a0,s4
  4e:	734000ef          	jal	782 <read>
  52:	00951c63          	bne	a0,s1,6a <child_loop+0x6a>
        if (buf) buf[0] ^= token;
  56:	fe0902e3          	beqz	s2,3a <child_loop+0x3a>
  5a:	fbc42703          	lw	a4,-68(s0)
  5e:	00094783          	lbu	a5,0(s2)
  62:	8fb9                	xor	a5,a5,a4
  64:	00f90023          	sb	a5,0(s2)
  68:	bfc9                	j	3a <child_loop+0x3a>
    }
    exit(0);
  6a:	4501                	li	a0,0
  6c:	6fe000ef          	jal	76a <exit>

0000000000000070 <create_pipes_and_daemons>:
}

int create_pipes_and_daemons(int procs, int process_size, int p[][2], int pids[]) {
  70:	715d                	addi	sp,sp,-80
  72:	e486                	sd	ra,72(sp)
  74:	e0a2                	sd	s0,64(sp)
  76:	f84a                	sd	s2,48(sp)
  78:	ec56                	sd	s5,24(sp)
  7a:	0880                	addi	s0,sp,80
  7c:	8aaa                	mv	s5,a0
    // create pipes
    for (int i = 0; i < procs; i++) {
  7e:	12a05863          	blez	a0,1ae <create_pipes_and_daemons+0x13e>
  82:	fc26                	sd	s1,56(sp)
  84:	f44e                	sd	s3,40(sp)
  86:	f052                	sd	s4,32(sp)
  88:	e85a                	sd	s6,16(sp)
  8a:	e45e                	sd	s7,8(sp)
  8c:	e062                	sd	s8,0(sp)
  8e:	8bae                	mv	s7,a1
  90:	8b32                	mv	s6,a2
  92:	8a36                	mv	s4,a3
  94:	84b2                	mv	s1,a2
  96:	8c32                	mv	s8,a2
  98:	4901                	li	s2,0
  9a:	a011                	j	9e <create_pipes_and_daemons+0x2e>
  9c:	894e                	mv	s2,s3
        if (pipe(p[i]) < 0) {
  9e:	8526                	mv	a0,s1
  a0:	6da000ef          	jal	77a <pipe>
  a4:	00054d63          	bltz	a0,be <create_pipes_and_daemons+0x4e>
    for (int i = 0; i < procs; i++) {
  a8:	0019099b          	addiw	s3,s2,1
  ac:	04a1                	addi	s1,s1,8
  ae:	ff3a97e3          	bne	s5,s3,9c <create_pipes_and_daemons+0x2c>
            fprintf(2, "pipe failed\n");
            return i;
        }
    }
    // fork daemons (process 1..procs-1)
    for (int i = 1; i < procs; i++) {
  b2:	4705                	li	a4,1
  b4:	0f375763          	bge	a4,s3,1a2 <create_pipes_and_daemons+0x132>
  b8:	0a11                	addi	s4,s4,4
  ba:	8aba                	mv	s5,a4
  bc:	a035                	j	e8 <create_pipes_and_daemons+0x78>
            fprintf(2, "pipe failed\n");
  be:	00001597          	auipc	a1,0x1
  c2:	ce258593          	addi	a1,a1,-798 # da0 <malloc+0x100>
  c6:	4509                	li	a0,2
  c8:	2f7000ef          	jal	bbe <fprintf>
            return i;
  cc:	74e2                	ld	s1,56(sp)
  ce:	79a2                	ld	s3,40(sp)
  d0:	7a02                	ld	s4,32(sp)
  d2:	6b42                	ld	s6,16(sp)
  d4:	6ba2                	ld	s7,8(sp)
  d6:	6c02                	ld	s8,0(sp)
        // parent will keep p[0][1] (write of first) and p[procs-1][0] (read of last)
        if (j != 0) close(p[j][1]); // close parent's write of other pipes
        if (j != procs-1) close(p[j][0]); // close parent's read of other pipes
    }
    return procs;
}
  d8:	854a                	mv	a0,s2
  da:	60a6                	ld	ra,72(sp)
  dc:	6406                	ld	s0,64(sp)
  de:	7942                	ld	s2,48(sp)
  e0:	6ae2                	ld	s5,24(sp)
  e2:	6161                	addi	sp,sp,80
  e4:	8082                	ret
  e6:	8abe                	mv	s5,a5
        int pid = fork();
  e8:	67a000ef          	jal	762 <fork>
  ec:	84aa                	mv	s1,a0
        if (pid < 0) {
  ee:	00054e63          	bltz	a0,10a <create_pipes_and_daemons+0x9a>
        if (pid == 0) {
  f2:	c91d                	beqz	a0,128 <create_pipes_and_daemons+0xb8>
            pids[i] = pid;
  f4:	00aa2023          	sw	a0,0(s4)
    for (int i = 1; i < procs; i++) {
  f8:	001a879b          	addiw	a5,s5,1
  fc:	0a11                	addi	s4,s4,4
  fe:	ff5914e3          	bne	s2,s5,e6 <create_pipes_and_daemons+0x76>
    for (int j = 1; j < procs; j++) {
 102:	008b0493          	addi	s1,s6,8
 106:	4a05                	li	s4,1
 108:	a8ad                	j	182 <create_pipes_and_daemons+0x112>
            fprintf(2, "fork failed\n");
 10a:	00001597          	auipc	a1,0x1
 10e:	cae58593          	addi	a1,a1,-850 # db8 <malloc+0x118>
 112:	4509                	li	a0,2
 114:	2ab000ef          	jal	bbe <fprintf>
            return i;
 118:	8956                	mv	s2,s5
 11a:	74e2                	ld	s1,56(sp)
 11c:	79a2                	ld	s3,40(sp)
 11e:	7a02                	ld	s4,32(sp)
 120:	6b42                	ld	s6,16(sp)
 122:	6ba2                	ld	s7,8(sp)
 124:	6c02                	ld	s8,0(sp)
 126:	bf4d                	j	d8 <create_pipes_and_daemons+0x68>
                if (j != i-1) close(p[j][0]); // keep read of previous
 128:	fffa899b          	addiw	s3,s5,-1
 12c:	a829                	j	146 <create_pipes_and_daemons+0xd6>
                if (j != i)   close(p[j][1]); // keep write of this
 12e:	004c2503          	lw	a0,4(s8)
 132:	660000ef          	jal	792 <close>
            for (int j = 0; j < procs; j++) {
 136:	0014879b          	addiw	a5,s1,1
 13a:	008c0713          	addi	a4,s8,8
 13e:	8c3a                	mv	s8,a4
 140:	00990c63          	beq	s2,s1,158 <create_pipes_and_daemons+0xe8>
 144:	84be                	mv	s1,a5
                if (j != i-1) close(p[j][0]); // keep read of previous
 146:	fe9984e3          	beq	s3,s1,12e <create_pipes_and_daemons+0xbe>
 14a:	000c2503          	lw	a0,0(s8)
 14e:	644000ef          	jal	792 <close>
                if (j != i)   close(p[j][1]); // keep write of this
 152:	fe9a82e3          	beq	s5,s1,136 <create_pipes_and_daemons+0xc6>
 156:	bfe1                	j	12e <create_pipes_and_daemons+0xbe>
            child_loop(p[i-1][0], p[i][1], process_size);
 158:	003a9713          	slli	a4,s5,0x3
 15c:	975a                	add	a4,a4,s6
 15e:	003a9793          	slli	a5,s5,0x3
 162:	17e1                	addi	a5,a5,-8
 164:	97da                	add	a5,a5,s6
 166:	865e                	mv	a2,s7
 168:	434c                	lw	a1,4(a4)
 16a:	4388                	lw	a0,0(a5)
 16c:	e95ff0ef          	jal	0 <child_loop>
        if (j != procs-1) close(p[j][0]); // close parent's read of other pipes
 170:	4088                	lw	a0,0(s1)
 172:	620000ef          	jal	792 <close>
    for (int j = 1; j < procs; j++) {
 176:	001a079b          	addiw	a5,s4,1
 17a:	04a1                	addi	s1,s1,8
 17c:	01490b63          	beq	s2,s4,192 <create_pipes_and_daemons+0x122>
 180:	8a3e                	mv	s4,a5
        if (j != 0) close(p[j][1]); // close parent's write of other pipes
 182:	fe0a07e3          	beqz	s4,170 <create_pipes_and_daemons+0x100>
 186:	40c8                	lw	a0,4(s1)
 188:	60a000ef          	jal	792 <close>
        if (j != procs-1) close(p[j][0]); // close parent's read of other pipes
 18c:	ff4905e3          	beq	s2,s4,176 <create_pipes_and_daemons+0x106>
 190:	b7c5                	j	170 <create_pipes_and_daemons+0x100>
    return procs;
 192:	894e                	mv	s2,s3
 194:	74e2                	ld	s1,56(sp)
 196:	79a2                	ld	s3,40(sp)
 198:	7a02                	ld	s4,32(sp)
 19a:	6b42                	ld	s6,16(sp)
 19c:	6ba2                	ld	s7,8(sp)
 19e:	6c02                	ld	s8,0(sp)
 1a0:	bf25                	j	d8 <create_pipes_and_daemons+0x68>
 1a2:	74e2                	ld	s1,56(sp)
 1a4:	79a2                	ld	s3,40(sp)
 1a6:	7a02                	ld	s4,32(sp)
 1a8:	6b42                	ld	s6,16(sp)
 1aa:	6ba2                	ld	s7,8(sp)
 1ac:	6c02                	ld	s8,0(sp)
 1ae:	8956                	mv	s2,s5
 1b0:	b725                	j	d8 <create_pipes_and_daemons+0x68>

00000000000001b2 <main>:

int main(int argc, char *argv[]) {
 1b2:	9a010113          	addi	sp,sp,-1632
 1b6:	64113c23          	sd	ra,1624(sp)
 1ba:	64813823          	sd	s0,1616(sp)
 1be:	66010413          	addi	s0,sp,1632
    if (argc < 2) {
 1c2:	4785                	li	a5,1
 1c4:	06a7df63          	bge	a5,a0,242 <main+0x90>
 1c8:	64913423          	sd	s1,1608(sp)
 1cc:	65213023          	sd	s2,1600(sp)
 1d0:	63313c23          	sd	s3,1592(sp)
 1d4:	84aa                	mv	s1,a0
 1d6:	892e                	mv	s2,a1
        fprintf(2, "Usage: ctxbench <procs> [process_size_bytes]\n");
        exit(1);
    }
    int procs = atoi(argv[1]);
 1d8:	6588                	ld	a0,8(a1)
 1da:	466000ef          	jal	640 <atoi>
 1de:	89aa                	mv	s3,a0
    int process_size = 0;
    if (argc >= 3) process_size = atoi(argv[2]);
 1e0:	4789                	li	a5,2
    int process_size = 0;
 1e2:	4581                	li	a1,0
    if (argc >= 3) process_size = atoi(argv[2]);
 1e4:	0897c963          	blt	a5,s1,276 <main+0xc4>

    if (procs < 1 || procs > MAXPROCS) {
 1e8:	fff9879b          	addiw	a5,s3,-1
 1ec:	07f00713          	li	a4,127
 1f0:	08f76963          	bltu	a4,a5,282 <main+0xd0>
 1f4:	63513423          	sd	s5,1576(sp)
 1f8:	9b040793          	addi	a5,s0,-1616
 1fc:	8abe                	mv	s5,a5
 1fe:	bb040713          	addi	a4,s0,-1104
        exit(1);
    }

    int p[MAXPROCS][2];
    int pids[MAXPROCS];
    for (int i = 0; i < MAXPROCS; i++) pids[i] = 0;
 202:	0007a023          	sw	zero,0(a5)
 206:	0791                	addi	a5,a5,4
 208:	fee79de3          	bne	a5,a4,202 <main+0x50>

    int got = create_pipes_and_daemons(procs, process_size, p, pids);
 20c:	9b040693          	addi	a3,s0,-1616
 210:	bb040613          	addi	a2,s0,-1104
 214:	854e                	mv	a0,s3
 216:	e5bff0ef          	jal	70 <create_pipes_and_daemons>
    if (got < procs) {
 21a:	09355a63          	bge	a0,s3,2ae <main+0xfc>
 21e:	63413823          	sd	s4,1584(sp)
 222:	63613023          	sd	s6,1568(sp)
 226:	61713c23          	sd	s7,1560(sp)
 22a:	61813823          	sd	s8,1552(sp)
        fprintf(2, "Failed to create pipes/daemons\n");
 22e:	00001597          	auipc	a1,0x1
 232:	be258593          	addi	a1,a1,-1054 # e10 <malloc+0x170>
 236:	4509                	li	a0,2
 238:	187000ef          	jal	bbe <fprintf>
        exit(1);
 23c:	4505                	li	a0,1
 23e:	52c000ef          	jal	76a <exit>
 242:	64913423          	sd	s1,1608(sp)
 246:	65213023          	sd	s2,1600(sp)
 24a:	63313c23          	sd	s3,1592(sp)
 24e:	63413823          	sd	s4,1584(sp)
 252:	63513423          	sd	s5,1576(sp)
 256:	63613023          	sd	s6,1568(sp)
 25a:	61713c23          	sd	s7,1560(sp)
 25e:	61813823          	sd	s8,1552(sp)
        fprintf(2, "Usage: ctxbench <procs> [process_size_bytes]\n");
 262:	00001597          	auipc	a1,0x1
 266:	b6658593          	addi	a1,a1,-1178 # dc8 <malloc+0x128>
 26a:	4509                	li	a0,2
 26c:	153000ef          	jal	bbe <fprintf>
        exit(1);
 270:	4505                	li	a0,1
 272:	4f8000ef          	jal	76a <exit>
    if (argc >= 3) process_size = atoi(argv[2]);
 276:	01093503          	ld	a0,16(s2)
 27a:	3c6000ef          	jal	640 <atoi>
 27e:	85aa                	mv	a1,a0
 280:	b7a5                	j	1e8 <main+0x36>
 282:	63413823          	sd	s4,1584(sp)
 286:	63513423          	sd	s5,1576(sp)
 28a:	63613023          	sd	s6,1568(sp)
 28e:	61713c23          	sd	s7,1560(sp)
 292:	61813823          	sd	s8,1552(sp)
        fprintf(2, "procs must be 1..%d\n", MAXPROCS);
 296:	08000613          	li	a2,128
 29a:	00001597          	auipc	a1,0x1
 29e:	b5e58593          	addi	a1,a1,-1186 # df8 <malloc+0x158>
 2a2:	4509                	li	a0,2
 2a4:	11b000ef          	jal	bbe <fprintf>
        exit(1);
 2a8:	4505                	li	a0,1
 2aa:	4c0000ef          	jal	76a <exit>
    }

    // Ensure token is in pipeline by doing one handshake
    int token = 1;
 2ae:	4785                	li	a5,1
 2b0:	9af42623          	sw	a5,-1620(s0)
    if (write(p[0][1], &token, sizeof(token)) != sizeof(token)) {
 2b4:	4611                	li	a2,4
 2b6:	9ac40593          	addi	a1,s0,-1620
 2ba:	bb442503          	lw	a0,-1100(s0)
 2be:	4cc000ef          	jal	78a <write>
 2c2:	4791                	li	a5,4
 2c4:	02f50463          	beq	a0,a5,2ec <main+0x13a>
 2c8:	63413823          	sd	s4,1584(sp)
 2cc:	63613023          	sd	s6,1568(sp)
 2d0:	61713c23          	sd	s7,1560(sp)
 2d4:	61813823          	sd	s8,1552(sp)
        fprintf(2, "initial write failed\n");
 2d8:	00001597          	auipc	a1,0x1
 2dc:	b5858593          	addi	a1,a1,-1192 # e30 <malloc+0x190>
 2e0:	4509                	li	a0,2
 2e2:	0dd000ef          	jal	bbe <fprintf>
        exit(1);
 2e6:	4505                	li	a0,1
 2e8:	482000ef          	jal	76a <exit>
 2ec:	63413823          	sd	s4,1584(sp)
 2f0:	63613023          	sd	s6,1568(sp)
    }
    if (read(p[procs-1][0], &token, sizeof(token)) != sizeof(token)) {
 2f4:	fff98a1b          	addiw	s4,s3,-1
 2f8:	8b52                	mv	s6,s4
 2fa:	003a1793          	slli	a5,s4,0x3
 2fe:	fd078793          	addi	a5,a5,-48
 302:	fe040713          	addi	a4,s0,-32
 306:	97ba                	add	a5,a5,a4
 308:	4611                	li	a2,4
 30a:	9ac40593          	addi	a1,s0,-1620
 30e:	c007a503          	lw	a0,-1024(a5)
 312:	470000ef          	jal	782 <read>
 316:	4791                	li	a5,4
        fprintf(2, "initial read failed\n");
        exit(1);
    }

    // warmup
    for (int i = 0; i < WARMUP; i++) {
 318:	4901                	li	s2,0
    if (read(p[procs-1][0], &token, sizeof(token)) != sizeof(token)) {
 31a:	0ef51c63          	bne	a0,a5,412 <main+0x260>
        token = i;
        if (write(p[0][1], &token, sizeof(token)) != sizeof(token)) {
 31e:	84aa                	mv	s1,a0
            fprintf(2, "warmup write failed\n");
            exit(1);
        }
        if (read(p[procs-1][0], &token, sizeof(token)) != sizeof(token)) {
 320:	003a1793          	slli	a5,s4,0x3
 324:	bb040713          	addi	a4,s0,-1104
 328:	97ba                	add	a5,a5,a4
 32a:	8a3e                	mv	s4,a5
        token = i;
 32c:	9b242623          	sw	s2,-1620(s0)
        if (write(p[0][1], &token, sizeof(token)) != sizeof(token)) {
 330:	8626                	mv	a2,s1
 332:	9ac40593          	addi	a1,s0,-1620
 336:	bb442503          	lw	a0,-1100(s0)
 33a:	450000ef          	jal	78a <write>
 33e:	0e951863          	bne	a0,s1,42e <main+0x27c>
        if (read(p[procs-1][0], &token, sizeof(token)) != sizeof(token)) {
 342:	8626                	mv	a2,s1
 344:	9ac40593          	addi	a1,s0,-1620
 348:	000a2503          	lw	a0,0(s4)
 34c:	436000ef          	jal	782 <read>
 350:	0e951d63          	bne	a0,s1,44a <main+0x298>
    for (int i = 0; i < WARMUP; i++) {
 354:	2905                	addiw	s2,s2,1
 356:	7d000793          	li	a5,2000
 35a:	fcf919e3          	bne	s2,a5,32c <main+0x17a>
 35e:	61713c23          	sd	s7,1560(sp)
 362:	61813823          	sd	s8,1552(sp)
            exit(1);
        }
    }

    // measurement
    uint64 t0 = pmuread(0);
 366:	4501                	li	a0,0
 368:	4a2000ef          	jal	80a <pmuread>
 36c:	8baa                	mv	s7,a0
    for (int i = 0; i < ITER; i++) {
 36e:	4a01                	li	s4,0
        token = i;
        if (write(p[0][1], &token, sizeof(token)) != sizeof(token)) {
 370:	9ac40913          	addi	s2,s0,-1620
            fprintf(2, "write failed\n");
            exit(1);
        }
        if (read(p[procs-1][0], &token, sizeof(token)) != sizeof(token)) {
 374:	003b1493          	slli	s1,s6,0x3
 378:	bb040793          	addi	a5,s0,-1104
 37c:	94be                	add	s1,s1,a5
    for (int i = 0; i < ITER; i++) {
 37e:	6795                	lui	a5,0x5
 380:	e2078793          	addi	a5,a5,-480 # 4e20 <base+0x3e10>
 384:	8c3e                	mv	s8,a5
        token = i;
 386:	9b442623          	sw	s4,-1620(s0)
        if (write(p[0][1], &token, sizeof(token)) != sizeof(token)) {
 38a:	4611                	li	a2,4
 38c:	85ca                	mv	a1,s2
 38e:	bb442503          	lw	a0,-1100(s0)
 392:	3f8000ef          	jal	78a <write>
 396:	4791                	li	a5,4
 398:	0cf51763          	bne	a0,a5,466 <main+0x2b4>
        if (read(p[procs-1][0], &token, sizeof(token)) != sizeof(token)) {
 39c:	4611                	li	a2,4
 39e:	85ca                	mv	a1,s2
 3a0:	4088                	lw	a0,0(s1)
 3a2:	3e0000ef          	jal	782 <read>
 3a6:	4791                	li	a5,4
 3a8:	0cf51963          	bne	a0,a5,47a <main+0x2c8>
    for (int i = 0; i < ITER; i++) {
 3ac:	001a079b          	addiw	a5,s4,1
 3b0:	8a3e                	mv	s4,a5
 3b2:	fd879ae3          	bne	a5,s8,386 <main+0x1d4>
            fprintf(2, "read failed\n");
            exit(1);
        }
    }
   uint64 t1 = pmuread(0);
 3b6:	4501                	li	a0,0
 3b8:	452000ef          	jal	80a <pmuread>

   uint64 total_cycles = t1 - t0;
 3bc:	417504b3          	sub	s1,a0,s7
    // Each iteration wrote once and read once: token made one full circle.
    // Approx token hops per iteration = procs (one hop per process)
    // Rough estimate: cycles per hop = total_cycles / (ITER * procs)
    // If you consider a "context switch" roughly 1 hop (depends on blocking semantics).

    printf("procs %d iterations %d total_cycles %ld\n", procs, ITER, total_cycles);
 3c0:	86a6                	mv	a3,s1
 3c2:	6615                	lui	a2,0x5
 3c4:	e2060613          	addi	a2,a2,-480 # 4e20 <base+0x3e10>
 3c8:	85ce                	mv	a1,s3
 3ca:	00001517          	auipc	a0,0x1
 3ce:	ac650513          	addi	a0,a0,-1338 # e90 <malloc+0x1f0>
 3d2:	017000ef          	jal	be8 <printf>
    printf("cycles per context-switch (approx): %ld\n", total_cycles / (ITER * procs));
 3d6:	6595                	lui	a1,0x5
 3d8:	e205859b          	addiw	a1,a1,-480 # 4e20 <base+0x3e10>
 3dc:	02b985bb          	mulw	a1,s3,a1
 3e0:	02b4d5b3          	divu	a1,s1,a1
 3e4:	00001517          	auipc	a0,0x1
 3e8:	adc50513          	addi	a0,a0,-1316 # ec0 <malloc+0x220>
 3ec:	7fc000ef          	jal	be8 <printf>

    // cleanup: close and kill children
    // Close parent's ends
    close(p[0][1]);
 3f0:	bb442503          	lw	a0,-1100(s0)
 3f4:	39e000ef          	jal	792 <close>
    close(p[procs-1][0]);
 3f8:	003b1793          	slli	a5,s6,0x3
 3fc:	fd078793          	addi	a5,a5,-48
 400:	fe040713          	addi	a4,s0,-32
 404:	97ba                	add	a5,a5,a4
 406:	c007a503          	lw	a0,-1024(a5)
 40a:	388000ef          	jal	792 <close>
    for (int i = 1; i < procs; i++) {
 40e:	4485                	li	s1,1
 410:	a059                	j	496 <main+0x2e4>
 412:	61713c23          	sd	s7,1560(sp)
 416:	61813823          	sd	s8,1552(sp)
        fprintf(2, "initial read failed\n");
 41a:	00001597          	auipc	a1,0x1
 41e:	a2e58593          	addi	a1,a1,-1490 # e48 <malloc+0x1a8>
 422:	4509                	li	a0,2
 424:	79a000ef          	jal	bbe <fprintf>
        exit(1);
 428:	4505                	li	a0,1
 42a:	340000ef          	jal	76a <exit>
 42e:	61713c23          	sd	s7,1560(sp)
 432:	61813823          	sd	s8,1552(sp)
            fprintf(2, "warmup write failed\n");
 436:	00001597          	auipc	a1,0x1
 43a:	a2a58593          	addi	a1,a1,-1494 # e60 <malloc+0x1c0>
 43e:	4509                	li	a0,2
 440:	77e000ef          	jal	bbe <fprintf>
            exit(1);
 444:	4505                	li	a0,1
 446:	324000ef          	jal	76a <exit>
 44a:	61713c23          	sd	s7,1560(sp)
 44e:	61813823          	sd	s8,1552(sp)
            fprintf(2, "warmup read failed\n");
 452:	00001597          	auipc	a1,0x1
 456:	a2658593          	addi	a1,a1,-1498 # e78 <malloc+0x1d8>
 45a:	4509                	li	a0,2
 45c:	762000ef          	jal	bbe <fprintf>
            exit(1);
 460:	4505                	li	a0,1
 462:	308000ef          	jal	76a <exit>
            fprintf(2, "write failed\n");
 466:	00001597          	auipc	a1,0x1
 46a:	9d258593          	addi	a1,a1,-1582 # e38 <malloc+0x198>
 46e:	4509                	li	a0,2
 470:	74e000ef          	jal	bbe <fprintf>
            exit(1);
 474:	4505                	li	a0,1
 476:	2f4000ef          	jal	76a <exit>
            fprintf(2, "read failed\n");
 47a:	00001597          	auipc	a1,0x1
 47e:	9d658593          	addi	a1,a1,-1578 # e50 <malloc+0x1b0>
 482:	4509                	li	a0,2
 484:	73a000ef          	jal	bbe <fprintf>
            exit(1);
 488:	4505                	li	a0,1
 48a:	2e0000ef          	jal	76a <exit>
    for (int i = 1; i < procs; i++) {
 48e:	2485                	addiw	s1,s1,1
 490:	004a8793          	addi	a5,s5,4
 494:	8abe                	mv	s5,a5
 496:	0134dc63          	bge	s1,s3,4ae <main+0x2fc>
        if (pids[i] > 0) {
 49a:	004aa503          	lw	a0,4(s5)
 49e:	fea058e3          	blez	a0,48e <main+0x2dc>
            kill(pids[i]); // xv6 kill takes pid only
 4a2:	2f8000ef          	jal	79a <kill>
            wait(0); // collect each
 4a6:	4501                	li	a0,0
 4a8:	2ca000ef          	jal	772 <wait>
 4ac:	b7cd                	j	48e <main+0x2dc>
        }
    }
    exit(0);
 4ae:	4501                	li	a0,0
 4b0:	2ba000ef          	jal	76a <exit>

00000000000004b4 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 4b4:	1141                	addi	sp,sp,-16
 4b6:	e406                	sd	ra,8(sp)
 4b8:	e022                	sd	s0,0(sp)
 4ba:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 4bc:	cf7ff0ef          	jal	1b2 <main>
  exit(r);
 4c0:	2aa000ef          	jal	76a <exit>

00000000000004c4 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 4c4:	1141                	addi	sp,sp,-16
 4c6:	e406                	sd	ra,8(sp)
 4c8:	e022                	sd	s0,0(sp)
 4ca:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 4cc:	87aa                	mv	a5,a0
 4ce:	0585                	addi	a1,a1,1
 4d0:	0785                	addi	a5,a5,1
 4d2:	fff5c703          	lbu	a4,-1(a1)
 4d6:	fee78fa3          	sb	a4,-1(a5)
 4da:	fb75                	bnez	a4,4ce <strcpy+0xa>
    ;
  return os;
}
 4dc:	60a2                	ld	ra,8(sp)
 4de:	6402                	ld	s0,0(sp)
 4e0:	0141                	addi	sp,sp,16
 4e2:	8082                	ret

00000000000004e4 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 4e4:	1141                	addi	sp,sp,-16
 4e6:	e406                	sd	ra,8(sp)
 4e8:	e022                	sd	s0,0(sp)
 4ea:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 4ec:	00054783          	lbu	a5,0(a0)
 4f0:	cb91                	beqz	a5,504 <strcmp+0x20>
 4f2:	0005c703          	lbu	a4,0(a1)
 4f6:	00f71763          	bne	a4,a5,504 <strcmp+0x20>
    p++, q++;
 4fa:	0505                	addi	a0,a0,1
 4fc:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 4fe:	00054783          	lbu	a5,0(a0)
 502:	fbe5                	bnez	a5,4f2 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 504:	0005c503          	lbu	a0,0(a1)
}
 508:	40a7853b          	subw	a0,a5,a0
 50c:	60a2                	ld	ra,8(sp)
 50e:	6402                	ld	s0,0(sp)
 510:	0141                	addi	sp,sp,16
 512:	8082                	ret

0000000000000514 <strlen>:

uint
strlen(const char *s)
{
 514:	1141                	addi	sp,sp,-16
 516:	e406                	sd	ra,8(sp)
 518:	e022                	sd	s0,0(sp)
 51a:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 51c:	00054783          	lbu	a5,0(a0)
 520:	cf91                	beqz	a5,53c <strlen+0x28>
 522:	00150793          	addi	a5,a0,1
 526:	86be                	mv	a3,a5
 528:	0785                	addi	a5,a5,1
 52a:	fff7c703          	lbu	a4,-1(a5)
 52e:	ff65                	bnez	a4,526 <strlen+0x12>
 530:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 534:	60a2                	ld	ra,8(sp)
 536:	6402                	ld	s0,0(sp)
 538:	0141                	addi	sp,sp,16
 53a:	8082                	ret
  for(n = 0; s[n]; n++)
 53c:	4501                	li	a0,0
 53e:	bfdd                	j	534 <strlen+0x20>

0000000000000540 <memset>:

void*
memset(void *dst, int c, uint n)
{
 540:	1141                	addi	sp,sp,-16
 542:	e406                	sd	ra,8(sp)
 544:	e022                	sd	s0,0(sp)
 546:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 548:	ca19                	beqz	a2,55e <memset+0x1e>
 54a:	87aa                	mv	a5,a0
 54c:	1602                	slli	a2,a2,0x20
 54e:	9201                	srli	a2,a2,0x20
 550:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 554:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 558:	0785                	addi	a5,a5,1
 55a:	fee79de3          	bne	a5,a4,554 <memset+0x14>
  }
  return dst;
}
 55e:	60a2                	ld	ra,8(sp)
 560:	6402                	ld	s0,0(sp)
 562:	0141                	addi	sp,sp,16
 564:	8082                	ret

0000000000000566 <strchr>:

char*
strchr(const char *s, char c)
{
 566:	1141                	addi	sp,sp,-16
 568:	e406                	sd	ra,8(sp)
 56a:	e022                	sd	s0,0(sp)
 56c:	0800                	addi	s0,sp,16
  for(; *s; s++)
 56e:	00054783          	lbu	a5,0(a0)
 572:	cf81                	beqz	a5,58a <strchr+0x24>
    if(*s == c)
 574:	00f58763          	beq	a1,a5,582 <strchr+0x1c>
  for(; *s; s++)
 578:	0505                	addi	a0,a0,1
 57a:	00054783          	lbu	a5,0(a0)
 57e:	fbfd                	bnez	a5,574 <strchr+0xe>
      return (char*)s;
  return 0;
 580:	4501                	li	a0,0
}
 582:	60a2                	ld	ra,8(sp)
 584:	6402                	ld	s0,0(sp)
 586:	0141                	addi	sp,sp,16
 588:	8082                	ret
  return 0;
 58a:	4501                	li	a0,0
 58c:	bfdd                	j	582 <strchr+0x1c>

000000000000058e <gets>:

char*
gets(char *buf, int max)
{
 58e:	711d                	addi	sp,sp,-96
 590:	ec86                	sd	ra,88(sp)
 592:	e8a2                	sd	s0,80(sp)
 594:	e4a6                	sd	s1,72(sp)
 596:	e0ca                	sd	s2,64(sp)
 598:	fc4e                	sd	s3,56(sp)
 59a:	f852                	sd	s4,48(sp)
 59c:	f456                	sd	s5,40(sp)
 59e:	f05a                	sd	s6,32(sp)
 5a0:	ec5e                	sd	s7,24(sp)
 5a2:	e862                	sd	s8,16(sp)
 5a4:	1080                	addi	s0,sp,96
 5a6:	8baa                	mv	s7,a0
 5a8:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 5aa:	892a                	mv	s2,a0
 5ac:	4481                	li	s1,0
    cc = read(0, &c, 1);
 5ae:	faf40b13          	addi	s6,s0,-81
 5b2:	4a85                	li	s5,1
  for(i=0; i+1 < max; ){
 5b4:	8c26                	mv	s8,s1
 5b6:	0014899b          	addiw	s3,s1,1
 5ba:	84ce                	mv	s1,s3
 5bc:	0349d463          	bge	s3,s4,5e4 <gets+0x56>
    cc = read(0, &c, 1);
 5c0:	8656                	mv	a2,s5
 5c2:	85da                	mv	a1,s6
 5c4:	4501                	li	a0,0
 5c6:	1bc000ef          	jal	782 <read>
    if(cc < 1)
 5ca:	00a05d63          	blez	a0,5e4 <gets+0x56>
      break;
    buf[i++] = c;
 5ce:	faf44783          	lbu	a5,-81(s0)
 5d2:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 5d6:	0905                	addi	s2,s2,1
 5d8:	ff678713          	addi	a4,a5,-10
 5dc:	c319                	beqz	a4,5e2 <gets+0x54>
 5de:	17cd                	addi	a5,a5,-13
 5e0:	fbf1                	bnez	a5,5b4 <gets+0x26>
    buf[i++] = c;
 5e2:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 5e4:	9c5e                	add	s8,s8,s7
 5e6:	000c0023          	sb	zero,0(s8)
  return buf;
}
 5ea:	855e                	mv	a0,s7
 5ec:	60e6                	ld	ra,88(sp)
 5ee:	6446                	ld	s0,80(sp)
 5f0:	64a6                	ld	s1,72(sp)
 5f2:	6906                	ld	s2,64(sp)
 5f4:	79e2                	ld	s3,56(sp)
 5f6:	7a42                	ld	s4,48(sp)
 5f8:	7aa2                	ld	s5,40(sp)
 5fa:	7b02                	ld	s6,32(sp)
 5fc:	6be2                	ld	s7,24(sp)
 5fe:	6c42                	ld	s8,16(sp)
 600:	6125                	addi	sp,sp,96
 602:	8082                	ret

0000000000000604 <stat>:

int
stat(const char *n, struct stat *st)
{
 604:	1101                	addi	sp,sp,-32
 606:	ec06                	sd	ra,24(sp)
 608:	e822                	sd	s0,16(sp)
 60a:	e04a                	sd	s2,0(sp)
 60c:	1000                	addi	s0,sp,32
 60e:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 610:	4581                	li	a1,0
 612:	198000ef          	jal	7aa <open>
  if(fd < 0)
 616:	02054263          	bltz	a0,63a <stat+0x36>
 61a:	e426                	sd	s1,8(sp)
 61c:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 61e:	85ca                	mv	a1,s2
 620:	1a2000ef          	jal	7c2 <fstat>
 624:	892a                	mv	s2,a0
  close(fd);
 626:	8526                	mv	a0,s1
 628:	16a000ef          	jal	792 <close>
  return r;
 62c:	64a2                	ld	s1,8(sp)
}
 62e:	854a                	mv	a0,s2
 630:	60e2                	ld	ra,24(sp)
 632:	6442                	ld	s0,16(sp)
 634:	6902                	ld	s2,0(sp)
 636:	6105                	addi	sp,sp,32
 638:	8082                	ret
    return -1;
 63a:	57fd                	li	a5,-1
 63c:	893e                	mv	s2,a5
 63e:	bfc5                	j	62e <stat+0x2a>

0000000000000640 <atoi>:

int
atoi(const char *s)
{
 640:	1141                	addi	sp,sp,-16
 642:	e406                	sd	ra,8(sp)
 644:	e022                	sd	s0,0(sp)
 646:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 648:	00054683          	lbu	a3,0(a0)
 64c:	fd06879b          	addiw	a5,a3,-48
 650:	0ff7f793          	zext.b	a5,a5
 654:	4625                	li	a2,9
 656:	02f66963          	bltu	a2,a5,688 <atoi+0x48>
 65a:	872a                	mv	a4,a0
  n = 0;
 65c:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 65e:	0705                	addi	a4,a4,1
 660:	0025179b          	slliw	a5,a0,0x2
 664:	9fa9                	addw	a5,a5,a0
 666:	0017979b          	slliw	a5,a5,0x1
 66a:	9fb5                	addw	a5,a5,a3
 66c:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 670:	00074683          	lbu	a3,0(a4)
 674:	fd06879b          	addiw	a5,a3,-48
 678:	0ff7f793          	zext.b	a5,a5
 67c:	fef671e3          	bgeu	a2,a5,65e <atoi+0x1e>
  return n;
}
 680:	60a2                	ld	ra,8(sp)
 682:	6402                	ld	s0,0(sp)
 684:	0141                	addi	sp,sp,16
 686:	8082                	ret
  n = 0;
 688:	4501                	li	a0,0
 68a:	bfdd                	j	680 <atoi+0x40>

000000000000068c <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 68c:	1141                	addi	sp,sp,-16
 68e:	e406                	sd	ra,8(sp)
 690:	e022                	sd	s0,0(sp)
 692:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 694:	02b57563          	bgeu	a0,a1,6be <memmove+0x32>
    while(n-- > 0)
 698:	00c05f63          	blez	a2,6b6 <memmove+0x2a>
 69c:	1602                	slli	a2,a2,0x20
 69e:	9201                	srli	a2,a2,0x20
 6a0:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 6a4:	872a                	mv	a4,a0
      *dst++ = *src++;
 6a6:	0585                	addi	a1,a1,1
 6a8:	0705                	addi	a4,a4,1
 6aa:	fff5c683          	lbu	a3,-1(a1)
 6ae:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 6b2:	fee79ae3          	bne	a5,a4,6a6 <memmove+0x1a>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 6b6:	60a2                	ld	ra,8(sp)
 6b8:	6402                	ld	s0,0(sp)
 6ba:	0141                	addi	sp,sp,16
 6bc:	8082                	ret
    while(n-- > 0)
 6be:	fec05ce3          	blez	a2,6b6 <memmove+0x2a>
    dst += n;
 6c2:	00c50733          	add	a4,a0,a2
    src += n;
 6c6:	95b2                	add	a1,a1,a2
 6c8:	fff6079b          	addiw	a5,a2,-1
 6cc:	1782                	slli	a5,a5,0x20
 6ce:	9381                	srli	a5,a5,0x20
 6d0:	fff7c793          	not	a5,a5
 6d4:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 6d6:	15fd                	addi	a1,a1,-1
 6d8:	177d                	addi	a4,a4,-1
 6da:	0005c683          	lbu	a3,0(a1)
 6de:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 6e2:	fef71ae3          	bne	a4,a5,6d6 <memmove+0x4a>
 6e6:	bfc1                	j	6b6 <memmove+0x2a>

00000000000006e8 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 6e8:	1141                	addi	sp,sp,-16
 6ea:	e406                	sd	ra,8(sp)
 6ec:	e022                	sd	s0,0(sp)
 6ee:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 6f0:	c61d                	beqz	a2,71e <memcmp+0x36>
 6f2:	1602                	slli	a2,a2,0x20
 6f4:	9201                	srli	a2,a2,0x20
 6f6:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 6fa:	00054783          	lbu	a5,0(a0)
 6fe:	0005c703          	lbu	a4,0(a1)
 702:	00e79863          	bne	a5,a4,712 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 706:	0505                	addi	a0,a0,1
    p2++;
 708:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 70a:	fed518e3          	bne	a0,a3,6fa <memcmp+0x12>
  }
  return 0;
 70e:	4501                	li	a0,0
 710:	a019                	j	716 <memcmp+0x2e>
      return *p1 - *p2;
 712:	40e7853b          	subw	a0,a5,a4
}
 716:	60a2                	ld	ra,8(sp)
 718:	6402                	ld	s0,0(sp)
 71a:	0141                	addi	sp,sp,16
 71c:	8082                	ret
  return 0;
 71e:	4501                	li	a0,0
 720:	bfdd                	j	716 <memcmp+0x2e>

0000000000000722 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 722:	1141                	addi	sp,sp,-16
 724:	e406                	sd	ra,8(sp)
 726:	e022                	sd	s0,0(sp)
 728:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 72a:	f63ff0ef          	jal	68c <memmove>
}
 72e:	60a2                	ld	ra,8(sp)
 730:	6402                	ld	s0,0(sp)
 732:	0141                	addi	sp,sp,16
 734:	8082                	ret

0000000000000736 <sbrk>:

char *
sbrk(int n) {
 736:	1141                	addi	sp,sp,-16
 738:	e406                	sd	ra,8(sp)
 73a:	e022                	sd	s0,0(sp)
 73c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 73e:	4585                	li	a1,1
 740:	0b2000ef          	jal	7f2 <sys_sbrk>
}
 744:	60a2                	ld	ra,8(sp)
 746:	6402                	ld	s0,0(sp)
 748:	0141                	addi	sp,sp,16
 74a:	8082                	ret

000000000000074c <sbrklazy>:

char *
sbrklazy(int n) {
 74c:	1141                	addi	sp,sp,-16
 74e:	e406                	sd	ra,8(sp)
 750:	e022                	sd	s0,0(sp)
 752:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 754:	4589                	li	a1,2
 756:	09c000ef          	jal	7f2 <sys_sbrk>
}
 75a:	60a2                	ld	ra,8(sp)
 75c:	6402                	ld	s0,0(sp)
 75e:	0141                	addi	sp,sp,16
 760:	8082                	ret

0000000000000762 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 762:	4885                	li	a7,1
 ecall
 764:	00000073          	ecall
 ret
 768:	8082                	ret

000000000000076a <exit>:
.global exit
exit:
 li a7, SYS_exit
 76a:	4889                	li	a7,2
 ecall
 76c:	00000073          	ecall
 ret
 770:	8082                	ret

0000000000000772 <wait>:
.global wait
wait:
 li a7, SYS_wait
 772:	488d                	li	a7,3
 ecall
 774:	00000073          	ecall
 ret
 778:	8082                	ret

000000000000077a <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 77a:	4891                	li	a7,4
 ecall
 77c:	00000073          	ecall
 ret
 780:	8082                	ret

0000000000000782 <read>:
.global read
read:
 li a7, SYS_read
 782:	4895                	li	a7,5
 ecall
 784:	00000073          	ecall
 ret
 788:	8082                	ret

000000000000078a <write>:
.global write
write:
 li a7, SYS_write
 78a:	48c1                	li	a7,16
 ecall
 78c:	00000073          	ecall
 ret
 790:	8082                	ret

0000000000000792 <close>:
.global close
close:
 li a7, SYS_close
 792:	48d5                	li	a7,21
 ecall
 794:	00000073          	ecall
 ret
 798:	8082                	ret

000000000000079a <kill>:
.global kill
kill:
 li a7, SYS_kill
 79a:	4899                	li	a7,6
 ecall
 79c:	00000073          	ecall
 ret
 7a0:	8082                	ret

00000000000007a2 <exec>:
.global exec
exec:
 li a7, SYS_exec
 7a2:	489d                	li	a7,7
 ecall
 7a4:	00000073          	ecall
 ret
 7a8:	8082                	ret

00000000000007aa <open>:
.global open
open:
 li a7, SYS_open
 7aa:	48bd                	li	a7,15
 ecall
 7ac:	00000073          	ecall
 ret
 7b0:	8082                	ret

00000000000007b2 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 7b2:	48c5                	li	a7,17
 ecall
 7b4:	00000073          	ecall
 ret
 7b8:	8082                	ret

00000000000007ba <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 7ba:	48c9                	li	a7,18
 ecall
 7bc:	00000073          	ecall
 ret
 7c0:	8082                	ret

00000000000007c2 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 7c2:	48a1                	li	a7,8
 ecall
 7c4:	00000073          	ecall
 ret
 7c8:	8082                	ret

00000000000007ca <link>:
.global link
link:
 li a7, SYS_link
 7ca:	48cd                	li	a7,19
 ecall
 7cc:	00000073          	ecall
 ret
 7d0:	8082                	ret

00000000000007d2 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 7d2:	48d1                	li	a7,20
 ecall
 7d4:	00000073          	ecall
 ret
 7d8:	8082                	ret

00000000000007da <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 7da:	48a5                	li	a7,9
 ecall
 7dc:	00000073          	ecall
 ret
 7e0:	8082                	ret

00000000000007e2 <dup>:
.global dup
dup:
 li a7, SYS_dup
 7e2:	48a9                	li	a7,10
 ecall
 7e4:	00000073          	ecall
 ret
 7e8:	8082                	ret

00000000000007ea <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 7ea:	48ad                	li	a7,11
 ecall
 7ec:	00000073          	ecall
 ret
 7f0:	8082                	ret

00000000000007f2 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 7f2:	48b1                	li	a7,12
 ecall
 7f4:	00000073          	ecall
 ret
 7f8:	8082                	ret

00000000000007fa <pause>:
.global pause
pause:
 li a7, SYS_pause
 7fa:	48b5                	li	a7,13
 ecall
 7fc:	00000073          	ecall
 ret
 800:	8082                	ret

0000000000000802 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 802:	48b9                	li	a7,14
 ecall
 804:	00000073          	ecall
 ret
 808:	8082                	ret

000000000000080a <pmuread>:
.global pmuread
pmuread:
 li a7, SYS_pmuread
 80a:	48d9                	li	a7,22
 ecall
 80c:	00000073          	ecall
 ret
 810:	8082                	ret

0000000000000812 <logset>:
.global logset
logset:
 li a7, SYS_logset
 812:	48dd                	li	a7,23
 ecall
 814:	00000073          	ecall
 ret
 818:	8082                	ret

000000000000081a <logr>:
.global logr
logr:
 li a7, SYS_logr
 81a:	48e1                	li	a7,24
 ecall
 81c:	00000073          	ecall
 ret
 820:	8082                	ret

0000000000000822 <yield>:
.global yield
yield:
 li a7, SYS_yield
 822:	48e5                	li	a7,25
 ecall
 824:	00000073          	ecall
 ret
 828:	8082                	ret

000000000000082a <lock_init>:
.global lock_init
lock_init:
 li a7, SYS_lock_init
 82a:	48e9                	li	a7,26
 ecall
 82c:	00000073          	ecall
 ret
 830:	8082                	ret

0000000000000832 <lock_acquire>:
.global lock_acquire
lock_acquire:
 li a7, SYS_lock_acquire
 832:	48ed                	li	a7,27
 ecall
 834:	00000073          	ecall
 ret
 838:	8082                	ret

000000000000083a <lock_release>:
.global lock_release
lock_release:
 li a7, SYS_lock_release
 83a:	48f1                	li	a7,28
 ecall
 83c:	00000073          	ecall
 ret
 840:	8082                	ret

0000000000000842 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 842:	1101                	addi	sp,sp,-32
 844:	ec06                	sd	ra,24(sp)
 846:	e822                	sd	s0,16(sp)
 848:	1000                	addi	s0,sp,32
 84a:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 84e:	4605                	li	a2,1
 850:	fef40593          	addi	a1,s0,-17
 854:	f37ff0ef          	jal	78a <write>
}
 858:	60e2                	ld	ra,24(sp)
 85a:	6442                	ld	s0,16(sp)
 85c:	6105                	addi	sp,sp,32
 85e:	8082                	ret

0000000000000860 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 860:	715d                	addi	sp,sp,-80
 862:	e486                	sd	ra,72(sp)
 864:	e0a2                	sd	s0,64(sp)
 866:	f84a                	sd	s2,48(sp)
 868:	f44e                	sd	s3,40(sp)
 86a:	0880                	addi	s0,sp,80
 86c:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 86e:	c6d1                	beqz	a3,8fa <printint+0x9a>
 870:	0805d563          	bgez	a1,8fa <printint+0x9a>
    neg = 1;
    x = -xx;
 874:	40b005b3          	neg	a1,a1
    neg = 1;
 878:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 87a:	fb840993          	addi	s3,s0,-72
  neg = 0;
 87e:	86ce                	mv	a3,s3
  i = 0;
 880:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 882:	00000817          	auipc	a6,0x0
 886:	67680813          	addi	a6,a6,1654 # ef8 <digits>
 88a:	88ba                	mv	a7,a4
 88c:	0017051b          	addiw	a0,a4,1
 890:	872a                	mv	a4,a0
 892:	02c5f7b3          	remu	a5,a1,a2
 896:	97c2                	add	a5,a5,a6
 898:	0007c783          	lbu	a5,0(a5)
 89c:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 8a0:	87ae                	mv	a5,a1
 8a2:	02c5d5b3          	divu	a1,a1,a2
 8a6:	0685                	addi	a3,a3,1
 8a8:	fec7f1e3          	bgeu	a5,a2,88a <printint+0x2a>
  if(neg)
 8ac:	00030c63          	beqz	t1,8c4 <printint+0x64>
    buf[i++] = '-';
 8b0:	fd050793          	addi	a5,a0,-48
 8b4:	00878533          	add	a0,a5,s0
 8b8:	02d00793          	li	a5,45
 8bc:	fef50423          	sb	a5,-24(a0)
 8c0:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
 8c4:	02e05563          	blez	a4,8ee <printint+0x8e>
 8c8:	fc26                	sd	s1,56(sp)
 8ca:	377d                	addiw	a4,a4,-1
 8cc:	00e984b3          	add	s1,s3,a4
 8d0:	19fd                	addi	s3,s3,-1
 8d2:	99ba                	add	s3,s3,a4
 8d4:	1702                	slli	a4,a4,0x20
 8d6:	9301                	srli	a4,a4,0x20
 8d8:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 8dc:	0004c583          	lbu	a1,0(s1)
 8e0:	854a                	mv	a0,s2
 8e2:	f61ff0ef          	jal	842 <putc>
  while(--i >= 0)
 8e6:	14fd                	addi	s1,s1,-1
 8e8:	ff349ae3          	bne	s1,s3,8dc <printint+0x7c>
 8ec:	74e2                	ld	s1,56(sp)
}
 8ee:	60a6                	ld	ra,72(sp)
 8f0:	6406                	ld	s0,64(sp)
 8f2:	7942                	ld	s2,48(sp)
 8f4:	79a2                	ld	s3,40(sp)
 8f6:	6161                	addi	sp,sp,80
 8f8:	8082                	ret
  neg = 0;
 8fa:	4301                	li	t1,0
 8fc:	bfbd                	j	87a <printint+0x1a>

00000000000008fe <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 8fe:	711d                	addi	sp,sp,-96
 900:	ec86                	sd	ra,88(sp)
 902:	e8a2                	sd	s0,80(sp)
 904:	e4a6                	sd	s1,72(sp)
 906:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 908:	0005c483          	lbu	s1,0(a1)
 90c:	22048363          	beqz	s1,b32 <vprintf+0x234>
 910:	e0ca                	sd	s2,64(sp)
 912:	fc4e                	sd	s3,56(sp)
 914:	f852                	sd	s4,48(sp)
 916:	f456                	sd	s5,40(sp)
 918:	f05a                	sd	s6,32(sp)
 91a:	ec5e                	sd	s7,24(sp)
 91c:	e862                	sd	s8,16(sp)
 91e:	8b2a                	mv	s6,a0
 920:	8a2e                	mv	s4,a1
 922:	8bb2                	mv	s7,a2
  state = 0;
 924:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 926:	4901                	li	s2,0
 928:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 92a:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 92e:	06400c13          	li	s8,100
 932:	a00d                	j	954 <vprintf+0x56>
        putc(fd, c0);
 934:	85a6                	mv	a1,s1
 936:	855a                	mv	a0,s6
 938:	f0bff0ef          	jal	842 <putc>
 93c:	a019                	j	942 <vprintf+0x44>
    } else if(state == '%'){
 93e:	03598363          	beq	s3,s5,964 <vprintf+0x66>
  for(i = 0; fmt[i]; i++){
 942:	0019079b          	addiw	a5,s2,1
 946:	893e                	mv	s2,a5
 948:	873e                	mv	a4,a5
 94a:	97d2                	add	a5,a5,s4
 94c:	0007c483          	lbu	s1,0(a5)
 950:	1c048a63          	beqz	s1,b24 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 954:	0004879b          	sext.w	a5,s1
    if(state == 0){
 958:	fe0993e3          	bnez	s3,93e <vprintf+0x40>
      if(c0 == '%'){
 95c:	fd579ce3          	bne	a5,s5,934 <vprintf+0x36>
        state = '%';
 960:	89be                	mv	s3,a5
 962:	b7c5                	j	942 <vprintf+0x44>
      if(c0) c1 = fmt[i+1] & 0xff;
 964:	00ea06b3          	add	a3,s4,a4
 968:	0016c603          	lbu	a2,1(a3)
      if(c1) c2 = fmt[i+2] & 0xff;
 96c:	1c060863          	beqz	a2,b3c <vprintf+0x23e>
      if(c0 == 'd'){
 970:	03878763          	beq	a5,s8,99e <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 974:	f9478693          	addi	a3,a5,-108
 978:	0016b693          	seqz	a3,a3
 97c:	f9c60593          	addi	a1,a2,-100
 980:	e99d                	bnez	a1,9b6 <vprintf+0xb8>
 982:	ca95                	beqz	a3,9b6 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 984:	008b8493          	addi	s1,s7,8
 988:	4685                	li	a3,1
 98a:	4629                	li	a2,10
 98c:	000bb583          	ld	a1,0(s7)
 990:	855a                	mv	a0,s6
 992:	ecfff0ef          	jal	860 <printint>
        i += 1;
 996:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 998:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 99a:	4981                	li	s3,0
 99c:	b75d                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 99e:	008b8493          	addi	s1,s7,8
 9a2:	4685                	li	a3,1
 9a4:	4629                	li	a2,10
 9a6:	000ba583          	lw	a1,0(s7)
 9aa:	855a                	mv	a0,s6
 9ac:	eb5ff0ef          	jal	860 <printint>
 9b0:	8ba6                	mv	s7,s1
      state = 0;
 9b2:	4981                	li	s3,0
 9b4:	b779                	j	942 <vprintf+0x44>
      if(c1) c2 = fmt[i+2] & 0xff;
 9b6:	9752                	add	a4,a4,s4
 9b8:	00274583          	lbu	a1,2(a4)
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 9bc:	f9460713          	addi	a4,a2,-108
 9c0:	00173713          	seqz	a4,a4
 9c4:	8f75                	and	a4,a4,a3
 9c6:	f9c58513          	addi	a0,a1,-100
 9ca:	18051363          	bnez	a0,b50 <vprintf+0x252>
 9ce:	18070163          	beqz	a4,b50 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 9d2:	008b8493          	addi	s1,s7,8
 9d6:	4685                	li	a3,1
 9d8:	4629                	li	a2,10
 9da:	000bb583          	ld	a1,0(s7)
 9de:	855a                	mv	a0,s6
 9e0:	e81ff0ef          	jal	860 <printint>
        i += 2;
 9e4:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 9e6:	8ba6                	mv	s7,s1
      state = 0;
 9e8:	4981                	li	s3,0
        i += 2;
 9ea:	bfa1                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 9ec:	008b8493          	addi	s1,s7,8
 9f0:	4681                	li	a3,0
 9f2:	4629                	li	a2,10
 9f4:	000be583          	lwu	a1,0(s7)
 9f8:	855a                	mv	a0,s6
 9fa:	e67ff0ef          	jal	860 <printint>
 9fe:	8ba6                	mv	s7,s1
      state = 0;
 a00:	4981                	li	s3,0
 a02:	b781                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 a04:	008b8493          	addi	s1,s7,8
 a08:	4681                	li	a3,0
 a0a:	4629                	li	a2,10
 a0c:	000bb583          	ld	a1,0(s7)
 a10:	855a                	mv	a0,s6
 a12:	e4fff0ef          	jal	860 <printint>
        i += 1;
 a16:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 a18:	8ba6                	mv	s7,s1
      state = 0;
 a1a:	4981                	li	s3,0
 a1c:	b71d                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 a1e:	008b8493          	addi	s1,s7,8
 a22:	4681                	li	a3,0
 a24:	4629                	li	a2,10
 a26:	000bb583          	ld	a1,0(s7)
 a2a:	855a                	mv	a0,s6
 a2c:	e35ff0ef          	jal	860 <printint>
        i += 2;
 a30:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 a32:	8ba6                	mv	s7,s1
      state = 0;
 a34:	4981                	li	s3,0
        i += 2;
 a36:	b731                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 a38:	008b8493          	addi	s1,s7,8
 a3c:	4681                	li	a3,0
 a3e:	4641                	li	a2,16
 a40:	000be583          	lwu	a1,0(s7)
 a44:	855a                	mv	a0,s6
 a46:	e1bff0ef          	jal	860 <printint>
 a4a:	8ba6                	mv	s7,s1
      state = 0;
 a4c:	4981                	li	s3,0
 a4e:	bdd5                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 a50:	008b8493          	addi	s1,s7,8
 a54:	4681                	li	a3,0
 a56:	4641                	li	a2,16
 a58:	000bb583          	ld	a1,0(s7)
 a5c:	855a                	mv	a0,s6
 a5e:	e03ff0ef          	jal	860 <printint>
        i += 1;
 a62:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 a64:	8ba6                	mv	s7,s1
      state = 0;
 a66:	4981                	li	s3,0
 a68:	bde9                	j	942 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 a6a:	008b8493          	addi	s1,s7,8
 a6e:	4681                	li	a3,0
 a70:	4641                	li	a2,16
 a72:	000bb583          	ld	a1,0(s7)
 a76:	855a                	mv	a0,s6
 a78:	de9ff0ef          	jal	860 <printint>
        i += 2;
 a7c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 a7e:	8ba6                	mv	s7,s1
      state = 0;
 a80:	4981                	li	s3,0
        i += 2;
 a82:	b5c1                	j	942 <vprintf+0x44>
 a84:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 a86:	008b8793          	addi	a5,s7,8
 a8a:	8cbe                	mv	s9,a5
 a8c:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 a90:	03000593          	li	a1,48
 a94:	855a                	mv	a0,s6
 a96:	dadff0ef          	jal	842 <putc>
  putc(fd, 'x');
 a9a:	07800593          	li	a1,120
 a9e:	855a                	mv	a0,s6
 aa0:	da3ff0ef          	jal	842 <putc>
 aa4:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 aa6:	00000b97          	auipc	s7,0x0
 aaa:	452b8b93          	addi	s7,s7,1106 # ef8 <digits>
 aae:	03c9d793          	srli	a5,s3,0x3c
 ab2:	97de                	add	a5,a5,s7
 ab4:	0007c583          	lbu	a1,0(a5)
 ab8:	855a                	mv	a0,s6
 aba:	d89ff0ef          	jal	842 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 abe:	0992                	slli	s3,s3,0x4
 ac0:	34fd                	addiw	s1,s1,-1
 ac2:	f4f5                	bnez	s1,aae <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 ac4:	8be6                	mv	s7,s9
      state = 0;
 ac6:	4981                	li	s3,0
 ac8:	6ca2                	ld	s9,8(sp)
 aca:	bda5                	j	942 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 acc:	008b8493          	addi	s1,s7,8
 ad0:	000bc583          	lbu	a1,0(s7)
 ad4:	855a                	mv	a0,s6
 ad6:	d6dff0ef          	jal	842 <putc>
 ada:	8ba6                	mv	s7,s1
      state = 0;
 adc:	4981                	li	s3,0
 ade:	b595                	j	942 <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 ae0:	008b8993          	addi	s3,s7,8
 ae4:	000bb483          	ld	s1,0(s7)
 ae8:	cc91                	beqz	s1,b04 <vprintf+0x206>
        for(; *s; s++)
 aea:	0004c583          	lbu	a1,0(s1)
 aee:	c985                	beqz	a1,b1e <vprintf+0x220>
          putc(fd, *s);
 af0:	855a                	mv	a0,s6
 af2:	d51ff0ef          	jal	842 <putc>
        for(; *s; s++)
 af6:	0485                	addi	s1,s1,1
 af8:	0004c583          	lbu	a1,0(s1)
 afc:	f9f5                	bnez	a1,af0 <vprintf+0x1f2>
        if((s = va_arg(ap, char*)) == 0)
 afe:	8bce                	mv	s7,s3
      state = 0;
 b00:	4981                	li	s3,0
 b02:	b581                	j	942 <vprintf+0x44>
          s = "(null)";
 b04:	00000497          	auipc	s1,0x0
 b08:	3ec48493          	addi	s1,s1,1004 # ef0 <malloc+0x250>
        for(; *s; s++)
 b0c:	02800593          	li	a1,40
 b10:	b7c5                	j	af0 <vprintf+0x1f2>
        putc(fd, '%');
 b12:	85be                	mv	a1,a5
 b14:	855a                	mv	a0,s6
 b16:	d2dff0ef          	jal	842 <putc>
      state = 0;
 b1a:	4981                	li	s3,0
 b1c:	b51d                	j	942 <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 b1e:	8bce                	mv	s7,s3
      state = 0;
 b20:	4981                	li	s3,0
 b22:	b505                	j	942 <vprintf+0x44>
 b24:	6906                	ld	s2,64(sp)
 b26:	79e2                	ld	s3,56(sp)
 b28:	7a42                	ld	s4,48(sp)
 b2a:	7aa2                	ld	s5,40(sp)
 b2c:	7b02                	ld	s6,32(sp)
 b2e:	6be2                	ld	s7,24(sp)
 b30:	6c42                	ld	s8,16(sp)
    }
  }
}
 b32:	60e6                	ld	ra,88(sp)
 b34:	6446                	ld	s0,80(sp)
 b36:	64a6                	ld	s1,72(sp)
 b38:	6125                	addi	sp,sp,96
 b3a:	8082                	ret
      if(c0 == 'd'){
 b3c:	06400713          	li	a4,100
 b40:	e4e78fe3          	beq	a5,a4,99e <vprintf+0xa0>
      } else if(c0 == 'l' && c1 == 'd'){
 b44:	f9478693          	addi	a3,a5,-108
 b48:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 b4c:	85b2                	mv	a1,a2
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 b4e:	4701                	li	a4,0
      } else if(c0 == 'u'){
 b50:	07500513          	li	a0,117
 b54:	e8a78ce3          	beq	a5,a0,9ec <vprintf+0xee>
      } else if(c0 == 'l' && c1 == 'u'){
 b58:	f8b60513          	addi	a0,a2,-117
 b5c:	e119                	bnez	a0,b62 <vprintf+0x264>
 b5e:	ea0693e3          	bnez	a3,a04 <vprintf+0x106>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 b62:	f8b58513          	addi	a0,a1,-117
 b66:	e119                	bnez	a0,b6c <vprintf+0x26e>
 b68:	ea071be3          	bnez	a4,a1e <vprintf+0x120>
      } else if(c0 == 'x'){
 b6c:	07800513          	li	a0,120
 b70:	eca784e3          	beq	a5,a0,a38 <vprintf+0x13a>
      } else if(c0 == 'l' && c1 == 'x'){
 b74:	f8860613          	addi	a2,a2,-120
 b78:	e219                	bnez	a2,b7e <vprintf+0x280>
 b7a:	ec069be3          	bnez	a3,a50 <vprintf+0x152>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 b7e:	f8858593          	addi	a1,a1,-120
 b82:	e199                	bnez	a1,b88 <vprintf+0x28a>
 b84:	ee0713e3          	bnez	a4,a6a <vprintf+0x16c>
      } else if(c0 == 'p'){
 b88:	07000713          	li	a4,112
 b8c:	eee78ce3          	beq	a5,a4,a84 <vprintf+0x186>
      } else if(c0 == 'c'){
 b90:	06300713          	li	a4,99
 b94:	f2e78ce3          	beq	a5,a4,acc <vprintf+0x1ce>
      } else if(c0 == 's'){
 b98:	07300713          	li	a4,115
 b9c:	f4e782e3          	beq	a5,a4,ae0 <vprintf+0x1e2>
      } else if(c0 == '%'){
 ba0:	02500713          	li	a4,37
 ba4:	f6e787e3          	beq	a5,a4,b12 <vprintf+0x214>
        putc(fd, '%');
 ba8:	02500593          	li	a1,37
 bac:	855a                	mv	a0,s6
 bae:	c95ff0ef          	jal	842 <putc>
        putc(fd, c0);
 bb2:	85a6                	mv	a1,s1
 bb4:	855a                	mv	a0,s6
 bb6:	c8dff0ef          	jal	842 <putc>
      state = 0;
 bba:	4981                	li	s3,0
 bbc:	b359                	j	942 <vprintf+0x44>

0000000000000bbe <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 bbe:	715d                	addi	sp,sp,-80
 bc0:	ec06                	sd	ra,24(sp)
 bc2:	e822                	sd	s0,16(sp)
 bc4:	1000                	addi	s0,sp,32
 bc6:	e010                	sd	a2,0(s0)
 bc8:	e414                	sd	a3,8(s0)
 bca:	e818                	sd	a4,16(s0)
 bcc:	ec1c                	sd	a5,24(s0)
 bce:	03043023          	sd	a6,32(s0)
 bd2:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 bd6:	8622                	mv	a2,s0
 bd8:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 bdc:	d23ff0ef          	jal	8fe <vprintf>
}
 be0:	60e2                	ld	ra,24(sp)
 be2:	6442                	ld	s0,16(sp)
 be4:	6161                	addi	sp,sp,80
 be6:	8082                	ret

0000000000000be8 <printf>:

void
printf(const char *fmt, ...)
{
 be8:	711d                	addi	sp,sp,-96
 bea:	ec06                	sd	ra,24(sp)
 bec:	e822                	sd	s0,16(sp)
 bee:	1000                	addi	s0,sp,32
 bf0:	e40c                	sd	a1,8(s0)
 bf2:	e810                	sd	a2,16(s0)
 bf4:	ec14                	sd	a3,24(s0)
 bf6:	f018                	sd	a4,32(s0)
 bf8:	f41c                	sd	a5,40(s0)
 bfa:	03043823          	sd	a6,48(s0)
 bfe:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 c02:	00840613          	addi	a2,s0,8
 c06:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 c0a:	85aa                	mv	a1,a0
 c0c:	4505                	li	a0,1
 c0e:	cf1ff0ef          	jal	8fe <vprintf>
}
 c12:	60e2                	ld	ra,24(sp)
 c14:	6442                	ld	s0,16(sp)
 c16:	6125                	addi	sp,sp,96
 c18:	8082                	ret

0000000000000c1a <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 c1a:	1141                	addi	sp,sp,-16
 c1c:	e406                	sd	ra,8(sp)
 c1e:	e022                	sd	s0,0(sp)
 c20:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 c22:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 c26:	00000797          	auipc	a5,0x0
 c2a:	3da7b783          	ld	a5,986(a5) # 1000 <freep>
 c2e:	a039                	j	c3c <free+0x22>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 c30:	6398                	ld	a4,0(a5)
 c32:	00e7e463          	bltu	a5,a4,c3a <free+0x20>
 c36:	00e6ea63          	bltu	a3,a4,c4a <free+0x30>
{
 c3a:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 c3c:	fed7fae3          	bgeu	a5,a3,c30 <free+0x16>
 c40:	6398                	ld	a4,0(a5)
 c42:	00e6e463          	bltu	a3,a4,c4a <free+0x30>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 c46:	fee7eae3          	bltu	a5,a4,c3a <free+0x20>
      break;
  if(bp + bp->s.size == p->s.ptr){
 c4a:	ff852583          	lw	a1,-8(a0)
 c4e:	6390                	ld	a2,0(a5)
 c50:	02059813          	slli	a6,a1,0x20
 c54:	01c85713          	srli	a4,a6,0x1c
 c58:	9736                	add	a4,a4,a3
 c5a:	02e60563          	beq	a2,a4,c84 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 c5e:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
 c62:	4790                	lw	a2,8(a5)
 c64:	02061593          	slli	a1,a2,0x20
 c68:	01c5d713          	srli	a4,a1,0x1c
 c6c:	973e                	add	a4,a4,a5
 c6e:	02e68263          	beq	a3,a4,c92 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 c72:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 c74:	00000717          	auipc	a4,0x0
 c78:	38f73623          	sd	a5,908(a4) # 1000 <freep>
}
 c7c:	60a2                	ld	ra,8(sp)
 c7e:	6402                	ld	s0,0(sp)
 c80:	0141                	addi	sp,sp,16
 c82:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 c84:	4618                	lw	a4,8(a2)
 c86:	9f2d                	addw	a4,a4,a1
 c88:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 c8c:	6398                	ld	a4,0(a5)
 c8e:	6310                	ld	a2,0(a4)
 c90:	b7f9                	j	c5e <free+0x44>
    p->s.size += bp->s.size;
 c92:	ff852703          	lw	a4,-8(a0)
 c96:	9f31                	addw	a4,a4,a2
 c98:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 c9a:	ff053683          	ld	a3,-16(a0)
 c9e:	bfd1                	j	c72 <free+0x58>

0000000000000ca0 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 ca0:	7139                	addi	sp,sp,-64
 ca2:	fc06                	sd	ra,56(sp)
 ca4:	f822                	sd	s0,48(sp)
 ca6:	f04a                	sd	s2,32(sp)
 ca8:	ec4e                	sd	s3,24(sp)
 caa:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 cac:	02051993          	slli	s3,a0,0x20
 cb0:	0209d993          	srli	s3,s3,0x20
 cb4:	09bd                	addi	s3,s3,15
 cb6:	0049d993          	srli	s3,s3,0x4
 cba:	2985                	addiw	s3,s3,1
 cbc:	894e                	mv	s2,s3
  if((prevp = freep) == 0){
 cbe:	00000517          	auipc	a0,0x0
 cc2:	34253503          	ld	a0,834(a0) # 1000 <freep>
 cc6:	c905                	beqz	a0,cf6 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 cc8:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 cca:	4798                	lw	a4,8(a5)
 ccc:	09377663          	bgeu	a4,s3,d58 <malloc+0xb8>
 cd0:	f426                	sd	s1,40(sp)
 cd2:	e852                	sd	s4,16(sp)
 cd4:	e456                	sd	s5,8(sp)
 cd6:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 cd8:	8a4e                	mv	s4,s3
 cda:	6705                	lui	a4,0x1
 cdc:	00e9f363          	bgeu	s3,a4,ce2 <malloc+0x42>
 ce0:	6a05                	lui	s4,0x1
 ce2:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 ce6:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 cea:	00000497          	auipc	s1,0x0
 cee:	31648493          	addi	s1,s1,790 # 1000 <freep>
  if(p == SBRK_ERROR)
 cf2:	5afd                	li	s5,-1
 cf4:	a83d                	j	d32 <malloc+0x92>
 cf6:	f426                	sd	s1,40(sp)
 cf8:	e852                	sd	s4,16(sp)
 cfa:	e456                	sd	s5,8(sp)
 cfc:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 cfe:	00000797          	auipc	a5,0x0
 d02:	31278793          	addi	a5,a5,786 # 1010 <base>
 d06:	00000717          	auipc	a4,0x0
 d0a:	2ef73d23          	sd	a5,762(a4) # 1000 <freep>
 d0e:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 d10:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 d14:	b7d1                	j	cd8 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 d16:	6398                	ld	a4,0(a5)
 d18:	e118                	sd	a4,0(a0)
 d1a:	a899                	j	d70 <malloc+0xd0>
  hp->s.size = nu;
 d1c:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 d20:	0541                	addi	a0,a0,16
 d22:	ef9ff0ef          	jal	c1a <free>
  return freep;
 d26:	6088                	ld	a0,0(s1)
      if((p = morecore(nunits)) == 0)
 d28:	c125                	beqz	a0,d88 <malloc+0xe8>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 d2a:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 d2c:	4798                	lw	a4,8(a5)
 d2e:	03277163          	bgeu	a4,s2,d50 <malloc+0xb0>
    if(p == freep)
 d32:	6098                	ld	a4,0(s1)
 d34:	853e                	mv	a0,a5
 d36:	fef71ae3          	bne	a4,a5,d2a <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 d3a:	8552                	mv	a0,s4
 d3c:	9fbff0ef          	jal	736 <sbrk>
  if(p == SBRK_ERROR)
 d40:	fd551ee3          	bne	a0,s5,d1c <malloc+0x7c>
        return 0;
 d44:	4501                	li	a0,0
 d46:	74a2                	ld	s1,40(sp)
 d48:	6a42                	ld	s4,16(sp)
 d4a:	6aa2                	ld	s5,8(sp)
 d4c:	6b02                	ld	s6,0(sp)
 d4e:	a03d                	j	d7c <malloc+0xdc>
 d50:	74a2                	ld	s1,40(sp)
 d52:	6a42                	ld	s4,16(sp)
 d54:	6aa2                	ld	s5,8(sp)
 d56:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 d58:	fae90fe3          	beq	s2,a4,d16 <malloc+0x76>
        p->s.size -= nunits;
 d5c:	4137073b          	subw	a4,a4,s3
 d60:	c798                	sw	a4,8(a5)
        p += p->s.size;
 d62:	02071693          	slli	a3,a4,0x20
 d66:	01c6d713          	srli	a4,a3,0x1c
 d6a:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 d6c:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 d70:	00000717          	auipc	a4,0x0
 d74:	28a73823          	sd	a0,656(a4) # 1000 <freep>
      return (void*)(p + 1);
 d78:	01078513          	addi	a0,a5,16
  }
}
 d7c:	70e2                	ld	ra,56(sp)
 d7e:	7442                	ld	s0,48(sp)
 d80:	7902                	ld	s2,32(sp)
 d82:	69e2                	ld	s3,24(sp)
 d84:	6121                	addi	sp,sp,64
 d86:	8082                	ret
 d88:	74a2                	ld	s1,40(sp)
 d8a:	6a42                	ld	s4,16(sp)
 d8c:	6aa2                	ld	s5,8(sp)
 d8e:	6b02                	ld	s6,0(sp)
 d90:	b7f5                	j	d7c <malloc+0xdc>

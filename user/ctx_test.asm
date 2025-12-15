
user/_ctx_test:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
#include "user/user.h"

#define ITERATIONS 5
#define LOOP_PER_ITER 100000

int main() {
   0:	7139                	addi	sp,sp,-64
   2:	fc06                	sd	ra,56(sp)
   4:	f822                	sd	s0,48(sp)
   6:	0080                	addi	s0,sp,64
    // Initialize a user-space lock for printing
    lock_init();
   8:	408000ef          	jal	410 <lock_init>

    int pid = fork();
   c:	33c000ef          	jal	348 <fork>
    if (pid < 0) {
  10:	04054963          	bltz	a0,62 <main+0x62>
  14:	f426                	sd	s1,40(sp)
  16:	f04a                	sd	s2,32(sp)
  18:	ec4e                	sd	s3,24(sp)
  1a:	e852                	sd	s4,16(sp)
  1c:	e456                	sd	s5,8(sp)
  1e:	8aaa                	mv	s5,a0
  20:	4481                	li	s1,0
int main() {
  22:	6961                	lui	s2,0x18
  24:	6a090913          	addi	s2,s2,1696 # 186a0 <base+0x17690>
    for (int iter = 0; iter < ITERATIONS; iter++) {
        for (int i = 0; i < LOOP_PER_ITER; i++);
        yield();

        lock_acquire();
        printf("PID %d at iteration %d\n", getpid(), iter);
  28:	00001a17          	auipc	s4,0x1
  2c:	968a0a13          	addi	s4,s4,-1688 # 990 <malloc+0x10a>
    for (int iter = 0; iter < ITERATIONS; iter++) {
  30:	4995                	li	s3,5
int main() {
  32:	87ca                	mv	a5,s2
        for (int i = 0; i < LOOP_PER_ITER; i++);
  34:	37fd                	addiw	a5,a5,-1
  36:	fffd                	bnez	a5,34 <main+0x34>
        yield();
  38:	3d0000ef          	jal	408 <yield>
        lock_acquire();
  3c:	3dc000ef          	jal	418 <lock_acquire>
        printf("PID %d at iteration %d\n", getpid(), iter);
  40:	390000ef          	jal	3d0 <getpid>
  44:	85aa                	mv	a1,a0
  46:	8626                	mv	a2,s1
  48:	8552                	mv	a0,s4
  4a:	784000ef          	jal	7ce <printf>
        lock_release();
  4e:	3d2000ef          	jal	420 <lock_release>
    for (int iter = 0; iter < ITERATIONS; iter++) {
  52:	2485                	addiw	s1,s1,1
  54:	fd349fe3          	bne	s1,s3,32 <main+0x32>
    }

    if (pid > 0) {
  58:	03504363          	bgtz	s5,7e <main+0x7e>
        lock_acquire();
        printf("Context switch test done\n");
        lock_release();
    }

    exit(0);
  5c:	4501                	li	a0,0
  5e:	2f2000ef          	jal	350 <exit>
  62:	f426                	sd	s1,40(sp)
  64:	f04a                	sd	s2,32(sp)
  66:	ec4e                	sd	s3,24(sp)
  68:	e852                	sd	s4,16(sp)
  6a:	e456                	sd	s5,8(sp)
        printf("Fork failed!\n");
  6c:	00001517          	auipc	a0,0x1
  70:	91450513          	addi	a0,a0,-1772 # 980 <malloc+0xfa>
  74:	75a000ef          	jal	7ce <printf>
        exit(1);
  78:	4505                	li	a0,1
  7a:	2d6000ef          	jal	350 <exit>
        wait(0);
  7e:	4501                	li	a0,0
  80:	2d8000ef          	jal	358 <wait>
        lock_acquire();
  84:	394000ef          	jal	418 <lock_acquire>
        printf("Context switch test done\n");
  88:	00001517          	auipc	a0,0x1
  8c:	92050513          	addi	a0,a0,-1760 # 9a8 <malloc+0x122>
  90:	73e000ef          	jal	7ce <printf>
        lock_release();
  94:	38c000ef          	jal	420 <lock_release>
  98:	b7d1                	j	5c <main+0x5c>

000000000000009a <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
  9a:	1141                	addi	sp,sp,-16
  9c:	e406                	sd	ra,8(sp)
  9e:	e022                	sd	s0,0(sp)
  a0:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
  a2:	f5fff0ef          	jal	0 <main>
  exit(r);
  a6:	2aa000ef          	jal	350 <exit>

00000000000000aa <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
  aa:	1141                	addi	sp,sp,-16
  ac:	e406                	sd	ra,8(sp)
  ae:	e022                	sd	s0,0(sp)
  b0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
  b2:	87aa                	mv	a5,a0
  b4:	0585                	addi	a1,a1,1
  b6:	0785                	addi	a5,a5,1
  b8:	fff5c703          	lbu	a4,-1(a1)
  bc:	fee78fa3          	sb	a4,-1(a5)
  c0:	fb75                	bnez	a4,b4 <strcpy+0xa>
    ;
  return os;
}
  c2:	60a2                	ld	ra,8(sp)
  c4:	6402                	ld	s0,0(sp)
  c6:	0141                	addi	sp,sp,16
  c8:	8082                	ret

00000000000000ca <strcmp>:

int
strcmp(const char *p, const char *q)
{
  ca:	1141                	addi	sp,sp,-16
  cc:	e406                	sd	ra,8(sp)
  ce:	e022                	sd	s0,0(sp)
  d0:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
  d2:	00054783          	lbu	a5,0(a0)
  d6:	cb91                	beqz	a5,ea <strcmp+0x20>
  d8:	0005c703          	lbu	a4,0(a1)
  dc:	00f71763          	bne	a4,a5,ea <strcmp+0x20>
    p++, q++;
  e0:	0505                	addi	a0,a0,1
  e2:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
  e4:	00054783          	lbu	a5,0(a0)
  e8:	fbe5                	bnez	a5,d8 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
  ea:	0005c503          	lbu	a0,0(a1)
}
  ee:	40a7853b          	subw	a0,a5,a0
  f2:	60a2                	ld	ra,8(sp)
  f4:	6402                	ld	s0,0(sp)
  f6:	0141                	addi	sp,sp,16
  f8:	8082                	ret

00000000000000fa <strlen>:

uint
strlen(const char *s)
{
  fa:	1141                	addi	sp,sp,-16
  fc:	e406                	sd	ra,8(sp)
  fe:	e022                	sd	s0,0(sp)
 100:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 102:	00054783          	lbu	a5,0(a0)
 106:	cf91                	beqz	a5,122 <strlen+0x28>
 108:	00150793          	addi	a5,a0,1
 10c:	86be                	mv	a3,a5
 10e:	0785                	addi	a5,a5,1
 110:	fff7c703          	lbu	a4,-1(a5)
 114:	ff65                	bnez	a4,10c <strlen+0x12>
 116:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 11a:	60a2                	ld	ra,8(sp)
 11c:	6402                	ld	s0,0(sp)
 11e:	0141                	addi	sp,sp,16
 120:	8082                	ret
  for(n = 0; s[n]; n++)
 122:	4501                	li	a0,0
 124:	bfdd                	j	11a <strlen+0x20>

0000000000000126 <memset>:

void*
memset(void *dst, int c, uint n)
{
 126:	1141                	addi	sp,sp,-16
 128:	e406                	sd	ra,8(sp)
 12a:	e022                	sd	s0,0(sp)
 12c:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 12e:	ca19                	beqz	a2,144 <memset+0x1e>
 130:	87aa                	mv	a5,a0
 132:	1602                	slli	a2,a2,0x20
 134:	9201                	srli	a2,a2,0x20
 136:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 13a:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 13e:	0785                	addi	a5,a5,1
 140:	fee79de3          	bne	a5,a4,13a <memset+0x14>
  }
  return dst;
}
 144:	60a2                	ld	ra,8(sp)
 146:	6402                	ld	s0,0(sp)
 148:	0141                	addi	sp,sp,16
 14a:	8082                	ret

000000000000014c <strchr>:

char*
strchr(const char *s, char c)
{
 14c:	1141                	addi	sp,sp,-16
 14e:	e406                	sd	ra,8(sp)
 150:	e022                	sd	s0,0(sp)
 152:	0800                	addi	s0,sp,16
  for(; *s; s++)
 154:	00054783          	lbu	a5,0(a0)
 158:	cf81                	beqz	a5,170 <strchr+0x24>
    if(*s == c)
 15a:	00f58763          	beq	a1,a5,168 <strchr+0x1c>
  for(; *s; s++)
 15e:	0505                	addi	a0,a0,1
 160:	00054783          	lbu	a5,0(a0)
 164:	fbfd                	bnez	a5,15a <strchr+0xe>
      return (char*)s;
  return 0;
 166:	4501                	li	a0,0
}
 168:	60a2                	ld	ra,8(sp)
 16a:	6402                	ld	s0,0(sp)
 16c:	0141                	addi	sp,sp,16
 16e:	8082                	ret
  return 0;
 170:	4501                	li	a0,0
 172:	bfdd                	j	168 <strchr+0x1c>

0000000000000174 <gets>:

char*
gets(char *buf, int max)
{
 174:	711d                	addi	sp,sp,-96
 176:	ec86                	sd	ra,88(sp)
 178:	e8a2                	sd	s0,80(sp)
 17a:	e4a6                	sd	s1,72(sp)
 17c:	e0ca                	sd	s2,64(sp)
 17e:	fc4e                	sd	s3,56(sp)
 180:	f852                	sd	s4,48(sp)
 182:	f456                	sd	s5,40(sp)
 184:	f05a                	sd	s6,32(sp)
 186:	ec5e                	sd	s7,24(sp)
 188:	e862                	sd	s8,16(sp)
 18a:	1080                	addi	s0,sp,96
 18c:	8baa                	mv	s7,a0
 18e:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 190:	892a                	mv	s2,a0
 192:	4481                	li	s1,0
    cc = read(0, &c, 1);
 194:	faf40b13          	addi	s6,s0,-81
 198:	4a85                	li	s5,1
  for(i=0; i+1 < max; ){
 19a:	8c26                	mv	s8,s1
 19c:	0014899b          	addiw	s3,s1,1
 1a0:	84ce                	mv	s1,s3
 1a2:	0349d463          	bge	s3,s4,1ca <gets+0x56>
    cc = read(0, &c, 1);
 1a6:	8656                	mv	a2,s5
 1a8:	85da                	mv	a1,s6
 1aa:	4501                	li	a0,0
 1ac:	1bc000ef          	jal	368 <read>
    if(cc < 1)
 1b0:	00a05d63          	blez	a0,1ca <gets+0x56>
      break;
    buf[i++] = c;
 1b4:	faf44783          	lbu	a5,-81(s0)
 1b8:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 1bc:	0905                	addi	s2,s2,1
 1be:	ff678713          	addi	a4,a5,-10
 1c2:	c319                	beqz	a4,1c8 <gets+0x54>
 1c4:	17cd                	addi	a5,a5,-13
 1c6:	fbf1                	bnez	a5,19a <gets+0x26>
    buf[i++] = c;
 1c8:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 1ca:	9c5e                	add	s8,s8,s7
 1cc:	000c0023          	sb	zero,0(s8)
  return buf;
}
 1d0:	855e                	mv	a0,s7
 1d2:	60e6                	ld	ra,88(sp)
 1d4:	6446                	ld	s0,80(sp)
 1d6:	64a6                	ld	s1,72(sp)
 1d8:	6906                	ld	s2,64(sp)
 1da:	79e2                	ld	s3,56(sp)
 1dc:	7a42                	ld	s4,48(sp)
 1de:	7aa2                	ld	s5,40(sp)
 1e0:	7b02                	ld	s6,32(sp)
 1e2:	6be2                	ld	s7,24(sp)
 1e4:	6c42                	ld	s8,16(sp)
 1e6:	6125                	addi	sp,sp,96
 1e8:	8082                	ret

00000000000001ea <stat>:

int
stat(const char *n, struct stat *st)
{
 1ea:	1101                	addi	sp,sp,-32
 1ec:	ec06                	sd	ra,24(sp)
 1ee:	e822                	sd	s0,16(sp)
 1f0:	e04a                	sd	s2,0(sp)
 1f2:	1000                	addi	s0,sp,32
 1f4:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 1f6:	4581                	li	a1,0
 1f8:	198000ef          	jal	390 <open>
  if(fd < 0)
 1fc:	02054263          	bltz	a0,220 <stat+0x36>
 200:	e426                	sd	s1,8(sp)
 202:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 204:	85ca                	mv	a1,s2
 206:	1a2000ef          	jal	3a8 <fstat>
 20a:	892a                	mv	s2,a0
  close(fd);
 20c:	8526                	mv	a0,s1
 20e:	16a000ef          	jal	378 <close>
  return r;
 212:	64a2                	ld	s1,8(sp)
}
 214:	854a                	mv	a0,s2
 216:	60e2                	ld	ra,24(sp)
 218:	6442                	ld	s0,16(sp)
 21a:	6902                	ld	s2,0(sp)
 21c:	6105                	addi	sp,sp,32
 21e:	8082                	ret
    return -1;
 220:	57fd                	li	a5,-1
 222:	893e                	mv	s2,a5
 224:	bfc5                	j	214 <stat+0x2a>

0000000000000226 <atoi>:

int
atoi(const char *s)
{
 226:	1141                	addi	sp,sp,-16
 228:	e406                	sd	ra,8(sp)
 22a:	e022                	sd	s0,0(sp)
 22c:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 22e:	00054683          	lbu	a3,0(a0)
 232:	fd06879b          	addiw	a5,a3,-48
 236:	0ff7f793          	zext.b	a5,a5
 23a:	4625                	li	a2,9
 23c:	02f66963          	bltu	a2,a5,26e <atoi+0x48>
 240:	872a                	mv	a4,a0
  n = 0;
 242:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 244:	0705                	addi	a4,a4,1
 246:	0025179b          	slliw	a5,a0,0x2
 24a:	9fa9                	addw	a5,a5,a0
 24c:	0017979b          	slliw	a5,a5,0x1
 250:	9fb5                	addw	a5,a5,a3
 252:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 256:	00074683          	lbu	a3,0(a4)
 25a:	fd06879b          	addiw	a5,a3,-48
 25e:	0ff7f793          	zext.b	a5,a5
 262:	fef671e3          	bgeu	a2,a5,244 <atoi+0x1e>
  return n;
}
 266:	60a2                	ld	ra,8(sp)
 268:	6402                	ld	s0,0(sp)
 26a:	0141                	addi	sp,sp,16
 26c:	8082                	ret
  n = 0;
 26e:	4501                	li	a0,0
 270:	bfdd                	j	266 <atoi+0x40>

0000000000000272 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 272:	1141                	addi	sp,sp,-16
 274:	e406                	sd	ra,8(sp)
 276:	e022                	sd	s0,0(sp)
 278:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 27a:	02b57563          	bgeu	a0,a1,2a4 <memmove+0x32>
    while(n-- > 0)
 27e:	00c05f63          	blez	a2,29c <memmove+0x2a>
 282:	1602                	slli	a2,a2,0x20
 284:	9201                	srli	a2,a2,0x20
 286:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 28a:	872a                	mv	a4,a0
      *dst++ = *src++;
 28c:	0585                	addi	a1,a1,1
 28e:	0705                	addi	a4,a4,1
 290:	fff5c683          	lbu	a3,-1(a1)
 294:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 298:	fee79ae3          	bne	a5,a4,28c <memmove+0x1a>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 29c:	60a2                	ld	ra,8(sp)
 29e:	6402                	ld	s0,0(sp)
 2a0:	0141                	addi	sp,sp,16
 2a2:	8082                	ret
    while(n-- > 0)
 2a4:	fec05ce3          	blez	a2,29c <memmove+0x2a>
    dst += n;
 2a8:	00c50733          	add	a4,a0,a2
    src += n;
 2ac:	95b2                	add	a1,a1,a2
 2ae:	fff6079b          	addiw	a5,a2,-1
 2b2:	1782                	slli	a5,a5,0x20
 2b4:	9381                	srli	a5,a5,0x20
 2b6:	fff7c793          	not	a5,a5
 2ba:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 2bc:	15fd                	addi	a1,a1,-1
 2be:	177d                	addi	a4,a4,-1
 2c0:	0005c683          	lbu	a3,0(a1)
 2c4:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 2c8:	fef71ae3          	bne	a4,a5,2bc <memmove+0x4a>
 2cc:	bfc1                	j	29c <memmove+0x2a>

00000000000002ce <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 2ce:	1141                	addi	sp,sp,-16
 2d0:	e406                	sd	ra,8(sp)
 2d2:	e022                	sd	s0,0(sp)
 2d4:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 2d6:	c61d                	beqz	a2,304 <memcmp+0x36>
 2d8:	1602                	slli	a2,a2,0x20
 2da:	9201                	srli	a2,a2,0x20
 2dc:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 2e0:	00054783          	lbu	a5,0(a0)
 2e4:	0005c703          	lbu	a4,0(a1)
 2e8:	00e79863          	bne	a5,a4,2f8 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 2ec:	0505                	addi	a0,a0,1
    p2++;
 2ee:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 2f0:	fed518e3          	bne	a0,a3,2e0 <memcmp+0x12>
  }
  return 0;
 2f4:	4501                	li	a0,0
 2f6:	a019                	j	2fc <memcmp+0x2e>
      return *p1 - *p2;
 2f8:	40e7853b          	subw	a0,a5,a4
}
 2fc:	60a2                	ld	ra,8(sp)
 2fe:	6402                	ld	s0,0(sp)
 300:	0141                	addi	sp,sp,16
 302:	8082                	ret
  return 0;
 304:	4501                	li	a0,0
 306:	bfdd                	j	2fc <memcmp+0x2e>

0000000000000308 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 308:	1141                	addi	sp,sp,-16
 30a:	e406                	sd	ra,8(sp)
 30c:	e022                	sd	s0,0(sp)
 30e:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 310:	f63ff0ef          	jal	272 <memmove>
}
 314:	60a2                	ld	ra,8(sp)
 316:	6402                	ld	s0,0(sp)
 318:	0141                	addi	sp,sp,16
 31a:	8082                	ret

000000000000031c <sbrk>:

char *
sbrk(int n) {
 31c:	1141                	addi	sp,sp,-16
 31e:	e406                	sd	ra,8(sp)
 320:	e022                	sd	s0,0(sp)
 322:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 324:	4585                	li	a1,1
 326:	0b2000ef          	jal	3d8 <sys_sbrk>
}
 32a:	60a2                	ld	ra,8(sp)
 32c:	6402                	ld	s0,0(sp)
 32e:	0141                	addi	sp,sp,16
 330:	8082                	ret

0000000000000332 <sbrklazy>:

char *
sbrklazy(int n) {
 332:	1141                	addi	sp,sp,-16
 334:	e406                	sd	ra,8(sp)
 336:	e022                	sd	s0,0(sp)
 338:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 33a:	4589                	li	a1,2
 33c:	09c000ef          	jal	3d8 <sys_sbrk>
}
 340:	60a2                	ld	ra,8(sp)
 342:	6402                	ld	s0,0(sp)
 344:	0141                	addi	sp,sp,16
 346:	8082                	ret

0000000000000348 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 348:	4885                	li	a7,1
 ecall
 34a:	00000073          	ecall
 ret
 34e:	8082                	ret

0000000000000350 <exit>:
.global exit
exit:
 li a7, SYS_exit
 350:	4889                	li	a7,2
 ecall
 352:	00000073          	ecall
 ret
 356:	8082                	ret

0000000000000358 <wait>:
.global wait
wait:
 li a7, SYS_wait
 358:	488d                	li	a7,3
 ecall
 35a:	00000073          	ecall
 ret
 35e:	8082                	ret

0000000000000360 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 360:	4891                	li	a7,4
 ecall
 362:	00000073          	ecall
 ret
 366:	8082                	ret

0000000000000368 <read>:
.global read
read:
 li a7, SYS_read
 368:	4895                	li	a7,5
 ecall
 36a:	00000073          	ecall
 ret
 36e:	8082                	ret

0000000000000370 <write>:
.global write
write:
 li a7, SYS_write
 370:	48c1                	li	a7,16
 ecall
 372:	00000073          	ecall
 ret
 376:	8082                	ret

0000000000000378 <close>:
.global close
close:
 li a7, SYS_close
 378:	48d5                	li	a7,21
 ecall
 37a:	00000073          	ecall
 ret
 37e:	8082                	ret

0000000000000380 <kill>:
.global kill
kill:
 li a7, SYS_kill
 380:	4899                	li	a7,6
 ecall
 382:	00000073          	ecall
 ret
 386:	8082                	ret

0000000000000388 <exec>:
.global exec
exec:
 li a7, SYS_exec
 388:	489d                	li	a7,7
 ecall
 38a:	00000073          	ecall
 ret
 38e:	8082                	ret

0000000000000390 <open>:
.global open
open:
 li a7, SYS_open
 390:	48bd                	li	a7,15
 ecall
 392:	00000073          	ecall
 ret
 396:	8082                	ret

0000000000000398 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 398:	48c5                	li	a7,17
 ecall
 39a:	00000073          	ecall
 ret
 39e:	8082                	ret

00000000000003a0 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 3a0:	48c9                	li	a7,18
 ecall
 3a2:	00000073          	ecall
 ret
 3a6:	8082                	ret

00000000000003a8 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 3a8:	48a1                	li	a7,8
 ecall
 3aa:	00000073          	ecall
 ret
 3ae:	8082                	ret

00000000000003b0 <link>:
.global link
link:
 li a7, SYS_link
 3b0:	48cd                	li	a7,19
 ecall
 3b2:	00000073          	ecall
 ret
 3b6:	8082                	ret

00000000000003b8 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 3b8:	48d1                	li	a7,20
 ecall
 3ba:	00000073          	ecall
 ret
 3be:	8082                	ret

00000000000003c0 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 3c0:	48a5                	li	a7,9
 ecall
 3c2:	00000073          	ecall
 ret
 3c6:	8082                	ret

00000000000003c8 <dup>:
.global dup
dup:
 li a7, SYS_dup
 3c8:	48a9                	li	a7,10
 ecall
 3ca:	00000073          	ecall
 ret
 3ce:	8082                	ret

00000000000003d0 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 3d0:	48ad                	li	a7,11
 ecall
 3d2:	00000073          	ecall
 ret
 3d6:	8082                	ret

00000000000003d8 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 3d8:	48b1                	li	a7,12
 ecall
 3da:	00000073          	ecall
 ret
 3de:	8082                	ret

00000000000003e0 <pause>:
.global pause
pause:
 li a7, SYS_pause
 3e0:	48b5                	li	a7,13
 ecall
 3e2:	00000073          	ecall
 ret
 3e6:	8082                	ret

00000000000003e8 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 3e8:	48b9                	li	a7,14
 ecall
 3ea:	00000073          	ecall
 ret
 3ee:	8082                	ret

00000000000003f0 <pmuread>:
.global pmuread
pmuread:
 li a7, SYS_pmuread
 3f0:	48d9                	li	a7,22
 ecall
 3f2:	00000073          	ecall
 ret
 3f6:	8082                	ret

00000000000003f8 <logset>:
.global logset
logset:
 li a7, SYS_logset
 3f8:	48dd                	li	a7,23
 ecall
 3fa:	00000073          	ecall
 ret
 3fe:	8082                	ret

0000000000000400 <logr>:
.global logr
logr:
 li a7, SYS_logr
 400:	48e1                	li	a7,24
 ecall
 402:	00000073          	ecall
 ret
 406:	8082                	ret

0000000000000408 <yield>:
.global yield
yield:
 li a7, SYS_yield
 408:	48e5                	li	a7,25
 ecall
 40a:	00000073          	ecall
 ret
 40e:	8082                	ret

0000000000000410 <lock_init>:
.global lock_init
lock_init:
 li a7, SYS_lock_init
 410:	48e9                	li	a7,26
 ecall
 412:	00000073          	ecall
 ret
 416:	8082                	ret

0000000000000418 <lock_acquire>:
.global lock_acquire
lock_acquire:
 li a7, SYS_lock_acquire
 418:	48ed                	li	a7,27
 ecall
 41a:	00000073          	ecall
 ret
 41e:	8082                	ret

0000000000000420 <lock_release>:
.global lock_release
lock_release:
 li a7, SYS_lock_release
 420:	48f1                	li	a7,28
 ecall
 422:	00000073          	ecall
 ret
 426:	8082                	ret

0000000000000428 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 428:	1101                	addi	sp,sp,-32
 42a:	ec06                	sd	ra,24(sp)
 42c:	e822                	sd	s0,16(sp)
 42e:	1000                	addi	s0,sp,32
 430:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 434:	4605                	li	a2,1
 436:	fef40593          	addi	a1,s0,-17
 43a:	f37ff0ef          	jal	370 <write>
}
 43e:	60e2                	ld	ra,24(sp)
 440:	6442                	ld	s0,16(sp)
 442:	6105                	addi	sp,sp,32
 444:	8082                	ret

0000000000000446 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 446:	715d                	addi	sp,sp,-80
 448:	e486                	sd	ra,72(sp)
 44a:	e0a2                	sd	s0,64(sp)
 44c:	f84a                	sd	s2,48(sp)
 44e:	f44e                	sd	s3,40(sp)
 450:	0880                	addi	s0,sp,80
 452:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 454:	c6d1                	beqz	a3,4e0 <printint+0x9a>
 456:	0805d563          	bgez	a1,4e0 <printint+0x9a>
    neg = 1;
    x = -xx;
 45a:	40b005b3          	neg	a1,a1
    neg = 1;
 45e:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 460:	fb840993          	addi	s3,s0,-72
  neg = 0;
 464:	86ce                	mv	a3,s3
  i = 0;
 466:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 468:	00000817          	auipc	a6,0x0
 46c:	56880813          	addi	a6,a6,1384 # 9d0 <digits>
 470:	88ba                	mv	a7,a4
 472:	0017051b          	addiw	a0,a4,1
 476:	872a                	mv	a4,a0
 478:	02c5f7b3          	remu	a5,a1,a2
 47c:	97c2                	add	a5,a5,a6
 47e:	0007c783          	lbu	a5,0(a5)
 482:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 486:	87ae                	mv	a5,a1
 488:	02c5d5b3          	divu	a1,a1,a2
 48c:	0685                	addi	a3,a3,1
 48e:	fec7f1e3          	bgeu	a5,a2,470 <printint+0x2a>
  if(neg)
 492:	00030c63          	beqz	t1,4aa <printint+0x64>
    buf[i++] = '-';
 496:	fd050793          	addi	a5,a0,-48
 49a:	00878533          	add	a0,a5,s0
 49e:	02d00793          	li	a5,45
 4a2:	fef50423          	sb	a5,-24(a0)
 4a6:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
 4aa:	02e05563          	blez	a4,4d4 <printint+0x8e>
 4ae:	fc26                	sd	s1,56(sp)
 4b0:	377d                	addiw	a4,a4,-1
 4b2:	00e984b3          	add	s1,s3,a4
 4b6:	19fd                	addi	s3,s3,-1
 4b8:	99ba                	add	s3,s3,a4
 4ba:	1702                	slli	a4,a4,0x20
 4bc:	9301                	srli	a4,a4,0x20
 4be:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 4c2:	0004c583          	lbu	a1,0(s1)
 4c6:	854a                	mv	a0,s2
 4c8:	f61ff0ef          	jal	428 <putc>
  while(--i >= 0)
 4cc:	14fd                	addi	s1,s1,-1
 4ce:	ff349ae3          	bne	s1,s3,4c2 <printint+0x7c>
 4d2:	74e2                	ld	s1,56(sp)
}
 4d4:	60a6                	ld	ra,72(sp)
 4d6:	6406                	ld	s0,64(sp)
 4d8:	7942                	ld	s2,48(sp)
 4da:	79a2                	ld	s3,40(sp)
 4dc:	6161                	addi	sp,sp,80
 4de:	8082                	ret
  neg = 0;
 4e0:	4301                	li	t1,0
 4e2:	bfbd                	j	460 <printint+0x1a>

00000000000004e4 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 4e4:	711d                	addi	sp,sp,-96
 4e6:	ec86                	sd	ra,88(sp)
 4e8:	e8a2                	sd	s0,80(sp)
 4ea:	e4a6                	sd	s1,72(sp)
 4ec:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 4ee:	0005c483          	lbu	s1,0(a1)
 4f2:	22048363          	beqz	s1,718 <vprintf+0x234>
 4f6:	e0ca                	sd	s2,64(sp)
 4f8:	fc4e                	sd	s3,56(sp)
 4fa:	f852                	sd	s4,48(sp)
 4fc:	f456                	sd	s5,40(sp)
 4fe:	f05a                	sd	s6,32(sp)
 500:	ec5e                	sd	s7,24(sp)
 502:	e862                	sd	s8,16(sp)
 504:	8b2a                	mv	s6,a0
 506:	8a2e                	mv	s4,a1
 508:	8bb2                	mv	s7,a2
  state = 0;
 50a:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 50c:	4901                	li	s2,0
 50e:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 510:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 514:	06400c13          	li	s8,100
 518:	a00d                	j	53a <vprintf+0x56>
        putc(fd, c0);
 51a:	85a6                	mv	a1,s1
 51c:	855a                	mv	a0,s6
 51e:	f0bff0ef          	jal	428 <putc>
 522:	a019                	j	528 <vprintf+0x44>
    } else if(state == '%'){
 524:	03598363          	beq	s3,s5,54a <vprintf+0x66>
  for(i = 0; fmt[i]; i++){
 528:	0019079b          	addiw	a5,s2,1
 52c:	893e                	mv	s2,a5
 52e:	873e                	mv	a4,a5
 530:	97d2                	add	a5,a5,s4
 532:	0007c483          	lbu	s1,0(a5)
 536:	1c048a63          	beqz	s1,70a <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 53a:	0004879b          	sext.w	a5,s1
    if(state == 0){
 53e:	fe0993e3          	bnez	s3,524 <vprintf+0x40>
      if(c0 == '%'){
 542:	fd579ce3          	bne	a5,s5,51a <vprintf+0x36>
        state = '%';
 546:	89be                	mv	s3,a5
 548:	b7c5                	j	528 <vprintf+0x44>
      if(c0) c1 = fmt[i+1] & 0xff;
 54a:	00ea06b3          	add	a3,s4,a4
 54e:	0016c603          	lbu	a2,1(a3)
      if(c1) c2 = fmt[i+2] & 0xff;
 552:	1c060863          	beqz	a2,722 <vprintf+0x23e>
      if(c0 == 'd'){
 556:	03878763          	beq	a5,s8,584 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 55a:	f9478693          	addi	a3,a5,-108
 55e:	0016b693          	seqz	a3,a3
 562:	f9c60593          	addi	a1,a2,-100
 566:	e99d                	bnez	a1,59c <vprintf+0xb8>
 568:	ca95                	beqz	a3,59c <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 56a:	008b8493          	addi	s1,s7,8
 56e:	4685                	li	a3,1
 570:	4629                	li	a2,10
 572:	000bb583          	ld	a1,0(s7)
 576:	855a                	mv	a0,s6
 578:	ecfff0ef          	jal	446 <printint>
        i += 1;
 57c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 57e:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 580:	4981                	li	s3,0
 582:	b75d                	j	528 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 584:	008b8493          	addi	s1,s7,8
 588:	4685                	li	a3,1
 58a:	4629                	li	a2,10
 58c:	000ba583          	lw	a1,0(s7)
 590:	855a                	mv	a0,s6
 592:	eb5ff0ef          	jal	446 <printint>
 596:	8ba6                	mv	s7,s1
      state = 0;
 598:	4981                	li	s3,0
 59a:	b779                	j	528 <vprintf+0x44>
      if(c1) c2 = fmt[i+2] & 0xff;
 59c:	9752                	add	a4,a4,s4
 59e:	00274583          	lbu	a1,2(a4)
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 5a2:	f9460713          	addi	a4,a2,-108
 5a6:	00173713          	seqz	a4,a4
 5aa:	8f75                	and	a4,a4,a3
 5ac:	f9c58513          	addi	a0,a1,-100
 5b0:	18051363          	bnez	a0,736 <vprintf+0x252>
 5b4:	18070163          	beqz	a4,736 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 5b8:	008b8493          	addi	s1,s7,8
 5bc:	4685                	li	a3,1
 5be:	4629                	li	a2,10
 5c0:	000bb583          	ld	a1,0(s7)
 5c4:	855a                	mv	a0,s6
 5c6:	e81ff0ef          	jal	446 <printint>
        i += 2;
 5ca:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 5cc:	8ba6                	mv	s7,s1
      state = 0;
 5ce:	4981                	li	s3,0
        i += 2;
 5d0:	bfa1                	j	528 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 5d2:	008b8493          	addi	s1,s7,8
 5d6:	4681                	li	a3,0
 5d8:	4629                	li	a2,10
 5da:	000be583          	lwu	a1,0(s7)
 5de:	855a                	mv	a0,s6
 5e0:	e67ff0ef          	jal	446 <printint>
 5e4:	8ba6                	mv	s7,s1
      state = 0;
 5e6:	4981                	li	s3,0
 5e8:	b781                	j	528 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 5ea:	008b8493          	addi	s1,s7,8
 5ee:	4681                	li	a3,0
 5f0:	4629                	li	a2,10
 5f2:	000bb583          	ld	a1,0(s7)
 5f6:	855a                	mv	a0,s6
 5f8:	e4fff0ef          	jal	446 <printint>
        i += 1;
 5fc:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 5fe:	8ba6                	mv	s7,s1
      state = 0;
 600:	4981                	li	s3,0
 602:	b71d                	j	528 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 604:	008b8493          	addi	s1,s7,8
 608:	4681                	li	a3,0
 60a:	4629                	li	a2,10
 60c:	000bb583          	ld	a1,0(s7)
 610:	855a                	mv	a0,s6
 612:	e35ff0ef          	jal	446 <printint>
        i += 2;
 616:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 618:	8ba6                	mv	s7,s1
      state = 0;
 61a:	4981                	li	s3,0
        i += 2;
 61c:	b731                	j	528 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 61e:	008b8493          	addi	s1,s7,8
 622:	4681                	li	a3,0
 624:	4641                	li	a2,16
 626:	000be583          	lwu	a1,0(s7)
 62a:	855a                	mv	a0,s6
 62c:	e1bff0ef          	jal	446 <printint>
 630:	8ba6                	mv	s7,s1
      state = 0;
 632:	4981                	li	s3,0
 634:	bdd5                	j	528 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 636:	008b8493          	addi	s1,s7,8
 63a:	4681                	li	a3,0
 63c:	4641                	li	a2,16
 63e:	000bb583          	ld	a1,0(s7)
 642:	855a                	mv	a0,s6
 644:	e03ff0ef          	jal	446 <printint>
        i += 1;
 648:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 64a:	8ba6                	mv	s7,s1
      state = 0;
 64c:	4981                	li	s3,0
 64e:	bde9                	j	528 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 650:	008b8493          	addi	s1,s7,8
 654:	4681                	li	a3,0
 656:	4641                	li	a2,16
 658:	000bb583          	ld	a1,0(s7)
 65c:	855a                	mv	a0,s6
 65e:	de9ff0ef          	jal	446 <printint>
        i += 2;
 662:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 664:	8ba6                	mv	s7,s1
      state = 0;
 666:	4981                	li	s3,0
        i += 2;
 668:	b5c1                	j	528 <vprintf+0x44>
 66a:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 66c:	008b8793          	addi	a5,s7,8
 670:	8cbe                	mv	s9,a5
 672:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 676:	03000593          	li	a1,48
 67a:	855a                	mv	a0,s6
 67c:	dadff0ef          	jal	428 <putc>
  putc(fd, 'x');
 680:	07800593          	li	a1,120
 684:	855a                	mv	a0,s6
 686:	da3ff0ef          	jal	428 <putc>
 68a:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 68c:	00000b97          	auipc	s7,0x0
 690:	344b8b93          	addi	s7,s7,836 # 9d0 <digits>
 694:	03c9d793          	srli	a5,s3,0x3c
 698:	97de                	add	a5,a5,s7
 69a:	0007c583          	lbu	a1,0(a5)
 69e:	855a                	mv	a0,s6
 6a0:	d89ff0ef          	jal	428 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 6a4:	0992                	slli	s3,s3,0x4
 6a6:	34fd                	addiw	s1,s1,-1
 6a8:	f4f5                	bnez	s1,694 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 6aa:	8be6                	mv	s7,s9
      state = 0;
 6ac:	4981                	li	s3,0
 6ae:	6ca2                	ld	s9,8(sp)
 6b0:	bda5                	j	528 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 6b2:	008b8493          	addi	s1,s7,8
 6b6:	000bc583          	lbu	a1,0(s7)
 6ba:	855a                	mv	a0,s6
 6bc:	d6dff0ef          	jal	428 <putc>
 6c0:	8ba6                	mv	s7,s1
      state = 0;
 6c2:	4981                	li	s3,0
 6c4:	b595                	j	528 <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 6c6:	008b8993          	addi	s3,s7,8
 6ca:	000bb483          	ld	s1,0(s7)
 6ce:	cc91                	beqz	s1,6ea <vprintf+0x206>
        for(; *s; s++)
 6d0:	0004c583          	lbu	a1,0(s1)
 6d4:	c985                	beqz	a1,704 <vprintf+0x220>
          putc(fd, *s);
 6d6:	855a                	mv	a0,s6
 6d8:	d51ff0ef          	jal	428 <putc>
        for(; *s; s++)
 6dc:	0485                	addi	s1,s1,1
 6de:	0004c583          	lbu	a1,0(s1)
 6e2:	f9f5                	bnez	a1,6d6 <vprintf+0x1f2>
        if((s = va_arg(ap, char*)) == 0)
 6e4:	8bce                	mv	s7,s3
      state = 0;
 6e6:	4981                	li	s3,0
 6e8:	b581                	j	528 <vprintf+0x44>
          s = "(null)";
 6ea:	00000497          	auipc	s1,0x0
 6ee:	2de48493          	addi	s1,s1,734 # 9c8 <malloc+0x142>
        for(; *s; s++)
 6f2:	02800593          	li	a1,40
 6f6:	b7c5                	j	6d6 <vprintf+0x1f2>
        putc(fd, '%');
 6f8:	85be                	mv	a1,a5
 6fa:	855a                	mv	a0,s6
 6fc:	d2dff0ef          	jal	428 <putc>
      state = 0;
 700:	4981                	li	s3,0
 702:	b51d                	j	528 <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 704:	8bce                	mv	s7,s3
      state = 0;
 706:	4981                	li	s3,0
 708:	b505                	j	528 <vprintf+0x44>
 70a:	6906                	ld	s2,64(sp)
 70c:	79e2                	ld	s3,56(sp)
 70e:	7a42                	ld	s4,48(sp)
 710:	7aa2                	ld	s5,40(sp)
 712:	7b02                	ld	s6,32(sp)
 714:	6be2                	ld	s7,24(sp)
 716:	6c42                	ld	s8,16(sp)
    }
  }
}
 718:	60e6                	ld	ra,88(sp)
 71a:	6446                	ld	s0,80(sp)
 71c:	64a6                	ld	s1,72(sp)
 71e:	6125                	addi	sp,sp,96
 720:	8082                	ret
      if(c0 == 'd'){
 722:	06400713          	li	a4,100
 726:	e4e78fe3          	beq	a5,a4,584 <vprintf+0xa0>
      } else if(c0 == 'l' && c1 == 'd'){
 72a:	f9478693          	addi	a3,a5,-108
 72e:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 732:	85b2                	mv	a1,a2
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 734:	4701                	li	a4,0
      } else if(c0 == 'u'){
 736:	07500513          	li	a0,117
 73a:	e8a78ce3          	beq	a5,a0,5d2 <vprintf+0xee>
      } else if(c0 == 'l' && c1 == 'u'){
 73e:	f8b60513          	addi	a0,a2,-117
 742:	e119                	bnez	a0,748 <vprintf+0x264>
 744:	ea0693e3          	bnez	a3,5ea <vprintf+0x106>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 748:	f8b58513          	addi	a0,a1,-117
 74c:	e119                	bnez	a0,752 <vprintf+0x26e>
 74e:	ea071be3          	bnez	a4,604 <vprintf+0x120>
      } else if(c0 == 'x'){
 752:	07800513          	li	a0,120
 756:	eca784e3          	beq	a5,a0,61e <vprintf+0x13a>
      } else if(c0 == 'l' && c1 == 'x'){
 75a:	f8860613          	addi	a2,a2,-120
 75e:	e219                	bnez	a2,764 <vprintf+0x280>
 760:	ec069be3          	bnez	a3,636 <vprintf+0x152>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 764:	f8858593          	addi	a1,a1,-120
 768:	e199                	bnez	a1,76e <vprintf+0x28a>
 76a:	ee0713e3          	bnez	a4,650 <vprintf+0x16c>
      } else if(c0 == 'p'){
 76e:	07000713          	li	a4,112
 772:	eee78ce3          	beq	a5,a4,66a <vprintf+0x186>
      } else if(c0 == 'c'){
 776:	06300713          	li	a4,99
 77a:	f2e78ce3          	beq	a5,a4,6b2 <vprintf+0x1ce>
      } else if(c0 == 's'){
 77e:	07300713          	li	a4,115
 782:	f4e782e3          	beq	a5,a4,6c6 <vprintf+0x1e2>
      } else if(c0 == '%'){
 786:	02500713          	li	a4,37
 78a:	f6e787e3          	beq	a5,a4,6f8 <vprintf+0x214>
        putc(fd, '%');
 78e:	02500593          	li	a1,37
 792:	855a                	mv	a0,s6
 794:	c95ff0ef          	jal	428 <putc>
        putc(fd, c0);
 798:	85a6                	mv	a1,s1
 79a:	855a                	mv	a0,s6
 79c:	c8dff0ef          	jal	428 <putc>
      state = 0;
 7a0:	4981                	li	s3,0
 7a2:	b359                	j	528 <vprintf+0x44>

00000000000007a4 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 7a4:	715d                	addi	sp,sp,-80
 7a6:	ec06                	sd	ra,24(sp)
 7a8:	e822                	sd	s0,16(sp)
 7aa:	1000                	addi	s0,sp,32
 7ac:	e010                	sd	a2,0(s0)
 7ae:	e414                	sd	a3,8(s0)
 7b0:	e818                	sd	a4,16(s0)
 7b2:	ec1c                	sd	a5,24(s0)
 7b4:	03043023          	sd	a6,32(s0)
 7b8:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 7bc:	8622                	mv	a2,s0
 7be:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 7c2:	d23ff0ef          	jal	4e4 <vprintf>
}
 7c6:	60e2                	ld	ra,24(sp)
 7c8:	6442                	ld	s0,16(sp)
 7ca:	6161                	addi	sp,sp,80
 7cc:	8082                	ret

00000000000007ce <printf>:

void
printf(const char *fmt, ...)
{
 7ce:	711d                	addi	sp,sp,-96
 7d0:	ec06                	sd	ra,24(sp)
 7d2:	e822                	sd	s0,16(sp)
 7d4:	1000                	addi	s0,sp,32
 7d6:	e40c                	sd	a1,8(s0)
 7d8:	e810                	sd	a2,16(s0)
 7da:	ec14                	sd	a3,24(s0)
 7dc:	f018                	sd	a4,32(s0)
 7de:	f41c                	sd	a5,40(s0)
 7e0:	03043823          	sd	a6,48(s0)
 7e4:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 7e8:	00840613          	addi	a2,s0,8
 7ec:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 7f0:	85aa                	mv	a1,a0
 7f2:	4505                	li	a0,1
 7f4:	cf1ff0ef          	jal	4e4 <vprintf>
}
 7f8:	60e2                	ld	ra,24(sp)
 7fa:	6442                	ld	s0,16(sp)
 7fc:	6125                	addi	sp,sp,96
 7fe:	8082                	ret

0000000000000800 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 800:	1141                	addi	sp,sp,-16
 802:	e406                	sd	ra,8(sp)
 804:	e022                	sd	s0,0(sp)
 806:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 808:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 80c:	00000797          	auipc	a5,0x0
 810:	7f47b783          	ld	a5,2036(a5) # 1000 <freep>
 814:	a039                	j	822 <free+0x22>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 816:	6398                	ld	a4,0(a5)
 818:	00e7e463          	bltu	a5,a4,820 <free+0x20>
 81c:	00e6ea63          	bltu	a3,a4,830 <free+0x30>
{
 820:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 822:	fed7fae3          	bgeu	a5,a3,816 <free+0x16>
 826:	6398                	ld	a4,0(a5)
 828:	00e6e463          	bltu	a3,a4,830 <free+0x30>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 82c:	fee7eae3          	bltu	a5,a4,820 <free+0x20>
      break;
  if(bp + bp->s.size == p->s.ptr){
 830:	ff852583          	lw	a1,-8(a0)
 834:	6390                	ld	a2,0(a5)
 836:	02059813          	slli	a6,a1,0x20
 83a:	01c85713          	srli	a4,a6,0x1c
 83e:	9736                	add	a4,a4,a3
 840:	02e60563          	beq	a2,a4,86a <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 844:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
 848:	4790                	lw	a2,8(a5)
 84a:	02061593          	slli	a1,a2,0x20
 84e:	01c5d713          	srli	a4,a1,0x1c
 852:	973e                	add	a4,a4,a5
 854:	02e68263          	beq	a3,a4,878 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 858:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 85a:	00000717          	auipc	a4,0x0
 85e:	7af73323          	sd	a5,1958(a4) # 1000 <freep>
}
 862:	60a2                	ld	ra,8(sp)
 864:	6402                	ld	s0,0(sp)
 866:	0141                	addi	sp,sp,16
 868:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 86a:	4618                	lw	a4,8(a2)
 86c:	9f2d                	addw	a4,a4,a1
 86e:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 872:	6398                	ld	a4,0(a5)
 874:	6310                	ld	a2,0(a4)
 876:	b7f9                	j	844 <free+0x44>
    p->s.size += bp->s.size;
 878:	ff852703          	lw	a4,-8(a0)
 87c:	9f31                	addw	a4,a4,a2
 87e:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 880:	ff053683          	ld	a3,-16(a0)
 884:	bfd1                	j	858 <free+0x58>

0000000000000886 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 886:	7139                	addi	sp,sp,-64
 888:	fc06                	sd	ra,56(sp)
 88a:	f822                	sd	s0,48(sp)
 88c:	f04a                	sd	s2,32(sp)
 88e:	ec4e                	sd	s3,24(sp)
 890:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 892:	02051993          	slli	s3,a0,0x20
 896:	0209d993          	srli	s3,s3,0x20
 89a:	09bd                	addi	s3,s3,15
 89c:	0049d993          	srli	s3,s3,0x4
 8a0:	2985                	addiw	s3,s3,1
 8a2:	894e                	mv	s2,s3
  if((prevp = freep) == 0){
 8a4:	00000517          	auipc	a0,0x0
 8a8:	75c53503          	ld	a0,1884(a0) # 1000 <freep>
 8ac:	c905                	beqz	a0,8dc <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 8ae:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 8b0:	4798                	lw	a4,8(a5)
 8b2:	09377663          	bgeu	a4,s3,93e <malloc+0xb8>
 8b6:	f426                	sd	s1,40(sp)
 8b8:	e852                	sd	s4,16(sp)
 8ba:	e456                	sd	s5,8(sp)
 8bc:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 8be:	8a4e                	mv	s4,s3
 8c0:	6705                	lui	a4,0x1
 8c2:	00e9f363          	bgeu	s3,a4,8c8 <malloc+0x42>
 8c6:	6a05                	lui	s4,0x1
 8c8:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 8cc:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 8d0:	00000497          	auipc	s1,0x0
 8d4:	73048493          	addi	s1,s1,1840 # 1000 <freep>
  if(p == SBRK_ERROR)
 8d8:	5afd                	li	s5,-1
 8da:	a83d                	j	918 <malloc+0x92>
 8dc:	f426                	sd	s1,40(sp)
 8de:	e852                	sd	s4,16(sp)
 8e0:	e456                	sd	s5,8(sp)
 8e2:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 8e4:	00000797          	auipc	a5,0x0
 8e8:	72c78793          	addi	a5,a5,1836 # 1010 <base>
 8ec:	00000717          	auipc	a4,0x0
 8f0:	70f73a23          	sd	a5,1812(a4) # 1000 <freep>
 8f4:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 8f6:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 8fa:	b7d1                	j	8be <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 8fc:	6398                	ld	a4,0(a5)
 8fe:	e118                	sd	a4,0(a0)
 900:	a899                	j	956 <malloc+0xd0>
  hp->s.size = nu;
 902:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 906:	0541                	addi	a0,a0,16
 908:	ef9ff0ef          	jal	800 <free>
  return freep;
 90c:	6088                	ld	a0,0(s1)
      if((p = morecore(nunits)) == 0)
 90e:	c125                	beqz	a0,96e <malloc+0xe8>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 910:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 912:	4798                	lw	a4,8(a5)
 914:	03277163          	bgeu	a4,s2,936 <malloc+0xb0>
    if(p == freep)
 918:	6098                	ld	a4,0(s1)
 91a:	853e                	mv	a0,a5
 91c:	fef71ae3          	bne	a4,a5,910 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 920:	8552                	mv	a0,s4
 922:	9fbff0ef          	jal	31c <sbrk>
  if(p == SBRK_ERROR)
 926:	fd551ee3          	bne	a0,s5,902 <malloc+0x7c>
        return 0;
 92a:	4501                	li	a0,0
 92c:	74a2                	ld	s1,40(sp)
 92e:	6a42                	ld	s4,16(sp)
 930:	6aa2                	ld	s5,8(sp)
 932:	6b02                	ld	s6,0(sp)
 934:	a03d                	j	962 <malloc+0xdc>
 936:	74a2                	ld	s1,40(sp)
 938:	6a42                	ld	s4,16(sp)
 93a:	6aa2                	ld	s5,8(sp)
 93c:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 93e:	fae90fe3          	beq	s2,a4,8fc <malloc+0x76>
        p->s.size -= nunits;
 942:	4137073b          	subw	a4,a4,s3
 946:	c798                	sw	a4,8(a5)
        p += p->s.size;
 948:	02071693          	slli	a3,a4,0x20
 94c:	01c6d713          	srli	a4,a3,0x1c
 950:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 952:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 956:	00000717          	auipc	a4,0x0
 95a:	6aa73523          	sd	a0,1706(a4) # 1000 <freep>
      return (void*)(p + 1);
 95e:	01078513          	addi	a0,a5,16
  }
}
 962:	70e2                	ld	ra,56(sp)
 964:	7442                	ld	s0,48(sp)
 966:	7902                	ld	s2,32(sp)
 968:	69e2                	ld	s3,24(sp)
 96a:	6121                	addi	sp,sp,64
 96c:	8082                	ret
 96e:	74a2                	ld	s1,40(sp)
 970:	6a42                	ld	s4,16(sp)
 972:	6aa2                	ld	s5,8(sp)
 974:	6b02                	ld	s6,0(sp)
 976:	b7f5                	j	962 <malloc+0xdc>

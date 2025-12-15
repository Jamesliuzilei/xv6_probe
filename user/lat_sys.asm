
user/_lat_sys:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
#include "kernel/stat.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
   0:	1101                	addi	sp,sp,-32
   2:	ec06                	sd	ra,24(sp)
   4:	e822                	sd	s0,16(sp)
   6:	e426                	sd	s1,8(sp)
   8:	e04a                	sd	s2,0(sp)
   a:	1000                	addi	s0,sp,32
    int iterations = 50000;

    uint64 start = pmuread(0);
   c:	4501                	li	a0,0
   e:	3a8000ef          	jal	3b6 <pmuread>
  12:	892a                	mv	s2,a0
  14:	64b1                	lui	s1,0xc
  16:	35048493          	addi	s1,s1,848 # c350 <base+0xb340>

    for (int i = 0; i < iterations; i++) {
        getpid();   // use a simple syscall
  1a:	37c000ef          	jal	396 <getpid>
    for (int i = 0; i < iterations; i++) {
  1e:	34fd                	addiw	s1,s1,-1
  20:	fced                	bnez	s1,1a <main+0x1a>
    }

    uint64 end = pmuread(0);
  22:	4501                	li	a0,0
  24:	392000ef          	jal	3b6 <pmuread>

    uint64 total = end - start;
  28:	412505b3          	sub	a1,a0,s2
    uint64 per_call = total / iterations;
  2c:	8191                	srli	a1,a1,0x4
  2e:	000e3737          	lui	a4,0xe3
  32:	68f70713          	addi	a4,a4,1679 # e368f <base+0xe267f>
  36:	0732                	slli	a4,a4,0xc
  38:	08570713          	addi	a4,a4,133
  3c:	14f8b7b7          	lui	a5,0x14f8b
  40:	58878793          	addi	a5,a5,1416 # 14f8b588 <base+0x14f8a578>
  44:	1782                	slli	a5,a5,0x20
  46:	97ba                	add	a5,a5,a4
  48:	02f5b5b3          	mulhu	a1,a1,a5

    printf("syscall latency: %ld cycles per getpid()\n", per_call);
  4c:	81a1                	srli	a1,a1,0x8
  4e:	00001517          	auipc	a0,0x1
  52:	8f250513          	addi	a0,a0,-1806 # 940 <malloc+0xf4>
  56:	73e000ef          	jal	794 <printf>
    exit(0);
  5a:	4501                	li	a0,0
  5c:	2ba000ef          	jal	316 <exit>

0000000000000060 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
  60:	1141                	addi	sp,sp,-16
  62:	e406                	sd	ra,8(sp)
  64:	e022                	sd	s0,0(sp)
  66:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
  68:	f99ff0ef          	jal	0 <main>
  exit(r);
  6c:	2aa000ef          	jal	316 <exit>

0000000000000070 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
  70:	1141                	addi	sp,sp,-16
  72:	e406                	sd	ra,8(sp)
  74:	e022                	sd	s0,0(sp)
  76:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
  78:	87aa                	mv	a5,a0
  7a:	0585                	addi	a1,a1,1
  7c:	0785                	addi	a5,a5,1
  7e:	fff5c703          	lbu	a4,-1(a1)
  82:	fee78fa3          	sb	a4,-1(a5)
  86:	fb75                	bnez	a4,7a <strcpy+0xa>
    ;
  return os;
}
  88:	60a2                	ld	ra,8(sp)
  8a:	6402                	ld	s0,0(sp)
  8c:	0141                	addi	sp,sp,16
  8e:	8082                	ret

0000000000000090 <strcmp>:

int
strcmp(const char *p, const char *q)
{
  90:	1141                	addi	sp,sp,-16
  92:	e406                	sd	ra,8(sp)
  94:	e022                	sd	s0,0(sp)
  96:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
  98:	00054783          	lbu	a5,0(a0)
  9c:	cb91                	beqz	a5,b0 <strcmp+0x20>
  9e:	0005c703          	lbu	a4,0(a1)
  a2:	00f71763          	bne	a4,a5,b0 <strcmp+0x20>
    p++, q++;
  a6:	0505                	addi	a0,a0,1
  a8:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
  aa:	00054783          	lbu	a5,0(a0)
  ae:	fbe5                	bnez	a5,9e <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
  b0:	0005c503          	lbu	a0,0(a1)
}
  b4:	40a7853b          	subw	a0,a5,a0
  b8:	60a2                	ld	ra,8(sp)
  ba:	6402                	ld	s0,0(sp)
  bc:	0141                	addi	sp,sp,16
  be:	8082                	ret

00000000000000c0 <strlen>:

uint
strlen(const char *s)
{
  c0:	1141                	addi	sp,sp,-16
  c2:	e406                	sd	ra,8(sp)
  c4:	e022                	sd	s0,0(sp)
  c6:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
  c8:	00054783          	lbu	a5,0(a0)
  cc:	cf91                	beqz	a5,e8 <strlen+0x28>
  ce:	00150793          	addi	a5,a0,1
  d2:	86be                	mv	a3,a5
  d4:	0785                	addi	a5,a5,1
  d6:	fff7c703          	lbu	a4,-1(a5)
  da:	ff65                	bnez	a4,d2 <strlen+0x12>
  dc:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
  e0:	60a2                	ld	ra,8(sp)
  e2:	6402                	ld	s0,0(sp)
  e4:	0141                	addi	sp,sp,16
  e6:	8082                	ret
  for(n = 0; s[n]; n++)
  e8:	4501                	li	a0,0
  ea:	bfdd                	j	e0 <strlen+0x20>

00000000000000ec <memset>:

void*
memset(void *dst, int c, uint n)
{
  ec:	1141                	addi	sp,sp,-16
  ee:	e406                	sd	ra,8(sp)
  f0:	e022                	sd	s0,0(sp)
  f2:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
  f4:	ca19                	beqz	a2,10a <memset+0x1e>
  f6:	87aa                	mv	a5,a0
  f8:	1602                	slli	a2,a2,0x20
  fa:	9201                	srli	a2,a2,0x20
  fc:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 100:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 104:	0785                	addi	a5,a5,1
 106:	fee79de3          	bne	a5,a4,100 <memset+0x14>
  }
  return dst;
}
 10a:	60a2                	ld	ra,8(sp)
 10c:	6402                	ld	s0,0(sp)
 10e:	0141                	addi	sp,sp,16
 110:	8082                	ret

0000000000000112 <strchr>:

char*
strchr(const char *s, char c)
{
 112:	1141                	addi	sp,sp,-16
 114:	e406                	sd	ra,8(sp)
 116:	e022                	sd	s0,0(sp)
 118:	0800                	addi	s0,sp,16
  for(; *s; s++)
 11a:	00054783          	lbu	a5,0(a0)
 11e:	cf81                	beqz	a5,136 <strchr+0x24>
    if(*s == c)
 120:	00f58763          	beq	a1,a5,12e <strchr+0x1c>
  for(; *s; s++)
 124:	0505                	addi	a0,a0,1
 126:	00054783          	lbu	a5,0(a0)
 12a:	fbfd                	bnez	a5,120 <strchr+0xe>
      return (char*)s;
  return 0;
 12c:	4501                	li	a0,0
}
 12e:	60a2                	ld	ra,8(sp)
 130:	6402                	ld	s0,0(sp)
 132:	0141                	addi	sp,sp,16
 134:	8082                	ret
  return 0;
 136:	4501                	li	a0,0
 138:	bfdd                	j	12e <strchr+0x1c>

000000000000013a <gets>:

char*
gets(char *buf, int max)
{
 13a:	711d                	addi	sp,sp,-96
 13c:	ec86                	sd	ra,88(sp)
 13e:	e8a2                	sd	s0,80(sp)
 140:	e4a6                	sd	s1,72(sp)
 142:	e0ca                	sd	s2,64(sp)
 144:	fc4e                	sd	s3,56(sp)
 146:	f852                	sd	s4,48(sp)
 148:	f456                	sd	s5,40(sp)
 14a:	f05a                	sd	s6,32(sp)
 14c:	ec5e                	sd	s7,24(sp)
 14e:	e862                	sd	s8,16(sp)
 150:	1080                	addi	s0,sp,96
 152:	8baa                	mv	s7,a0
 154:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 156:	892a                	mv	s2,a0
 158:	4481                	li	s1,0
    cc = read(0, &c, 1);
 15a:	faf40b13          	addi	s6,s0,-81
 15e:	4a85                	li	s5,1
  for(i=0; i+1 < max; ){
 160:	8c26                	mv	s8,s1
 162:	0014899b          	addiw	s3,s1,1
 166:	84ce                	mv	s1,s3
 168:	0349d463          	bge	s3,s4,190 <gets+0x56>
    cc = read(0, &c, 1);
 16c:	8656                	mv	a2,s5
 16e:	85da                	mv	a1,s6
 170:	4501                	li	a0,0
 172:	1bc000ef          	jal	32e <read>
    if(cc < 1)
 176:	00a05d63          	blez	a0,190 <gets+0x56>
      break;
    buf[i++] = c;
 17a:	faf44783          	lbu	a5,-81(s0)
 17e:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 182:	0905                	addi	s2,s2,1
 184:	ff678713          	addi	a4,a5,-10
 188:	c319                	beqz	a4,18e <gets+0x54>
 18a:	17cd                	addi	a5,a5,-13
 18c:	fbf1                	bnez	a5,160 <gets+0x26>
    buf[i++] = c;
 18e:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 190:	9c5e                	add	s8,s8,s7
 192:	000c0023          	sb	zero,0(s8)
  return buf;
}
 196:	855e                	mv	a0,s7
 198:	60e6                	ld	ra,88(sp)
 19a:	6446                	ld	s0,80(sp)
 19c:	64a6                	ld	s1,72(sp)
 19e:	6906                	ld	s2,64(sp)
 1a0:	79e2                	ld	s3,56(sp)
 1a2:	7a42                	ld	s4,48(sp)
 1a4:	7aa2                	ld	s5,40(sp)
 1a6:	7b02                	ld	s6,32(sp)
 1a8:	6be2                	ld	s7,24(sp)
 1aa:	6c42                	ld	s8,16(sp)
 1ac:	6125                	addi	sp,sp,96
 1ae:	8082                	ret

00000000000001b0 <stat>:

int
stat(const char *n, struct stat *st)
{
 1b0:	1101                	addi	sp,sp,-32
 1b2:	ec06                	sd	ra,24(sp)
 1b4:	e822                	sd	s0,16(sp)
 1b6:	e04a                	sd	s2,0(sp)
 1b8:	1000                	addi	s0,sp,32
 1ba:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 1bc:	4581                	li	a1,0
 1be:	198000ef          	jal	356 <open>
  if(fd < 0)
 1c2:	02054263          	bltz	a0,1e6 <stat+0x36>
 1c6:	e426                	sd	s1,8(sp)
 1c8:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 1ca:	85ca                	mv	a1,s2
 1cc:	1a2000ef          	jal	36e <fstat>
 1d0:	892a                	mv	s2,a0
  close(fd);
 1d2:	8526                	mv	a0,s1
 1d4:	16a000ef          	jal	33e <close>
  return r;
 1d8:	64a2                	ld	s1,8(sp)
}
 1da:	854a                	mv	a0,s2
 1dc:	60e2                	ld	ra,24(sp)
 1de:	6442                	ld	s0,16(sp)
 1e0:	6902                	ld	s2,0(sp)
 1e2:	6105                	addi	sp,sp,32
 1e4:	8082                	ret
    return -1;
 1e6:	57fd                	li	a5,-1
 1e8:	893e                	mv	s2,a5
 1ea:	bfc5                	j	1da <stat+0x2a>

00000000000001ec <atoi>:

int
atoi(const char *s)
{
 1ec:	1141                	addi	sp,sp,-16
 1ee:	e406                	sd	ra,8(sp)
 1f0:	e022                	sd	s0,0(sp)
 1f2:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 1f4:	00054683          	lbu	a3,0(a0)
 1f8:	fd06879b          	addiw	a5,a3,-48
 1fc:	0ff7f793          	zext.b	a5,a5
 200:	4625                	li	a2,9
 202:	02f66963          	bltu	a2,a5,234 <atoi+0x48>
 206:	872a                	mv	a4,a0
  n = 0;
 208:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 20a:	0705                	addi	a4,a4,1
 20c:	0025179b          	slliw	a5,a0,0x2
 210:	9fa9                	addw	a5,a5,a0
 212:	0017979b          	slliw	a5,a5,0x1
 216:	9fb5                	addw	a5,a5,a3
 218:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 21c:	00074683          	lbu	a3,0(a4)
 220:	fd06879b          	addiw	a5,a3,-48
 224:	0ff7f793          	zext.b	a5,a5
 228:	fef671e3          	bgeu	a2,a5,20a <atoi+0x1e>
  return n;
}
 22c:	60a2                	ld	ra,8(sp)
 22e:	6402                	ld	s0,0(sp)
 230:	0141                	addi	sp,sp,16
 232:	8082                	ret
  n = 0;
 234:	4501                	li	a0,0
 236:	bfdd                	j	22c <atoi+0x40>

0000000000000238 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 238:	1141                	addi	sp,sp,-16
 23a:	e406                	sd	ra,8(sp)
 23c:	e022                	sd	s0,0(sp)
 23e:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 240:	02b57563          	bgeu	a0,a1,26a <memmove+0x32>
    while(n-- > 0)
 244:	00c05f63          	blez	a2,262 <memmove+0x2a>
 248:	1602                	slli	a2,a2,0x20
 24a:	9201                	srli	a2,a2,0x20
 24c:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 250:	872a                	mv	a4,a0
      *dst++ = *src++;
 252:	0585                	addi	a1,a1,1
 254:	0705                	addi	a4,a4,1
 256:	fff5c683          	lbu	a3,-1(a1)
 25a:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 25e:	fee79ae3          	bne	a5,a4,252 <memmove+0x1a>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 262:	60a2                	ld	ra,8(sp)
 264:	6402                	ld	s0,0(sp)
 266:	0141                	addi	sp,sp,16
 268:	8082                	ret
    while(n-- > 0)
 26a:	fec05ce3          	blez	a2,262 <memmove+0x2a>
    dst += n;
 26e:	00c50733          	add	a4,a0,a2
    src += n;
 272:	95b2                	add	a1,a1,a2
 274:	fff6079b          	addiw	a5,a2,-1
 278:	1782                	slli	a5,a5,0x20
 27a:	9381                	srli	a5,a5,0x20
 27c:	fff7c793          	not	a5,a5
 280:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 282:	15fd                	addi	a1,a1,-1
 284:	177d                	addi	a4,a4,-1
 286:	0005c683          	lbu	a3,0(a1)
 28a:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 28e:	fef71ae3          	bne	a4,a5,282 <memmove+0x4a>
 292:	bfc1                	j	262 <memmove+0x2a>

0000000000000294 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 294:	1141                	addi	sp,sp,-16
 296:	e406                	sd	ra,8(sp)
 298:	e022                	sd	s0,0(sp)
 29a:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 29c:	c61d                	beqz	a2,2ca <memcmp+0x36>
 29e:	1602                	slli	a2,a2,0x20
 2a0:	9201                	srli	a2,a2,0x20
 2a2:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 2a6:	00054783          	lbu	a5,0(a0)
 2aa:	0005c703          	lbu	a4,0(a1)
 2ae:	00e79863          	bne	a5,a4,2be <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 2b2:	0505                	addi	a0,a0,1
    p2++;
 2b4:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 2b6:	fed518e3          	bne	a0,a3,2a6 <memcmp+0x12>
  }
  return 0;
 2ba:	4501                	li	a0,0
 2bc:	a019                	j	2c2 <memcmp+0x2e>
      return *p1 - *p2;
 2be:	40e7853b          	subw	a0,a5,a4
}
 2c2:	60a2                	ld	ra,8(sp)
 2c4:	6402                	ld	s0,0(sp)
 2c6:	0141                	addi	sp,sp,16
 2c8:	8082                	ret
  return 0;
 2ca:	4501                	li	a0,0
 2cc:	bfdd                	j	2c2 <memcmp+0x2e>

00000000000002ce <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 2ce:	1141                	addi	sp,sp,-16
 2d0:	e406                	sd	ra,8(sp)
 2d2:	e022                	sd	s0,0(sp)
 2d4:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 2d6:	f63ff0ef          	jal	238 <memmove>
}
 2da:	60a2                	ld	ra,8(sp)
 2dc:	6402                	ld	s0,0(sp)
 2de:	0141                	addi	sp,sp,16
 2e0:	8082                	ret

00000000000002e2 <sbrk>:

char *
sbrk(int n) {
 2e2:	1141                	addi	sp,sp,-16
 2e4:	e406                	sd	ra,8(sp)
 2e6:	e022                	sd	s0,0(sp)
 2e8:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 2ea:	4585                	li	a1,1
 2ec:	0b2000ef          	jal	39e <sys_sbrk>
}
 2f0:	60a2                	ld	ra,8(sp)
 2f2:	6402                	ld	s0,0(sp)
 2f4:	0141                	addi	sp,sp,16
 2f6:	8082                	ret

00000000000002f8 <sbrklazy>:

char *
sbrklazy(int n) {
 2f8:	1141                	addi	sp,sp,-16
 2fa:	e406                	sd	ra,8(sp)
 2fc:	e022                	sd	s0,0(sp)
 2fe:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 300:	4589                	li	a1,2
 302:	09c000ef          	jal	39e <sys_sbrk>
}
 306:	60a2                	ld	ra,8(sp)
 308:	6402                	ld	s0,0(sp)
 30a:	0141                	addi	sp,sp,16
 30c:	8082                	ret

000000000000030e <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 30e:	4885                	li	a7,1
 ecall
 310:	00000073          	ecall
 ret
 314:	8082                	ret

0000000000000316 <exit>:
.global exit
exit:
 li a7, SYS_exit
 316:	4889                	li	a7,2
 ecall
 318:	00000073          	ecall
 ret
 31c:	8082                	ret

000000000000031e <wait>:
.global wait
wait:
 li a7, SYS_wait
 31e:	488d                	li	a7,3
 ecall
 320:	00000073          	ecall
 ret
 324:	8082                	ret

0000000000000326 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 326:	4891                	li	a7,4
 ecall
 328:	00000073          	ecall
 ret
 32c:	8082                	ret

000000000000032e <read>:
.global read
read:
 li a7, SYS_read
 32e:	4895                	li	a7,5
 ecall
 330:	00000073          	ecall
 ret
 334:	8082                	ret

0000000000000336 <write>:
.global write
write:
 li a7, SYS_write
 336:	48c1                	li	a7,16
 ecall
 338:	00000073          	ecall
 ret
 33c:	8082                	ret

000000000000033e <close>:
.global close
close:
 li a7, SYS_close
 33e:	48d5                	li	a7,21
 ecall
 340:	00000073          	ecall
 ret
 344:	8082                	ret

0000000000000346 <kill>:
.global kill
kill:
 li a7, SYS_kill
 346:	4899                	li	a7,6
 ecall
 348:	00000073          	ecall
 ret
 34c:	8082                	ret

000000000000034e <exec>:
.global exec
exec:
 li a7, SYS_exec
 34e:	489d                	li	a7,7
 ecall
 350:	00000073          	ecall
 ret
 354:	8082                	ret

0000000000000356 <open>:
.global open
open:
 li a7, SYS_open
 356:	48bd                	li	a7,15
 ecall
 358:	00000073          	ecall
 ret
 35c:	8082                	ret

000000000000035e <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 35e:	48c5                	li	a7,17
 ecall
 360:	00000073          	ecall
 ret
 364:	8082                	ret

0000000000000366 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 366:	48c9                	li	a7,18
 ecall
 368:	00000073          	ecall
 ret
 36c:	8082                	ret

000000000000036e <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 36e:	48a1                	li	a7,8
 ecall
 370:	00000073          	ecall
 ret
 374:	8082                	ret

0000000000000376 <link>:
.global link
link:
 li a7, SYS_link
 376:	48cd                	li	a7,19
 ecall
 378:	00000073          	ecall
 ret
 37c:	8082                	ret

000000000000037e <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 37e:	48d1                	li	a7,20
 ecall
 380:	00000073          	ecall
 ret
 384:	8082                	ret

0000000000000386 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 386:	48a5                	li	a7,9
 ecall
 388:	00000073          	ecall
 ret
 38c:	8082                	ret

000000000000038e <dup>:
.global dup
dup:
 li a7, SYS_dup
 38e:	48a9                	li	a7,10
 ecall
 390:	00000073          	ecall
 ret
 394:	8082                	ret

0000000000000396 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 396:	48ad                	li	a7,11
 ecall
 398:	00000073          	ecall
 ret
 39c:	8082                	ret

000000000000039e <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 39e:	48b1                	li	a7,12
 ecall
 3a0:	00000073          	ecall
 ret
 3a4:	8082                	ret

00000000000003a6 <pause>:
.global pause
pause:
 li a7, SYS_pause
 3a6:	48b5                	li	a7,13
 ecall
 3a8:	00000073          	ecall
 ret
 3ac:	8082                	ret

00000000000003ae <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 3ae:	48b9                	li	a7,14
 ecall
 3b0:	00000073          	ecall
 ret
 3b4:	8082                	ret

00000000000003b6 <pmuread>:
.global pmuread
pmuread:
 li a7, SYS_pmuread
 3b6:	48d9                	li	a7,22
 ecall
 3b8:	00000073          	ecall
 ret
 3bc:	8082                	ret

00000000000003be <logset>:
.global logset
logset:
 li a7, SYS_logset
 3be:	48dd                	li	a7,23
 ecall
 3c0:	00000073          	ecall
 ret
 3c4:	8082                	ret

00000000000003c6 <logr>:
.global logr
logr:
 li a7, SYS_logr
 3c6:	48e1                	li	a7,24
 ecall
 3c8:	00000073          	ecall
 ret
 3cc:	8082                	ret

00000000000003ce <yield>:
.global yield
yield:
 li a7, SYS_yield
 3ce:	48e5                	li	a7,25
 ecall
 3d0:	00000073          	ecall
 ret
 3d4:	8082                	ret

00000000000003d6 <lock_init>:
.global lock_init
lock_init:
 li a7, SYS_lock_init
 3d6:	48e9                	li	a7,26
 ecall
 3d8:	00000073          	ecall
 ret
 3dc:	8082                	ret

00000000000003de <lock_acquire>:
.global lock_acquire
lock_acquire:
 li a7, SYS_lock_acquire
 3de:	48ed                	li	a7,27
 ecall
 3e0:	00000073          	ecall
 ret
 3e4:	8082                	ret

00000000000003e6 <lock_release>:
.global lock_release
lock_release:
 li a7, SYS_lock_release
 3e6:	48f1                	li	a7,28
 ecall
 3e8:	00000073          	ecall
 ret
 3ec:	8082                	ret

00000000000003ee <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 3ee:	1101                	addi	sp,sp,-32
 3f0:	ec06                	sd	ra,24(sp)
 3f2:	e822                	sd	s0,16(sp)
 3f4:	1000                	addi	s0,sp,32
 3f6:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 3fa:	4605                	li	a2,1
 3fc:	fef40593          	addi	a1,s0,-17
 400:	f37ff0ef          	jal	336 <write>
}
 404:	60e2                	ld	ra,24(sp)
 406:	6442                	ld	s0,16(sp)
 408:	6105                	addi	sp,sp,32
 40a:	8082                	ret

000000000000040c <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 40c:	715d                	addi	sp,sp,-80
 40e:	e486                	sd	ra,72(sp)
 410:	e0a2                	sd	s0,64(sp)
 412:	f84a                	sd	s2,48(sp)
 414:	f44e                	sd	s3,40(sp)
 416:	0880                	addi	s0,sp,80
 418:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 41a:	c6d1                	beqz	a3,4a6 <printint+0x9a>
 41c:	0805d563          	bgez	a1,4a6 <printint+0x9a>
    neg = 1;
    x = -xx;
 420:	40b005b3          	neg	a1,a1
    neg = 1;
 424:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 426:	fb840993          	addi	s3,s0,-72
  neg = 0;
 42a:	86ce                	mv	a3,s3
  i = 0;
 42c:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 42e:	00000817          	auipc	a6,0x0
 432:	54a80813          	addi	a6,a6,1354 # 978 <digits>
 436:	88ba                	mv	a7,a4
 438:	0017051b          	addiw	a0,a4,1
 43c:	872a                	mv	a4,a0
 43e:	02c5f7b3          	remu	a5,a1,a2
 442:	97c2                	add	a5,a5,a6
 444:	0007c783          	lbu	a5,0(a5)
 448:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 44c:	87ae                	mv	a5,a1
 44e:	02c5d5b3          	divu	a1,a1,a2
 452:	0685                	addi	a3,a3,1
 454:	fec7f1e3          	bgeu	a5,a2,436 <printint+0x2a>
  if(neg)
 458:	00030c63          	beqz	t1,470 <printint+0x64>
    buf[i++] = '-';
 45c:	fd050793          	addi	a5,a0,-48
 460:	00878533          	add	a0,a5,s0
 464:	02d00793          	li	a5,45
 468:	fef50423          	sb	a5,-24(a0)
 46c:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
 470:	02e05563          	blez	a4,49a <printint+0x8e>
 474:	fc26                	sd	s1,56(sp)
 476:	377d                	addiw	a4,a4,-1
 478:	00e984b3          	add	s1,s3,a4
 47c:	19fd                	addi	s3,s3,-1
 47e:	99ba                	add	s3,s3,a4
 480:	1702                	slli	a4,a4,0x20
 482:	9301                	srli	a4,a4,0x20
 484:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 488:	0004c583          	lbu	a1,0(s1)
 48c:	854a                	mv	a0,s2
 48e:	f61ff0ef          	jal	3ee <putc>
  while(--i >= 0)
 492:	14fd                	addi	s1,s1,-1
 494:	ff349ae3          	bne	s1,s3,488 <printint+0x7c>
 498:	74e2                	ld	s1,56(sp)
}
 49a:	60a6                	ld	ra,72(sp)
 49c:	6406                	ld	s0,64(sp)
 49e:	7942                	ld	s2,48(sp)
 4a0:	79a2                	ld	s3,40(sp)
 4a2:	6161                	addi	sp,sp,80
 4a4:	8082                	ret
  neg = 0;
 4a6:	4301                	li	t1,0
 4a8:	bfbd                	j	426 <printint+0x1a>

00000000000004aa <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 4aa:	711d                	addi	sp,sp,-96
 4ac:	ec86                	sd	ra,88(sp)
 4ae:	e8a2                	sd	s0,80(sp)
 4b0:	e4a6                	sd	s1,72(sp)
 4b2:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 4b4:	0005c483          	lbu	s1,0(a1)
 4b8:	22048363          	beqz	s1,6de <vprintf+0x234>
 4bc:	e0ca                	sd	s2,64(sp)
 4be:	fc4e                	sd	s3,56(sp)
 4c0:	f852                	sd	s4,48(sp)
 4c2:	f456                	sd	s5,40(sp)
 4c4:	f05a                	sd	s6,32(sp)
 4c6:	ec5e                	sd	s7,24(sp)
 4c8:	e862                	sd	s8,16(sp)
 4ca:	8b2a                	mv	s6,a0
 4cc:	8a2e                	mv	s4,a1
 4ce:	8bb2                	mv	s7,a2
  state = 0;
 4d0:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 4d2:	4901                	li	s2,0
 4d4:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 4d6:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 4da:	06400c13          	li	s8,100
 4de:	a00d                	j	500 <vprintf+0x56>
        putc(fd, c0);
 4e0:	85a6                	mv	a1,s1
 4e2:	855a                	mv	a0,s6
 4e4:	f0bff0ef          	jal	3ee <putc>
 4e8:	a019                	j	4ee <vprintf+0x44>
    } else if(state == '%'){
 4ea:	03598363          	beq	s3,s5,510 <vprintf+0x66>
  for(i = 0; fmt[i]; i++){
 4ee:	0019079b          	addiw	a5,s2,1
 4f2:	893e                	mv	s2,a5
 4f4:	873e                	mv	a4,a5
 4f6:	97d2                	add	a5,a5,s4
 4f8:	0007c483          	lbu	s1,0(a5)
 4fc:	1c048a63          	beqz	s1,6d0 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 500:	0004879b          	sext.w	a5,s1
    if(state == 0){
 504:	fe0993e3          	bnez	s3,4ea <vprintf+0x40>
      if(c0 == '%'){
 508:	fd579ce3          	bne	a5,s5,4e0 <vprintf+0x36>
        state = '%';
 50c:	89be                	mv	s3,a5
 50e:	b7c5                	j	4ee <vprintf+0x44>
      if(c0) c1 = fmt[i+1] & 0xff;
 510:	00ea06b3          	add	a3,s4,a4
 514:	0016c603          	lbu	a2,1(a3)
      if(c1) c2 = fmt[i+2] & 0xff;
 518:	1c060863          	beqz	a2,6e8 <vprintf+0x23e>
      if(c0 == 'd'){
 51c:	03878763          	beq	a5,s8,54a <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 520:	f9478693          	addi	a3,a5,-108
 524:	0016b693          	seqz	a3,a3
 528:	f9c60593          	addi	a1,a2,-100
 52c:	e99d                	bnez	a1,562 <vprintf+0xb8>
 52e:	ca95                	beqz	a3,562 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 530:	008b8493          	addi	s1,s7,8
 534:	4685                	li	a3,1
 536:	4629                	li	a2,10
 538:	000bb583          	ld	a1,0(s7)
 53c:	855a                	mv	a0,s6
 53e:	ecfff0ef          	jal	40c <printint>
        i += 1;
 542:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 544:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 546:	4981                	li	s3,0
 548:	b75d                	j	4ee <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 54a:	008b8493          	addi	s1,s7,8
 54e:	4685                	li	a3,1
 550:	4629                	li	a2,10
 552:	000ba583          	lw	a1,0(s7)
 556:	855a                	mv	a0,s6
 558:	eb5ff0ef          	jal	40c <printint>
 55c:	8ba6                	mv	s7,s1
      state = 0;
 55e:	4981                	li	s3,0
 560:	b779                	j	4ee <vprintf+0x44>
      if(c1) c2 = fmt[i+2] & 0xff;
 562:	9752                	add	a4,a4,s4
 564:	00274583          	lbu	a1,2(a4)
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 568:	f9460713          	addi	a4,a2,-108
 56c:	00173713          	seqz	a4,a4
 570:	8f75                	and	a4,a4,a3
 572:	f9c58513          	addi	a0,a1,-100
 576:	18051363          	bnez	a0,6fc <vprintf+0x252>
 57a:	18070163          	beqz	a4,6fc <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 57e:	008b8493          	addi	s1,s7,8
 582:	4685                	li	a3,1
 584:	4629                	li	a2,10
 586:	000bb583          	ld	a1,0(s7)
 58a:	855a                	mv	a0,s6
 58c:	e81ff0ef          	jal	40c <printint>
        i += 2;
 590:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 592:	8ba6                	mv	s7,s1
      state = 0;
 594:	4981                	li	s3,0
        i += 2;
 596:	bfa1                	j	4ee <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 598:	008b8493          	addi	s1,s7,8
 59c:	4681                	li	a3,0
 59e:	4629                	li	a2,10
 5a0:	000be583          	lwu	a1,0(s7)
 5a4:	855a                	mv	a0,s6
 5a6:	e67ff0ef          	jal	40c <printint>
 5aa:	8ba6                	mv	s7,s1
      state = 0;
 5ac:	4981                	li	s3,0
 5ae:	b781                	j	4ee <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 5b0:	008b8493          	addi	s1,s7,8
 5b4:	4681                	li	a3,0
 5b6:	4629                	li	a2,10
 5b8:	000bb583          	ld	a1,0(s7)
 5bc:	855a                	mv	a0,s6
 5be:	e4fff0ef          	jal	40c <printint>
        i += 1;
 5c2:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 5c4:	8ba6                	mv	s7,s1
      state = 0;
 5c6:	4981                	li	s3,0
 5c8:	b71d                	j	4ee <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 5ca:	008b8493          	addi	s1,s7,8
 5ce:	4681                	li	a3,0
 5d0:	4629                	li	a2,10
 5d2:	000bb583          	ld	a1,0(s7)
 5d6:	855a                	mv	a0,s6
 5d8:	e35ff0ef          	jal	40c <printint>
        i += 2;
 5dc:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 5de:	8ba6                	mv	s7,s1
      state = 0;
 5e0:	4981                	li	s3,0
        i += 2;
 5e2:	b731                	j	4ee <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 5e4:	008b8493          	addi	s1,s7,8
 5e8:	4681                	li	a3,0
 5ea:	4641                	li	a2,16
 5ec:	000be583          	lwu	a1,0(s7)
 5f0:	855a                	mv	a0,s6
 5f2:	e1bff0ef          	jal	40c <printint>
 5f6:	8ba6                	mv	s7,s1
      state = 0;
 5f8:	4981                	li	s3,0
 5fa:	bdd5                	j	4ee <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 5fc:	008b8493          	addi	s1,s7,8
 600:	4681                	li	a3,0
 602:	4641                	li	a2,16
 604:	000bb583          	ld	a1,0(s7)
 608:	855a                	mv	a0,s6
 60a:	e03ff0ef          	jal	40c <printint>
        i += 1;
 60e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 610:	8ba6                	mv	s7,s1
      state = 0;
 612:	4981                	li	s3,0
 614:	bde9                	j	4ee <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 616:	008b8493          	addi	s1,s7,8
 61a:	4681                	li	a3,0
 61c:	4641                	li	a2,16
 61e:	000bb583          	ld	a1,0(s7)
 622:	855a                	mv	a0,s6
 624:	de9ff0ef          	jal	40c <printint>
        i += 2;
 628:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 62a:	8ba6                	mv	s7,s1
      state = 0;
 62c:	4981                	li	s3,0
        i += 2;
 62e:	b5c1                	j	4ee <vprintf+0x44>
 630:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 632:	008b8793          	addi	a5,s7,8
 636:	8cbe                	mv	s9,a5
 638:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 63c:	03000593          	li	a1,48
 640:	855a                	mv	a0,s6
 642:	dadff0ef          	jal	3ee <putc>
  putc(fd, 'x');
 646:	07800593          	li	a1,120
 64a:	855a                	mv	a0,s6
 64c:	da3ff0ef          	jal	3ee <putc>
 650:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 652:	00000b97          	auipc	s7,0x0
 656:	326b8b93          	addi	s7,s7,806 # 978 <digits>
 65a:	03c9d793          	srli	a5,s3,0x3c
 65e:	97de                	add	a5,a5,s7
 660:	0007c583          	lbu	a1,0(a5)
 664:	855a                	mv	a0,s6
 666:	d89ff0ef          	jal	3ee <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 66a:	0992                	slli	s3,s3,0x4
 66c:	34fd                	addiw	s1,s1,-1
 66e:	f4f5                	bnez	s1,65a <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 670:	8be6                	mv	s7,s9
      state = 0;
 672:	4981                	li	s3,0
 674:	6ca2                	ld	s9,8(sp)
 676:	bda5                	j	4ee <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 678:	008b8493          	addi	s1,s7,8
 67c:	000bc583          	lbu	a1,0(s7)
 680:	855a                	mv	a0,s6
 682:	d6dff0ef          	jal	3ee <putc>
 686:	8ba6                	mv	s7,s1
      state = 0;
 688:	4981                	li	s3,0
 68a:	b595                	j	4ee <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 68c:	008b8993          	addi	s3,s7,8
 690:	000bb483          	ld	s1,0(s7)
 694:	cc91                	beqz	s1,6b0 <vprintf+0x206>
        for(; *s; s++)
 696:	0004c583          	lbu	a1,0(s1)
 69a:	c985                	beqz	a1,6ca <vprintf+0x220>
          putc(fd, *s);
 69c:	855a                	mv	a0,s6
 69e:	d51ff0ef          	jal	3ee <putc>
        for(; *s; s++)
 6a2:	0485                	addi	s1,s1,1
 6a4:	0004c583          	lbu	a1,0(s1)
 6a8:	f9f5                	bnez	a1,69c <vprintf+0x1f2>
        if((s = va_arg(ap, char*)) == 0)
 6aa:	8bce                	mv	s7,s3
      state = 0;
 6ac:	4981                	li	s3,0
 6ae:	b581                	j	4ee <vprintf+0x44>
          s = "(null)";
 6b0:	00000497          	auipc	s1,0x0
 6b4:	2c048493          	addi	s1,s1,704 # 970 <malloc+0x124>
        for(; *s; s++)
 6b8:	02800593          	li	a1,40
 6bc:	b7c5                	j	69c <vprintf+0x1f2>
        putc(fd, '%');
 6be:	85be                	mv	a1,a5
 6c0:	855a                	mv	a0,s6
 6c2:	d2dff0ef          	jal	3ee <putc>
      state = 0;
 6c6:	4981                	li	s3,0
 6c8:	b51d                	j	4ee <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 6ca:	8bce                	mv	s7,s3
      state = 0;
 6cc:	4981                	li	s3,0
 6ce:	b505                	j	4ee <vprintf+0x44>
 6d0:	6906                	ld	s2,64(sp)
 6d2:	79e2                	ld	s3,56(sp)
 6d4:	7a42                	ld	s4,48(sp)
 6d6:	7aa2                	ld	s5,40(sp)
 6d8:	7b02                	ld	s6,32(sp)
 6da:	6be2                	ld	s7,24(sp)
 6dc:	6c42                	ld	s8,16(sp)
    }
  }
}
 6de:	60e6                	ld	ra,88(sp)
 6e0:	6446                	ld	s0,80(sp)
 6e2:	64a6                	ld	s1,72(sp)
 6e4:	6125                	addi	sp,sp,96
 6e6:	8082                	ret
      if(c0 == 'd'){
 6e8:	06400713          	li	a4,100
 6ec:	e4e78fe3          	beq	a5,a4,54a <vprintf+0xa0>
      } else if(c0 == 'l' && c1 == 'd'){
 6f0:	f9478693          	addi	a3,a5,-108
 6f4:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 6f8:	85b2                	mv	a1,a2
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 6fa:	4701                	li	a4,0
      } else if(c0 == 'u'){
 6fc:	07500513          	li	a0,117
 700:	e8a78ce3          	beq	a5,a0,598 <vprintf+0xee>
      } else if(c0 == 'l' && c1 == 'u'){
 704:	f8b60513          	addi	a0,a2,-117
 708:	e119                	bnez	a0,70e <vprintf+0x264>
 70a:	ea0693e3          	bnez	a3,5b0 <vprintf+0x106>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 70e:	f8b58513          	addi	a0,a1,-117
 712:	e119                	bnez	a0,718 <vprintf+0x26e>
 714:	ea071be3          	bnez	a4,5ca <vprintf+0x120>
      } else if(c0 == 'x'){
 718:	07800513          	li	a0,120
 71c:	eca784e3          	beq	a5,a0,5e4 <vprintf+0x13a>
      } else if(c0 == 'l' && c1 == 'x'){
 720:	f8860613          	addi	a2,a2,-120
 724:	e219                	bnez	a2,72a <vprintf+0x280>
 726:	ec069be3          	bnez	a3,5fc <vprintf+0x152>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 72a:	f8858593          	addi	a1,a1,-120
 72e:	e199                	bnez	a1,734 <vprintf+0x28a>
 730:	ee0713e3          	bnez	a4,616 <vprintf+0x16c>
      } else if(c0 == 'p'){
 734:	07000713          	li	a4,112
 738:	eee78ce3          	beq	a5,a4,630 <vprintf+0x186>
      } else if(c0 == 'c'){
 73c:	06300713          	li	a4,99
 740:	f2e78ce3          	beq	a5,a4,678 <vprintf+0x1ce>
      } else if(c0 == 's'){
 744:	07300713          	li	a4,115
 748:	f4e782e3          	beq	a5,a4,68c <vprintf+0x1e2>
      } else if(c0 == '%'){
 74c:	02500713          	li	a4,37
 750:	f6e787e3          	beq	a5,a4,6be <vprintf+0x214>
        putc(fd, '%');
 754:	02500593          	li	a1,37
 758:	855a                	mv	a0,s6
 75a:	c95ff0ef          	jal	3ee <putc>
        putc(fd, c0);
 75e:	85a6                	mv	a1,s1
 760:	855a                	mv	a0,s6
 762:	c8dff0ef          	jal	3ee <putc>
      state = 0;
 766:	4981                	li	s3,0
 768:	b359                	j	4ee <vprintf+0x44>

000000000000076a <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 76a:	715d                	addi	sp,sp,-80
 76c:	ec06                	sd	ra,24(sp)
 76e:	e822                	sd	s0,16(sp)
 770:	1000                	addi	s0,sp,32
 772:	e010                	sd	a2,0(s0)
 774:	e414                	sd	a3,8(s0)
 776:	e818                	sd	a4,16(s0)
 778:	ec1c                	sd	a5,24(s0)
 77a:	03043023          	sd	a6,32(s0)
 77e:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 782:	8622                	mv	a2,s0
 784:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 788:	d23ff0ef          	jal	4aa <vprintf>
}
 78c:	60e2                	ld	ra,24(sp)
 78e:	6442                	ld	s0,16(sp)
 790:	6161                	addi	sp,sp,80
 792:	8082                	ret

0000000000000794 <printf>:

void
printf(const char *fmt, ...)
{
 794:	711d                	addi	sp,sp,-96
 796:	ec06                	sd	ra,24(sp)
 798:	e822                	sd	s0,16(sp)
 79a:	1000                	addi	s0,sp,32
 79c:	e40c                	sd	a1,8(s0)
 79e:	e810                	sd	a2,16(s0)
 7a0:	ec14                	sd	a3,24(s0)
 7a2:	f018                	sd	a4,32(s0)
 7a4:	f41c                	sd	a5,40(s0)
 7a6:	03043823          	sd	a6,48(s0)
 7aa:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 7ae:	00840613          	addi	a2,s0,8
 7b2:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 7b6:	85aa                	mv	a1,a0
 7b8:	4505                	li	a0,1
 7ba:	cf1ff0ef          	jal	4aa <vprintf>
}
 7be:	60e2                	ld	ra,24(sp)
 7c0:	6442                	ld	s0,16(sp)
 7c2:	6125                	addi	sp,sp,96
 7c4:	8082                	ret

00000000000007c6 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 7c6:	1141                	addi	sp,sp,-16
 7c8:	e406                	sd	ra,8(sp)
 7ca:	e022                	sd	s0,0(sp)
 7cc:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 7ce:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 7d2:	00001797          	auipc	a5,0x1
 7d6:	82e7b783          	ld	a5,-2002(a5) # 1000 <freep>
 7da:	a039                	j	7e8 <free+0x22>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 7dc:	6398                	ld	a4,0(a5)
 7de:	00e7e463          	bltu	a5,a4,7e6 <free+0x20>
 7e2:	00e6ea63          	bltu	a3,a4,7f6 <free+0x30>
{
 7e6:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 7e8:	fed7fae3          	bgeu	a5,a3,7dc <free+0x16>
 7ec:	6398                	ld	a4,0(a5)
 7ee:	00e6e463          	bltu	a3,a4,7f6 <free+0x30>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 7f2:	fee7eae3          	bltu	a5,a4,7e6 <free+0x20>
      break;
  if(bp + bp->s.size == p->s.ptr){
 7f6:	ff852583          	lw	a1,-8(a0)
 7fa:	6390                	ld	a2,0(a5)
 7fc:	02059813          	slli	a6,a1,0x20
 800:	01c85713          	srli	a4,a6,0x1c
 804:	9736                	add	a4,a4,a3
 806:	02e60563          	beq	a2,a4,830 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 80a:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
 80e:	4790                	lw	a2,8(a5)
 810:	02061593          	slli	a1,a2,0x20
 814:	01c5d713          	srli	a4,a1,0x1c
 818:	973e                	add	a4,a4,a5
 81a:	02e68263          	beq	a3,a4,83e <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 81e:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 820:	00000717          	auipc	a4,0x0
 824:	7ef73023          	sd	a5,2016(a4) # 1000 <freep>
}
 828:	60a2                	ld	ra,8(sp)
 82a:	6402                	ld	s0,0(sp)
 82c:	0141                	addi	sp,sp,16
 82e:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 830:	4618                	lw	a4,8(a2)
 832:	9f2d                	addw	a4,a4,a1
 834:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 838:	6398                	ld	a4,0(a5)
 83a:	6310                	ld	a2,0(a4)
 83c:	b7f9                	j	80a <free+0x44>
    p->s.size += bp->s.size;
 83e:	ff852703          	lw	a4,-8(a0)
 842:	9f31                	addw	a4,a4,a2
 844:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 846:	ff053683          	ld	a3,-16(a0)
 84a:	bfd1                	j	81e <free+0x58>

000000000000084c <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 84c:	7139                	addi	sp,sp,-64
 84e:	fc06                	sd	ra,56(sp)
 850:	f822                	sd	s0,48(sp)
 852:	f04a                	sd	s2,32(sp)
 854:	ec4e                	sd	s3,24(sp)
 856:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 858:	02051993          	slli	s3,a0,0x20
 85c:	0209d993          	srli	s3,s3,0x20
 860:	09bd                	addi	s3,s3,15
 862:	0049d993          	srli	s3,s3,0x4
 866:	2985                	addiw	s3,s3,1
 868:	894e                	mv	s2,s3
  if((prevp = freep) == 0){
 86a:	00000517          	auipc	a0,0x0
 86e:	79653503          	ld	a0,1942(a0) # 1000 <freep>
 872:	c905                	beqz	a0,8a2 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 874:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 876:	4798                	lw	a4,8(a5)
 878:	09377663          	bgeu	a4,s3,904 <malloc+0xb8>
 87c:	f426                	sd	s1,40(sp)
 87e:	e852                	sd	s4,16(sp)
 880:	e456                	sd	s5,8(sp)
 882:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 884:	8a4e                	mv	s4,s3
 886:	6705                	lui	a4,0x1
 888:	00e9f363          	bgeu	s3,a4,88e <malloc+0x42>
 88c:	6a05                	lui	s4,0x1
 88e:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 892:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 896:	00000497          	auipc	s1,0x0
 89a:	76a48493          	addi	s1,s1,1898 # 1000 <freep>
  if(p == SBRK_ERROR)
 89e:	5afd                	li	s5,-1
 8a0:	a83d                	j	8de <malloc+0x92>
 8a2:	f426                	sd	s1,40(sp)
 8a4:	e852                	sd	s4,16(sp)
 8a6:	e456                	sd	s5,8(sp)
 8a8:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 8aa:	00000797          	auipc	a5,0x0
 8ae:	76678793          	addi	a5,a5,1894 # 1010 <base>
 8b2:	00000717          	auipc	a4,0x0
 8b6:	74f73723          	sd	a5,1870(a4) # 1000 <freep>
 8ba:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 8bc:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 8c0:	b7d1                	j	884 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 8c2:	6398                	ld	a4,0(a5)
 8c4:	e118                	sd	a4,0(a0)
 8c6:	a899                	j	91c <malloc+0xd0>
  hp->s.size = nu;
 8c8:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 8cc:	0541                	addi	a0,a0,16
 8ce:	ef9ff0ef          	jal	7c6 <free>
  return freep;
 8d2:	6088                	ld	a0,0(s1)
      if((p = morecore(nunits)) == 0)
 8d4:	c125                	beqz	a0,934 <malloc+0xe8>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 8d6:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 8d8:	4798                	lw	a4,8(a5)
 8da:	03277163          	bgeu	a4,s2,8fc <malloc+0xb0>
    if(p == freep)
 8de:	6098                	ld	a4,0(s1)
 8e0:	853e                	mv	a0,a5
 8e2:	fef71ae3          	bne	a4,a5,8d6 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 8e6:	8552                	mv	a0,s4
 8e8:	9fbff0ef          	jal	2e2 <sbrk>
  if(p == SBRK_ERROR)
 8ec:	fd551ee3          	bne	a0,s5,8c8 <malloc+0x7c>
        return 0;
 8f0:	4501                	li	a0,0
 8f2:	74a2                	ld	s1,40(sp)
 8f4:	6a42                	ld	s4,16(sp)
 8f6:	6aa2                	ld	s5,8(sp)
 8f8:	6b02                	ld	s6,0(sp)
 8fa:	a03d                	j	928 <malloc+0xdc>
 8fc:	74a2                	ld	s1,40(sp)
 8fe:	6a42                	ld	s4,16(sp)
 900:	6aa2                	ld	s5,8(sp)
 902:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 904:	fae90fe3          	beq	s2,a4,8c2 <malloc+0x76>
        p->s.size -= nunits;
 908:	4137073b          	subw	a4,a4,s3
 90c:	c798                	sw	a4,8(a5)
        p += p->s.size;
 90e:	02071693          	slli	a3,a4,0x20
 912:	01c6d713          	srli	a4,a3,0x1c
 916:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 918:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 91c:	00000717          	auipc	a4,0x0
 920:	6ea73223          	sd	a0,1764(a4) # 1000 <freep>
      return (void*)(p + 1);
 924:	01078513          	addi	a0,a5,16
  }
}
 928:	70e2                	ld	ra,56(sp)
 92a:	7442                	ld	s0,48(sp)
 92c:	7902                	ld	s2,32(sp)
 92e:	69e2                	ld	s3,24(sp)
 930:	6121                	addi	sp,sp,64
 932:	8082                	ret
 934:	74a2                	ld	s1,40(sp)
 936:	6a42                	ld	s4,16(sp)
 938:	6aa2                	ld	s5,8(sp)
 93a:	6b02                	ld	s6,0(sp)
 93c:	b7f5                	j	928 <malloc+0xdc>

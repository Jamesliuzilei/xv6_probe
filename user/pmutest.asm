
user/_pmutest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:

#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int main() {
   0:	715d                	addi	sp,sp,-80
   2:	e486                	sd	ra,72(sp)
   4:	e0a2                	sd	s0,64(sp)
   6:	fc26                	sd	s1,56(sp)
   8:	f84a                	sd	s2,48(sp)
   a:	f44e                	sd	s3,40(sp)
   c:	f052                	sd	s4,32(sp)
   e:	ec56                	sd	s5,24(sp)
  10:	e85a                	sd	s6,16(sp)
  12:	e45e                	sd	s7,8(sp)
  14:	e062                	sd	s8,0(sp)
  16:	0880                	addi	s0,sp,80
    uint64 total_cycles = 0;
    uint64 total_instrs = 0;

    printf("Measuring performance over 200 repetitions of a simple loop...\n");
  18:	00001517          	auipc	a0,0x1
  1c:	9f850513          	addi	a0,a0,-1544 # a10 <malloc+0xfe>
  20:	03b000ef          	jal	85a <printf>
  24:	0c800a13          	li	s4,200

    for (int rep = 0; rep < 200; rep++) {
        uint64 c0 = pmuread(0);  // cycles
        uint64 i0 = pmuread(1);  // instructions retired
  28:	4a85                	li	s5,1
  2a:	3e800c13          	li	s8,1000
        uint64 i1 = pmuread(1);

        total_cycles = (c1 - c0);
        total_instrs = (i1 - i0);

        printf("%d, %lu, %lu\n", sum, total_cycles, total_instrs);
  2e:	0007ab37          	lui	s6,0x7a
  32:	f2cb0b13          	addi	s6,s6,-212 # 79f2c <base+0x78f1c>
  36:	00001b97          	auipc	s7,0x1
  3a:	a1ab8b93          	addi	s7,s7,-1510 # a50 <malloc+0x13e>
        uint64 c0 = pmuread(0);  // cycles
  3e:	4501                	li	a0,0
  40:	43c000ef          	jal	47c <pmuread>
  44:	84aa                	mv	s1,a0
        uint64 i0 = pmuread(1);  // instructions retired
  46:	8556                	mv	a0,s5
  48:	434000ef          	jal	47c <pmuread>
  4c:	89aa                	mv	s3,a0
  4e:	87e2                	mv	a5,s8
        for (int i = 0; i < 1000; i++) sum += i;
  50:	37fd                	addiw	a5,a5,-1
  52:	fffd                	bnez	a5,50 <main+0x50>
        uint64 c1 = pmuread(0);
  54:	4501                	li	a0,0
  56:	426000ef          	jal	47c <pmuread>
  5a:	892a                	mv	s2,a0
        uint64 i1 = pmuread(1);
  5c:	8556                	mv	a0,s5
  5e:	41e000ef          	jal	47c <pmuread>
        printf("%d, %lu, %lu\n", sum, total_cycles, total_instrs);
  62:	413506b3          	sub	a3,a0,s3
  66:	40990633          	sub	a2,s2,s1
  6a:	85da                	mv	a1,s6
  6c:	855e                	mv	a0,s7
  6e:	7ec000ef          	jal	85a <printf>
    for (int rep = 0; rep < 200; rep++) {
  72:	3a7d                	addiw	s4,s4,-1
  74:	fc0a15e3          	bnez	s4,3e <main+0x3e>
    }

    printf("Measuring performance over 200 increasing workloads.\n");
  78:	00001517          	auipc	a0,0x1
  7c:	9e850513          	addi	a0,a0,-1560 # a60 <malloc+0x14e>
  80:	7da000ef          	jal	85a <printf>

    for (int size = 1000; size <= 200000; size += 1000) {
  84:	3e800913          	li	s2,1000
        uint64 c0 = pmuread(0);  // cycles
        uint64 i0 = pmuread(1);  // instructions retired
  88:	4a85                	li	s5,1
        uint64 i1 = pmuread(1);

        total_cycles = (c1 - c0);
        total_instrs = (i1 - i0);

        printf("%d, %d, %lu, %lu\n", sum, size, total_cycles, total_instrs);
  8a:	00001b97          	auipc	s7,0x1
  8e:	a0eb8b93          	addi	s7,s7,-1522 # a98 <malloc+0x186>
    for (int size = 1000; size <= 200000; size += 1000) {
  92:	00031b37          	lui	s6,0x31
  96:	128b0b13          	addi	s6,s6,296 # 31128 <base+0x30118>
  9a:	a01d                	j	c0 <main+0xc0>
        uint64 c1 = pmuread(0);
  9c:	4501                	li	a0,0
  9e:	3de000ef          	jal	47c <pmuread>
  a2:	84aa                	mv	s1,a0
        uint64 i1 = pmuread(1);
  a4:	8556                	mv	a0,s5
  a6:	3d6000ef          	jal	47c <pmuread>
        printf("%d, %d, %lu, %lu\n", sum, size, total_cycles, total_instrs);
  aa:	41850733          	sub	a4,a0,s8
  ae:	413486b3          	sub	a3,s1,s3
  b2:	864a                	mv	a2,s2
  b4:	4581                	li	a1,0
  b6:	855e                	mv	a0,s7
  b8:	7a2000ef          	jal	85a <printf>
    for (int size = 1000; size <= 200000; size += 1000) {
  bc:	3e89091b          	addiw	s2,s2,1000
        uint64 c0 = pmuread(0);  // cycles
  c0:	4501                	li	a0,0
  c2:	3ba000ef          	jal	47c <pmuread>
  c6:	89aa                	mv	s3,a0
        uint64 i0 = pmuread(1);  // instructions retired
  c8:	8556                	mv	a0,s5
  ca:	3b2000ef          	jal	47c <pmuread>
  ce:	8c2a                	mv	s8,a0
        for (int i = 0; i < size; i++) sum += i;
  d0:	fd2056e3          	blez	s2,9c <main+0x9c>
  d4:	4781                	li	a5,0
        int sum = 0;
  d6:	4701                	li	a4,0
        for (int i = 0; i < size; i++) sum += i;
  d8:	00f704bb          	addw	s1,a4,a5
  dc:	8726                	mv	a4,s1
  de:	2785                	addiw	a5,a5,1
  e0:	ff279ce3          	bne	a5,s2,d8 <main+0xd8>
        uint64 c1 = pmuread(0);
  e4:	4501                	li	a0,0
  e6:	396000ef          	jal	47c <pmuread>
  ea:	8a2a                	mv	s4,a0
        uint64 i1 = pmuread(1);
  ec:	8556                	mv	a0,s5
  ee:	38e000ef          	jal	47c <pmuread>
        printf("%d, %d, %lu, %lu\n", sum, size, total_cycles, total_instrs);
  f2:	41850733          	sub	a4,a0,s8
  f6:	413a06b3          	sub	a3,s4,s3
  fa:	864a                	mv	a2,s2
  fc:	85a6                	mv	a1,s1
  fe:	855e                	mv	a0,s7
 100:	75a000ef          	jal	85a <printf>
    for (int size = 1000; size <= 200000; size += 1000) {
 104:	3e89091b          	addiw	s2,s2,1000
 108:	fb691ce3          	bne	s2,s6,c0 <main+0xc0>
    }

    return 0;

}
 10c:	4501                	li	a0,0
 10e:	60a6                	ld	ra,72(sp)
 110:	6406                	ld	s0,64(sp)
 112:	74e2                	ld	s1,56(sp)
 114:	7942                	ld	s2,48(sp)
 116:	79a2                	ld	s3,40(sp)
 118:	7a02                	ld	s4,32(sp)
 11a:	6ae2                	ld	s5,24(sp)
 11c:	6b42                	ld	s6,16(sp)
 11e:	6ba2                	ld	s7,8(sp)
 120:	6c02                	ld	s8,0(sp)
 122:	6161                	addi	sp,sp,80
 124:	8082                	ret

0000000000000126 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 126:	1141                	addi	sp,sp,-16
 128:	e406                	sd	ra,8(sp)
 12a:	e022                	sd	s0,0(sp)
 12c:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 12e:	ed3ff0ef          	jal	0 <main>
  exit(r);
 132:	2aa000ef          	jal	3dc <exit>

0000000000000136 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 136:	1141                	addi	sp,sp,-16
 138:	e406                	sd	ra,8(sp)
 13a:	e022                	sd	s0,0(sp)
 13c:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 13e:	87aa                	mv	a5,a0
 140:	0585                	addi	a1,a1,1
 142:	0785                	addi	a5,a5,1
 144:	fff5c703          	lbu	a4,-1(a1)
 148:	fee78fa3          	sb	a4,-1(a5)
 14c:	fb75                	bnez	a4,140 <strcpy+0xa>
    ;
  return os;
}
 14e:	60a2                	ld	ra,8(sp)
 150:	6402                	ld	s0,0(sp)
 152:	0141                	addi	sp,sp,16
 154:	8082                	ret

0000000000000156 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 156:	1141                	addi	sp,sp,-16
 158:	e406                	sd	ra,8(sp)
 15a:	e022                	sd	s0,0(sp)
 15c:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 15e:	00054783          	lbu	a5,0(a0)
 162:	cb91                	beqz	a5,176 <strcmp+0x20>
 164:	0005c703          	lbu	a4,0(a1)
 168:	00f71763          	bne	a4,a5,176 <strcmp+0x20>
    p++, q++;
 16c:	0505                	addi	a0,a0,1
 16e:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 170:	00054783          	lbu	a5,0(a0)
 174:	fbe5                	bnez	a5,164 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 176:	0005c503          	lbu	a0,0(a1)
}
 17a:	40a7853b          	subw	a0,a5,a0
 17e:	60a2                	ld	ra,8(sp)
 180:	6402                	ld	s0,0(sp)
 182:	0141                	addi	sp,sp,16
 184:	8082                	ret

0000000000000186 <strlen>:

uint
strlen(const char *s)
{
 186:	1141                	addi	sp,sp,-16
 188:	e406                	sd	ra,8(sp)
 18a:	e022                	sd	s0,0(sp)
 18c:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 18e:	00054783          	lbu	a5,0(a0)
 192:	cf91                	beqz	a5,1ae <strlen+0x28>
 194:	00150793          	addi	a5,a0,1
 198:	86be                	mv	a3,a5
 19a:	0785                	addi	a5,a5,1
 19c:	fff7c703          	lbu	a4,-1(a5)
 1a0:	ff65                	bnez	a4,198 <strlen+0x12>
 1a2:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 1a6:	60a2                	ld	ra,8(sp)
 1a8:	6402                	ld	s0,0(sp)
 1aa:	0141                	addi	sp,sp,16
 1ac:	8082                	ret
  for(n = 0; s[n]; n++)
 1ae:	4501                	li	a0,0
 1b0:	bfdd                	j	1a6 <strlen+0x20>

00000000000001b2 <memset>:

void*
memset(void *dst, int c, uint n)
{
 1b2:	1141                	addi	sp,sp,-16
 1b4:	e406                	sd	ra,8(sp)
 1b6:	e022                	sd	s0,0(sp)
 1b8:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 1ba:	ca19                	beqz	a2,1d0 <memset+0x1e>
 1bc:	87aa                	mv	a5,a0
 1be:	1602                	slli	a2,a2,0x20
 1c0:	9201                	srli	a2,a2,0x20
 1c2:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 1c6:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 1ca:	0785                	addi	a5,a5,1
 1cc:	fee79de3          	bne	a5,a4,1c6 <memset+0x14>
  }
  return dst;
}
 1d0:	60a2                	ld	ra,8(sp)
 1d2:	6402                	ld	s0,0(sp)
 1d4:	0141                	addi	sp,sp,16
 1d6:	8082                	ret

00000000000001d8 <strchr>:

char*
strchr(const char *s, char c)
{
 1d8:	1141                	addi	sp,sp,-16
 1da:	e406                	sd	ra,8(sp)
 1dc:	e022                	sd	s0,0(sp)
 1de:	0800                	addi	s0,sp,16
  for(; *s; s++)
 1e0:	00054783          	lbu	a5,0(a0)
 1e4:	cf81                	beqz	a5,1fc <strchr+0x24>
    if(*s == c)
 1e6:	00f58763          	beq	a1,a5,1f4 <strchr+0x1c>
  for(; *s; s++)
 1ea:	0505                	addi	a0,a0,1
 1ec:	00054783          	lbu	a5,0(a0)
 1f0:	fbfd                	bnez	a5,1e6 <strchr+0xe>
      return (char*)s;
  return 0;
 1f2:	4501                	li	a0,0
}
 1f4:	60a2                	ld	ra,8(sp)
 1f6:	6402                	ld	s0,0(sp)
 1f8:	0141                	addi	sp,sp,16
 1fa:	8082                	ret
  return 0;
 1fc:	4501                	li	a0,0
 1fe:	bfdd                	j	1f4 <strchr+0x1c>

0000000000000200 <gets>:

char*
gets(char *buf, int max)
{
 200:	711d                	addi	sp,sp,-96
 202:	ec86                	sd	ra,88(sp)
 204:	e8a2                	sd	s0,80(sp)
 206:	e4a6                	sd	s1,72(sp)
 208:	e0ca                	sd	s2,64(sp)
 20a:	fc4e                	sd	s3,56(sp)
 20c:	f852                	sd	s4,48(sp)
 20e:	f456                	sd	s5,40(sp)
 210:	f05a                	sd	s6,32(sp)
 212:	ec5e                	sd	s7,24(sp)
 214:	e862                	sd	s8,16(sp)
 216:	1080                	addi	s0,sp,96
 218:	8baa                	mv	s7,a0
 21a:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 21c:	892a                	mv	s2,a0
 21e:	4481                	li	s1,0
    cc = read(0, &c, 1);
 220:	faf40b13          	addi	s6,s0,-81
 224:	4a85                	li	s5,1
  for(i=0; i+1 < max; ){
 226:	8c26                	mv	s8,s1
 228:	0014899b          	addiw	s3,s1,1
 22c:	84ce                	mv	s1,s3
 22e:	0349d463          	bge	s3,s4,256 <gets+0x56>
    cc = read(0, &c, 1);
 232:	8656                	mv	a2,s5
 234:	85da                	mv	a1,s6
 236:	4501                	li	a0,0
 238:	1bc000ef          	jal	3f4 <read>
    if(cc < 1)
 23c:	00a05d63          	blez	a0,256 <gets+0x56>
      break;
    buf[i++] = c;
 240:	faf44783          	lbu	a5,-81(s0)
 244:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 248:	0905                	addi	s2,s2,1
 24a:	ff678713          	addi	a4,a5,-10
 24e:	c319                	beqz	a4,254 <gets+0x54>
 250:	17cd                	addi	a5,a5,-13
 252:	fbf1                	bnez	a5,226 <gets+0x26>
    buf[i++] = c;
 254:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 256:	9c5e                	add	s8,s8,s7
 258:	000c0023          	sb	zero,0(s8)
  return buf;
}
 25c:	855e                	mv	a0,s7
 25e:	60e6                	ld	ra,88(sp)
 260:	6446                	ld	s0,80(sp)
 262:	64a6                	ld	s1,72(sp)
 264:	6906                	ld	s2,64(sp)
 266:	79e2                	ld	s3,56(sp)
 268:	7a42                	ld	s4,48(sp)
 26a:	7aa2                	ld	s5,40(sp)
 26c:	7b02                	ld	s6,32(sp)
 26e:	6be2                	ld	s7,24(sp)
 270:	6c42                	ld	s8,16(sp)
 272:	6125                	addi	sp,sp,96
 274:	8082                	ret

0000000000000276 <stat>:

int
stat(const char *n, struct stat *st)
{
 276:	1101                	addi	sp,sp,-32
 278:	ec06                	sd	ra,24(sp)
 27a:	e822                	sd	s0,16(sp)
 27c:	e04a                	sd	s2,0(sp)
 27e:	1000                	addi	s0,sp,32
 280:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 282:	4581                	li	a1,0
 284:	198000ef          	jal	41c <open>
  if(fd < 0)
 288:	02054263          	bltz	a0,2ac <stat+0x36>
 28c:	e426                	sd	s1,8(sp)
 28e:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 290:	85ca                	mv	a1,s2
 292:	1a2000ef          	jal	434 <fstat>
 296:	892a                	mv	s2,a0
  close(fd);
 298:	8526                	mv	a0,s1
 29a:	16a000ef          	jal	404 <close>
  return r;
 29e:	64a2                	ld	s1,8(sp)
}
 2a0:	854a                	mv	a0,s2
 2a2:	60e2                	ld	ra,24(sp)
 2a4:	6442                	ld	s0,16(sp)
 2a6:	6902                	ld	s2,0(sp)
 2a8:	6105                	addi	sp,sp,32
 2aa:	8082                	ret
    return -1;
 2ac:	57fd                	li	a5,-1
 2ae:	893e                	mv	s2,a5
 2b0:	bfc5                	j	2a0 <stat+0x2a>

00000000000002b2 <atoi>:

int
atoi(const char *s)
{
 2b2:	1141                	addi	sp,sp,-16
 2b4:	e406                	sd	ra,8(sp)
 2b6:	e022                	sd	s0,0(sp)
 2b8:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 2ba:	00054683          	lbu	a3,0(a0)
 2be:	fd06879b          	addiw	a5,a3,-48
 2c2:	0ff7f793          	zext.b	a5,a5
 2c6:	4625                	li	a2,9
 2c8:	02f66963          	bltu	a2,a5,2fa <atoi+0x48>
 2cc:	872a                	mv	a4,a0
  n = 0;
 2ce:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 2d0:	0705                	addi	a4,a4,1
 2d2:	0025179b          	slliw	a5,a0,0x2
 2d6:	9fa9                	addw	a5,a5,a0
 2d8:	0017979b          	slliw	a5,a5,0x1
 2dc:	9fb5                	addw	a5,a5,a3
 2de:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 2e2:	00074683          	lbu	a3,0(a4)
 2e6:	fd06879b          	addiw	a5,a3,-48
 2ea:	0ff7f793          	zext.b	a5,a5
 2ee:	fef671e3          	bgeu	a2,a5,2d0 <atoi+0x1e>
  return n;
}
 2f2:	60a2                	ld	ra,8(sp)
 2f4:	6402                	ld	s0,0(sp)
 2f6:	0141                	addi	sp,sp,16
 2f8:	8082                	ret
  n = 0;
 2fa:	4501                	li	a0,0
 2fc:	bfdd                	j	2f2 <atoi+0x40>

00000000000002fe <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 2fe:	1141                	addi	sp,sp,-16
 300:	e406                	sd	ra,8(sp)
 302:	e022                	sd	s0,0(sp)
 304:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 306:	02b57563          	bgeu	a0,a1,330 <memmove+0x32>
    while(n-- > 0)
 30a:	00c05f63          	blez	a2,328 <memmove+0x2a>
 30e:	1602                	slli	a2,a2,0x20
 310:	9201                	srli	a2,a2,0x20
 312:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 316:	872a                	mv	a4,a0
      *dst++ = *src++;
 318:	0585                	addi	a1,a1,1
 31a:	0705                	addi	a4,a4,1
 31c:	fff5c683          	lbu	a3,-1(a1)
 320:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 324:	fee79ae3          	bne	a5,a4,318 <memmove+0x1a>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 328:	60a2                	ld	ra,8(sp)
 32a:	6402                	ld	s0,0(sp)
 32c:	0141                	addi	sp,sp,16
 32e:	8082                	ret
    while(n-- > 0)
 330:	fec05ce3          	blez	a2,328 <memmove+0x2a>
    dst += n;
 334:	00c50733          	add	a4,a0,a2
    src += n;
 338:	95b2                	add	a1,a1,a2
 33a:	fff6079b          	addiw	a5,a2,-1
 33e:	1782                	slli	a5,a5,0x20
 340:	9381                	srli	a5,a5,0x20
 342:	fff7c793          	not	a5,a5
 346:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 348:	15fd                	addi	a1,a1,-1
 34a:	177d                	addi	a4,a4,-1
 34c:	0005c683          	lbu	a3,0(a1)
 350:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 354:	fef71ae3          	bne	a4,a5,348 <memmove+0x4a>
 358:	bfc1                	j	328 <memmove+0x2a>

000000000000035a <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 35a:	1141                	addi	sp,sp,-16
 35c:	e406                	sd	ra,8(sp)
 35e:	e022                	sd	s0,0(sp)
 360:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 362:	c61d                	beqz	a2,390 <memcmp+0x36>
 364:	1602                	slli	a2,a2,0x20
 366:	9201                	srli	a2,a2,0x20
 368:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 36c:	00054783          	lbu	a5,0(a0)
 370:	0005c703          	lbu	a4,0(a1)
 374:	00e79863          	bne	a5,a4,384 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 378:	0505                	addi	a0,a0,1
    p2++;
 37a:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 37c:	fed518e3          	bne	a0,a3,36c <memcmp+0x12>
  }
  return 0;
 380:	4501                	li	a0,0
 382:	a019                	j	388 <memcmp+0x2e>
      return *p1 - *p2;
 384:	40e7853b          	subw	a0,a5,a4
}
 388:	60a2                	ld	ra,8(sp)
 38a:	6402                	ld	s0,0(sp)
 38c:	0141                	addi	sp,sp,16
 38e:	8082                	ret
  return 0;
 390:	4501                	li	a0,0
 392:	bfdd                	j	388 <memcmp+0x2e>

0000000000000394 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 394:	1141                	addi	sp,sp,-16
 396:	e406                	sd	ra,8(sp)
 398:	e022                	sd	s0,0(sp)
 39a:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 39c:	f63ff0ef          	jal	2fe <memmove>
}
 3a0:	60a2                	ld	ra,8(sp)
 3a2:	6402                	ld	s0,0(sp)
 3a4:	0141                	addi	sp,sp,16
 3a6:	8082                	ret

00000000000003a8 <sbrk>:

char *
sbrk(int n) {
 3a8:	1141                	addi	sp,sp,-16
 3aa:	e406                	sd	ra,8(sp)
 3ac:	e022                	sd	s0,0(sp)
 3ae:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 3b0:	4585                	li	a1,1
 3b2:	0b2000ef          	jal	464 <sys_sbrk>
}
 3b6:	60a2                	ld	ra,8(sp)
 3b8:	6402                	ld	s0,0(sp)
 3ba:	0141                	addi	sp,sp,16
 3bc:	8082                	ret

00000000000003be <sbrklazy>:

char *
sbrklazy(int n) {
 3be:	1141                	addi	sp,sp,-16
 3c0:	e406                	sd	ra,8(sp)
 3c2:	e022                	sd	s0,0(sp)
 3c4:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 3c6:	4589                	li	a1,2
 3c8:	09c000ef          	jal	464 <sys_sbrk>
}
 3cc:	60a2                	ld	ra,8(sp)
 3ce:	6402                	ld	s0,0(sp)
 3d0:	0141                	addi	sp,sp,16
 3d2:	8082                	ret

00000000000003d4 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 3d4:	4885                	li	a7,1
 ecall
 3d6:	00000073          	ecall
 ret
 3da:	8082                	ret

00000000000003dc <exit>:
.global exit
exit:
 li a7, SYS_exit
 3dc:	4889                	li	a7,2
 ecall
 3de:	00000073          	ecall
 ret
 3e2:	8082                	ret

00000000000003e4 <wait>:
.global wait
wait:
 li a7, SYS_wait
 3e4:	488d                	li	a7,3
 ecall
 3e6:	00000073          	ecall
 ret
 3ea:	8082                	ret

00000000000003ec <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 3ec:	4891                	li	a7,4
 ecall
 3ee:	00000073          	ecall
 ret
 3f2:	8082                	ret

00000000000003f4 <read>:
.global read
read:
 li a7, SYS_read
 3f4:	4895                	li	a7,5
 ecall
 3f6:	00000073          	ecall
 ret
 3fa:	8082                	ret

00000000000003fc <write>:
.global write
write:
 li a7, SYS_write
 3fc:	48c1                	li	a7,16
 ecall
 3fe:	00000073          	ecall
 ret
 402:	8082                	ret

0000000000000404 <close>:
.global close
close:
 li a7, SYS_close
 404:	48d5                	li	a7,21
 ecall
 406:	00000073          	ecall
 ret
 40a:	8082                	ret

000000000000040c <kill>:
.global kill
kill:
 li a7, SYS_kill
 40c:	4899                	li	a7,6
 ecall
 40e:	00000073          	ecall
 ret
 412:	8082                	ret

0000000000000414 <exec>:
.global exec
exec:
 li a7, SYS_exec
 414:	489d                	li	a7,7
 ecall
 416:	00000073          	ecall
 ret
 41a:	8082                	ret

000000000000041c <open>:
.global open
open:
 li a7, SYS_open
 41c:	48bd                	li	a7,15
 ecall
 41e:	00000073          	ecall
 ret
 422:	8082                	ret

0000000000000424 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 424:	48c5                	li	a7,17
 ecall
 426:	00000073          	ecall
 ret
 42a:	8082                	ret

000000000000042c <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 42c:	48c9                	li	a7,18
 ecall
 42e:	00000073          	ecall
 ret
 432:	8082                	ret

0000000000000434 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 434:	48a1                	li	a7,8
 ecall
 436:	00000073          	ecall
 ret
 43a:	8082                	ret

000000000000043c <link>:
.global link
link:
 li a7, SYS_link
 43c:	48cd                	li	a7,19
 ecall
 43e:	00000073          	ecall
 ret
 442:	8082                	ret

0000000000000444 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 444:	48d1                	li	a7,20
 ecall
 446:	00000073          	ecall
 ret
 44a:	8082                	ret

000000000000044c <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 44c:	48a5                	li	a7,9
 ecall
 44e:	00000073          	ecall
 ret
 452:	8082                	ret

0000000000000454 <dup>:
.global dup
dup:
 li a7, SYS_dup
 454:	48a9                	li	a7,10
 ecall
 456:	00000073          	ecall
 ret
 45a:	8082                	ret

000000000000045c <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 45c:	48ad                	li	a7,11
 ecall
 45e:	00000073          	ecall
 ret
 462:	8082                	ret

0000000000000464 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 464:	48b1                	li	a7,12
 ecall
 466:	00000073          	ecall
 ret
 46a:	8082                	ret

000000000000046c <pause>:
.global pause
pause:
 li a7, SYS_pause
 46c:	48b5                	li	a7,13
 ecall
 46e:	00000073          	ecall
 ret
 472:	8082                	ret

0000000000000474 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 474:	48b9                	li	a7,14
 ecall
 476:	00000073          	ecall
 ret
 47a:	8082                	ret

000000000000047c <pmuread>:
.global pmuread
pmuread:
 li a7, SYS_pmuread
 47c:	48d9                	li	a7,22
 ecall
 47e:	00000073          	ecall
 ret
 482:	8082                	ret

0000000000000484 <logset>:
.global logset
logset:
 li a7, SYS_logset
 484:	48dd                	li	a7,23
 ecall
 486:	00000073          	ecall
 ret
 48a:	8082                	ret

000000000000048c <logr>:
.global logr
logr:
 li a7, SYS_logr
 48c:	48e1                	li	a7,24
 ecall
 48e:	00000073          	ecall
 ret
 492:	8082                	ret

0000000000000494 <yield>:
.global yield
yield:
 li a7, SYS_yield
 494:	48e5                	li	a7,25
 ecall
 496:	00000073          	ecall
 ret
 49a:	8082                	ret

000000000000049c <lock_init>:
.global lock_init
lock_init:
 li a7, SYS_lock_init
 49c:	48e9                	li	a7,26
 ecall
 49e:	00000073          	ecall
 ret
 4a2:	8082                	ret

00000000000004a4 <lock_acquire>:
.global lock_acquire
lock_acquire:
 li a7, SYS_lock_acquire
 4a4:	48ed                	li	a7,27
 ecall
 4a6:	00000073          	ecall
 ret
 4aa:	8082                	ret

00000000000004ac <lock_release>:
.global lock_release
lock_release:
 li a7, SYS_lock_release
 4ac:	48f1                	li	a7,28
 ecall
 4ae:	00000073          	ecall
 ret
 4b2:	8082                	ret

00000000000004b4 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 4b4:	1101                	addi	sp,sp,-32
 4b6:	ec06                	sd	ra,24(sp)
 4b8:	e822                	sd	s0,16(sp)
 4ba:	1000                	addi	s0,sp,32
 4bc:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 4c0:	4605                	li	a2,1
 4c2:	fef40593          	addi	a1,s0,-17
 4c6:	f37ff0ef          	jal	3fc <write>
}
 4ca:	60e2                	ld	ra,24(sp)
 4cc:	6442                	ld	s0,16(sp)
 4ce:	6105                	addi	sp,sp,32
 4d0:	8082                	ret

00000000000004d2 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 4d2:	715d                	addi	sp,sp,-80
 4d4:	e486                	sd	ra,72(sp)
 4d6:	e0a2                	sd	s0,64(sp)
 4d8:	f84a                	sd	s2,48(sp)
 4da:	f44e                	sd	s3,40(sp)
 4dc:	0880                	addi	s0,sp,80
 4de:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 4e0:	c6d1                	beqz	a3,56c <printint+0x9a>
 4e2:	0805d563          	bgez	a1,56c <printint+0x9a>
    neg = 1;
    x = -xx;
 4e6:	40b005b3          	neg	a1,a1
    neg = 1;
 4ea:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 4ec:	fb840993          	addi	s3,s0,-72
  neg = 0;
 4f0:	86ce                	mv	a3,s3
  i = 0;
 4f2:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 4f4:	00000817          	auipc	a6,0x0
 4f8:	5c480813          	addi	a6,a6,1476 # ab8 <digits>
 4fc:	88ba                	mv	a7,a4
 4fe:	0017051b          	addiw	a0,a4,1
 502:	872a                	mv	a4,a0
 504:	02c5f7b3          	remu	a5,a1,a2
 508:	97c2                	add	a5,a5,a6
 50a:	0007c783          	lbu	a5,0(a5)
 50e:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 512:	87ae                	mv	a5,a1
 514:	02c5d5b3          	divu	a1,a1,a2
 518:	0685                	addi	a3,a3,1
 51a:	fec7f1e3          	bgeu	a5,a2,4fc <printint+0x2a>
  if(neg)
 51e:	00030c63          	beqz	t1,536 <printint+0x64>
    buf[i++] = '-';
 522:	fd050793          	addi	a5,a0,-48
 526:	00878533          	add	a0,a5,s0
 52a:	02d00793          	li	a5,45
 52e:	fef50423          	sb	a5,-24(a0)
 532:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
 536:	02e05563          	blez	a4,560 <printint+0x8e>
 53a:	fc26                	sd	s1,56(sp)
 53c:	377d                	addiw	a4,a4,-1
 53e:	00e984b3          	add	s1,s3,a4
 542:	19fd                	addi	s3,s3,-1
 544:	99ba                	add	s3,s3,a4
 546:	1702                	slli	a4,a4,0x20
 548:	9301                	srli	a4,a4,0x20
 54a:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 54e:	0004c583          	lbu	a1,0(s1)
 552:	854a                	mv	a0,s2
 554:	f61ff0ef          	jal	4b4 <putc>
  while(--i >= 0)
 558:	14fd                	addi	s1,s1,-1
 55a:	ff349ae3          	bne	s1,s3,54e <printint+0x7c>
 55e:	74e2                	ld	s1,56(sp)
}
 560:	60a6                	ld	ra,72(sp)
 562:	6406                	ld	s0,64(sp)
 564:	7942                	ld	s2,48(sp)
 566:	79a2                	ld	s3,40(sp)
 568:	6161                	addi	sp,sp,80
 56a:	8082                	ret
  neg = 0;
 56c:	4301                	li	t1,0
 56e:	bfbd                	j	4ec <printint+0x1a>

0000000000000570 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 570:	711d                	addi	sp,sp,-96
 572:	ec86                	sd	ra,88(sp)
 574:	e8a2                	sd	s0,80(sp)
 576:	e4a6                	sd	s1,72(sp)
 578:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 57a:	0005c483          	lbu	s1,0(a1)
 57e:	22048363          	beqz	s1,7a4 <vprintf+0x234>
 582:	e0ca                	sd	s2,64(sp)
 584:	fc4e                	sd	s3,56(sp)
 586:	f852                	sd	s4,48(sp)
 588:	f456                	sd	s5,40(sp)
 58a:	f05a                	sd	s6,32(sp)
 58c:	ec5e                	sd	s7,24(sp)
 58e:	e862                	sd	s8,16(sp)
 590:	8b2a                	mv	s6,a0
 592:	8a2e                	mv	s4,a1
 594:	8bb2                	mv	s7,a2
  state = 0;
 596:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 598:	4901                	li	s2,0
 59a:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 59c:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 5a0:	06400c13          	li	s8,100
 5a4:	a00d                	j	5c6 <vprintf+0x56>
        putc(fd, c0);
 5a6:	85a6                	mv	a1,s1
 5a8:	855a                	mv	a0,s6
 5aa:	f0bff0ef          	jal	4b4 <putc>
 5ae:	a019                	j	5b4 <vprintf+0x44>
    } else if(state == '%'){
 5b0:	03598363          	beq	s3,s5,5d6 <vprintf+0x66>
  for(i = 0; fmt[i]; i++){
 5b4:	0019079b          	addiw	a5,s2,1
 5b8:	893e                	mv	s2,a5
 5ba:	873e                	mv	a4,a5
 5bc:	97d2                	add	a5,a5,s4
 5be:	0007c483          	lbu	s1,0(a5)
 5c2:	1c048a63          	beqz	s1,796 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 5c6:	0004879b          	sext.w	a5,s1
    if(state == 0){
 5ca:	fe0993e3          	bnez	s3,5b0 <vprintf+0x40>
      if(c0 == '%'){
 5ce:	fd579ce3          	bne	a5,s5,5a6 <vprintf+0x36>
        state = '%';
 5d2:	89be                	mv	s3,a5
 5d4:	b7c5                	j	5b4 <vprintf+0x44>
      if(c0) c1 = fmt[i+1] & 0xff;
 5d6:	00ea06b3          	add	a3,s4,a4
 5da:	0016c603          	lbu	a2,1(a3)
      if(c1) c2 = fmt[i+2] & 0xff;
 5de:	1c060863          	beqz	a2,7ae <vprintf+0x23e>
      if(c0 == 'd'){
 5e2:	03878763          	beq	a5,s8,610 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 5e6:	f9478693          	addi	a3,a5,-108
 5ea:	0016b693          	seqz	a3,a3
 5ee:	f9c60593          	addi	a1,a2,-100
 5f2:	e99d                	bnez	a1,628 <vprintf+0xb8>
 5f4:	ca95                	beqz	a3,628 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 5f6:	008b8493          	addi	s1,s7,8
 5fa:	4685                	li	a3,1
 5fc:	4629                	li	a2,10
 5fe:	000bb583          	ld	a1,0(s7)
 602:	855a                	mv	a0,s6
 604:	ecfff0ef          	jal	4d2 <printint>
        i += 1;
 608:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 60a:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 60c:	4981                	li	s3,0
 60e:	b75d                	j	5b4 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 610:	008b8493          	addi	s1,s7,8
 614:	4685                	li	a3,1
 616:	4629                	li	a2,10
 618:	000ba583          	lw	a1,0(s7)
 61c:	855a                	mv	a0,s6
 61e:	eb5ff0ef          	jal	4d2 <printint>
 622:	8ba6                	mv	s7,s1
      state = 0;
 624:	4981                	li	s3,0
 626:	b779                	j	5b4 <vprintf+0x44>
      if(c1) c2 = fmt[i+2] & 0xff;
 628:	9752                	add	a4,a4,s4
 62a:	00274583          	lbu	a1,2(a4)
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 62e:	f9460713          	addi	a4,a2,-108
 632:	00173713          	seqz	a4,a4
 636:	8f75                	and	a4,a4,a3
 638:	f9c58513          	addi	a0,a1,-100
 63c:	18051363          	bnez	a0,7c2 <vprintf+0x252>
 640:	18070163          	beqz	a4,7c2 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 644:	008b8493          	addi	s1,s7,8
 648:	4685                	li	a3,1
 64a:	4629                	li	a2,10
 64c:	000bb583          	ld	a1,0(s7)
 650:	855a                	mv	a0,s6
 652:	e81ff0ef          	jal	4d2 <printint>
        i += 2;
 656:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 658:	8ba6                	mv	s7,s1
      state = 0;
 65a:	4981                	li	s3,0
        i += 2;
 65c:	bfa1                	j	5b4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 65e:	008b8493          	addi	s1,s7,8
 662:	4681                	li	a3,0
 664:	4629                	li	a2,10
 666:	000be583          	lwu	a1,0(s7)
 66a:	855a                	mv	a0,s6
 66c:	e67ff0ef          	jal	4d2 <printint>
 670:	8ba6                	mv	s7,s1
      state = 0;
 672:	4981                	li	s3,0
 674:	b781                	j	5b4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 676:	008b8493          	addi	s1,s7,8
 67a:	4681                	li	a3,0
 67c:	4629                	li	a2,10
 67e:	000bb583          	ld	a1,0(s7)
 682:	855a                	mv	a0,s6
 684:	e4fff0ef          	jal	4d2 <printint>
        i += 1;
 688:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 68a:	8ba6                	mv	s7,s1
      state = 0;
 68c:	4981                	li	s3,0
 68e:	b71d                	j	5b4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 690:	008b8493          	addi	s1,s7,8
 694:	4681                	li	a3,0
 696:	4629                	li	a2,10
 698:	000bb583          	ld	a1,0(s7)
 69c:	855a                	mv	a0,s6
 69e:	e35ff0ef          	jal	4d2 <printint>
        i += 2;
 6a2:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 6a4:	8ba6                	mv	s7,s1
      state = 0;
 6a6:	4981                	li	s3,0
        i += 2;
 6a8:	b731                	j	5b4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 6aa:	008b8493          	addi	s1,s7,8
 6ae:	4681                	li	a3,0
 6b0:	4641                	li	a2,16
 6b2:	000be583          	lwu	a1,0(s7)
 6b6:	855a                	mv	a0,s6
 6b8:	e1bff0ef          	jal	4d2 <printint>
 6bc:	8ba6                	mv	s7,s1
      state = 0;
 6be:	4981                	li	s3,0
 6c0:	bdd5                	j	5b4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 6c2:	008b8493          	addi	s1,s7,8
 6c6:	4681                	li	a3,0
 6c8:	4641                	li	a2,16
 6ca:	000bb583          	ld	a1,0(s7)
 6ce:	855a                	mv	a0,s6
 6d0:	e03ff0ef          	jal	4d2 <printint>
        i += 1;
 6d4:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 6d6:	8ba6                	mv	s7,s1
      state = 0;
 6d8:	4981                	li	s3,0
 6da:	bde9                	j	5b4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 6dc:	008b8493          	addi	s1,s7,8
 6e0:	4681                	li	a3,0
 6e2:	4641                	li	a2,16
 6e4:	000bb583          	ld	a1,0(s7)
 6e8:	855a                	mv	a0,s6
 6ea:	de9ff0ef          	jal	4d2 <printint>
        i += 2;
 6ee:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 6f0:	8ba6                	mv	s7,s1
      state = 0;
 6f2:	4981                	li	s3,0
        i += 2;
 6f4:	b5c1                	j	5b4 <vprintf+0x44>
 6f6:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 6f8:	008b8793          	addi	a5,s7,8
 6fc:	8cbe                	mv	s9,a5
 6fe:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 702:	03000593          	li	a1,48
 706:	855a                	mv	a0,s6
 708:	dadff0ef          	jal	4b4 <putc>
  putc(fd, 'x');
 70c:	07800593          	li	a1,120
 710:	855a                	mv	a0,s6
 712:	da3ff0ef          	jal	4b4 <putc>
 716:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 718:	00000b97          	auipc	s7,0x0
 71c:	3a0b8b93          	addi	s7,s7,928 # ab8 <digits>
 720:	03c9d793          	srli	a5,s3,0x3c
 724:	97de                	add	a5,a5,s7
 726:	0007c583          	lbu	a1,0(a5)
 72a:	855a                	mv	a0,s6
 72c:	d89ff0ef          	jal	4b4 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 730:	0992                	slli	s3,s3,0x4
 732:	34fd                	addiw	s1,s1,-1
 734:	f4f5                	bnez	s1,720 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 736:	8be6                	mv	s7,s9
      state = 0;
 738:	4981                	li	s3,0
 73a:	6ca2                	ld	s9,8(sp)
 73c:	bda5                	j	5b4 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 73e:	008b8493          	addi	s1,s7,8
 742:	000bc583          	lbu	a1,0(s7)
 746:	855a                	mv	a0,s6
 748:	d6dff0ef          	jal	4b4 <putc>
 74c:	8ba6                	mv	s7,s1
      state = 0;
 74e:	4981                	li	s3,0
 750:	b595                	j	5b4 <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 752:	008b8993          	addi	s3,s7,8
 756:	000bb483          	ld	s1,0(s7)
 75a:	cc91                	beqz	s1,776 <vprintf+0x206>
        for(; *s; s++)
 75c:	0004c583          	lbu	a1,0(s1)
 760:	c985                	beqz	a1,790 <vprintf+0x220>
          putc(fd, *s);
 762:	855a                	mv	a0,s6
 764:	d51ff0ef          	jal	4b4 <putc>
        for(; *s; s++)
 768:	0485                	addi	s1,s1,1
 76a:	0004c583          	lbu	a1,0(s1)
 76e:	f9f5                	bnez	a1,762 <vprintf+0x1f2>
        if((s = va_arg(ap, char*)) == 0)
 770:	8bce                	mv	s7,s3
      state = 0;
 772:	4981                	li	s3,0
 774:	b581                	j	5b4 <vprintf+0x44>
          s = "(null)";
 776:	00000497          	auipc	s1,0x0
 77a:	33a48493          	addi	s1,s1,826 # ab0 <malloc+0x19e>
        for(; *s; s++)
 77e:	02800593          	li	a1,40
 782:	b7c5                	j	762 <vprintf+0x1f2>
        putc(fd, '%');
 784:	85be                	mv	a1,a5
 786:	855a                	mv	a0,s6
 788:	d2dff0ef          	jal	4b4 <putc>
      state = 0;
 78c:	4981                	li	s3,0
 78e:	b51d                	j	5b4 <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 790:	8bce                	mv	s7,s3
      state = 0;
 792:	4981                	li	s3,0
 794:	b505                	j	5b4 <vprintf+0x44>
 796:	6906                	ld	s2,64(sp)
 798:	79e2                	ld	s3,56(sp)
 79a:	7a42                	ld	s4,48(sp)
 79c:	7aa2                	ld	s5,40(sp)
 79e:	7b02                	ld	s6,32(sp)
 7a0:	6be2                	ld	s7,24(sp)
 7a2:	6c42                	ld	s8,16(sp)
    }
  }
}
 7a4:	60e6                	ld	ra,88(sp)
 7a6:	6446                	ld	s0,80(sp)
 7a8:	64a6                	ld	s1,72(sp)
 7aa:	6125                	addi	sp,sp,96
 7ac:	8082                	ret
      if(c0 == 'd'){
 7ae:	06400713          	li	a4,100
 7b2:	e4e78fe3          	beq	a5,a4,610 <vprintf+0xa0>
      } else if(c0 == 'l' && c1 == 'd'){
 7b6:	f9478693          	addi	a3,a5,-108
 7ba:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 7be:	85b2                	mv	a1,a2
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 7c0:	4701                	li	a4,0
      } else if(c0 == 'u'){
 7c2:	07500513          	li	a0,117
 7c6:	e8a78ce3          	beq	a5,a0,65e <vprintf+0xee>
      } else if(c0 == 'l' && c1 == 'u'){
 7ca:	f8b60513          	addi	a0,a2,-117
 7ce:	e119                	bnez	a0,7d4 <vprintf+0x264>
 7d0:	ea0693e3          	bnez	a3,676 <vprintf+0x106>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 7d4:	f8b58513          	addi	a0,a1,-117
 7d8:	e119                	bnez	a0,7de <vprintf+0x26e>
 7da:	ea071be3          	bnez	a4,690 <vprintf+0x120>
      } else if(c0 == 'x'){
 7de:	07800513          	li	a0,120
 7e2:	eca784e3          	beq	a5,a0,6aa <vprintf+0x13a>
      } else if(c0 == 'l' && c1 == 'x'){
 7e6:	f8860613          	addi	a2,a2,-120
 7ea:	e219                	bnez	a2,7f0 <vprintf+0x280>
 7ec:	ec069be3          	bnez	a3,6c2 <vprintf+0x152>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 7f0:	f8858593          	addi	a1,a1,-120
 7f4:	e199                	bnez	a1,7fa <vprintf+0x28a>
 7f6:	ee0713e3          	bnez	a4,6dc <vprintf+0x16c>
      } else if(c0 == 'p'){
 7fa:	07000713          	li	a4,112
 7fe:	eee78ce3          	beq	a5,a4,6f6 <vprintf+0x186>
      } else if(c0 == 'c'){
 802:	06300713          	li	a4,99
 806:	f2e78ce3          	beq	a5,a4,73e <vprintf+0x1ce>
      } else if(c0 == 's'){
 80a:	07300713          	li	a4,115
 80e:	f4e782e3          	beq	a5,a4,752 <vprintf+0x1e2>
      } else if(c0 == '%'){
 812:	02500713          	li	a4,37
 816:	f6e787e3          	beq	a5,a4,784 <vprintf+0x214>
        putc(fd, '%');
 81a:	02500593          	li	a1,37
 81e:	855a                	mv	a0,s6
 820:	c95ff0ef          	jal	4b4 <putc>
        putc(fd, c0);
 824:	85a6                	mv	a1,s1
 826:	855a                	mv	a0,s6
 828:	c8dff0ef          	jal	4b4 <putc>
      state = 0;
 82c:	4981                	li	s3,0
 82e:	b359                	j	5b4 <vprintf+0x44>

0000000000000830 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 830:	715d                	addi	sp,sp,-80
 832:	ec06                	sd	ra,24(sp)
 834:	e822                	sd	s0,16(sp)
 836:	1000                	addi	s0,sp,32
 838:	e010                	sd	a2,0(s0)
 83a:	e414                	sd	a3,8(s0)
 83c:	e818                	sd	a4,16(s0)
 83e:	ec1c                	sd	a5,24(s0)
 840:	03043023          	sd	a6,32(s0)
 844:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 848:	8622                	mv	a2,s0
 84a:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 84e:	d23ff0ef          	jal	570 <vprintf>
}
 852:	60e2                	ld	ra,24(sp)
 854:	6442                	ld	s0,16(sp)
 856:	6161                	addi	sp,sp,80
 858:	8082                	ret

000000000000085a <printf>:

void
printf(const char *fmt, ...)
{
 85a:	711d                	addi	sp,sp,-96
 85c:	ec06                	sd	ra,24(sp)
 85e:	e822                	sd	s0,16(sp)
 860:	1000                	addi	s0,sp,32
 862:	e40c                	sd	a1,8(s0)
 864:	e810                	sd	a2,16(s0)
 866:	ec14                	sd	a3,24(s0)
 868:	f018                	sd	a4,32(s0)
 86a:	f41c                	sd	a5,40(s0)
 86c:	03043823          	sd	a6,48(s0)
 870:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 874:	00840613          	addi	a2,s0,8
 878:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 87c:	85aa                	mv	a1,a0
 87e:	4505                	li	a0,1
 880:	cf1ff0ef          	jal	570 <vprintf>
}
 884:	60e2                	ld	ra,24(sp)
 886:	6442                	ld	s0,16(sp)
 888:	6125                	addi	sp,sp,96
 88a:	8082                	ret

000000000000088c <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 88c:	1141                	addi	sp,sp,-16
 88e:	e406                	sd	ra,8(sp)
 890:	e022                	sd	s0,0(sp)
 892:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 894:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 898:	00000797          	auipc	a5,0x0
 89c:	7687b783          	ld	a5,1896(a5) # 1000 <freep>
 8a0:	a039                	j	8ae <free+0x22>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8a2:	6398                	ld	a4,0(a5)
 8a4:	00e7e463          	bltu	a5,a4,8ac <free+0x20>
 8a8:	00e6ea63          	bltu	a3,a4,8bc <free+0x30>
{
 8ac:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8ae:	fed7fae3          	bgeu	a5,a3,8a2 <free+0x16>
 8b2:	6398                	ld	a4,0(a5)
 8b4:	00e6e463          	bltu	a3,a4,8bc <free+0x30>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8b8:	fee7eae3          	bltu	a5,a4,8ac <free+0x20>
      break;
  if(bp + bp->s.size == p->s.ptr){
 8bc:	ff852583          	lw	a1,-8(a0)
 8c0:	6390                	ld	a2,0(a5)
 8c2:	02059813          	slli	a6,a1,0x20
 8c6:	01c85713          	srli	a4,a6,0x1c
 8ca:	9736                	add	a4,a4,a3
 8cc:	02e60563          	beq	a2,a4,8f6 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 8d0:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
 8d4:	4790                	lw	a2,8(a5)
 8d6:	02061593          	slli	a1,a2,0x20
 8da:	01c5d713          	srli	a4,a1,0x1c
 8de:	973e                	add	a4,a4,a5
 8e0:	02e68263          	beq	a3,a4,904 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 8e4:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 8e6:	00000717          	auipc	a4,0x0
 8ea:	70f73d23          	sd	a5,1818(a4) # 1000 <freep>
}
 8ee:	60a2                	ld	ra,8(sp)
 8f0:	6402                	ld	s0,0(sp)
 8f2:	0141                	addi	sp,sp,16
 8f4:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 8f6:	4618                	lw	a4,8(a2)
 8f8:	9f2d                	addw	a4,a4,a1
 8fa:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 8fe:	6398                	ld	a4,0(a5)
 900:	6310                	ld	a2,0(a4)
 902:	b7f9                	j	8d0 <free+0x44>
    p->s.size += bp->s.size;
 904:	ff852703          	lw	a4,-8(a0)
 908:	9f31                	addw	a4,a4,a2
 90a:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 90c:	ff053683          	ld	a3,-16(a0)
 910:	bfd1                	j	8e4 <free+0x58>

0000000000000912 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 912:	7139                	addi	sp,sp,-64
 914:	fc06                	sd	ra,56(sp)
 916:	f822                	sd	s0,48(sp)
 918:	f04a                	sd	s2,32(sp)
 91a:	ec4e                	sd	s3,24(sp)
 91c:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 91e:	02051993          	slli	s3,a0,0x20
 922:	0209d993          	srli	s3,s3,0x20
 926:	09bd                	addi	s3,s3,15
 928:	0049d993          	srli	s3,s3,0x4
 92c:	2985                	addiw	s3,s3,1
 92e:	894e                	mv	s2,s3
  if((prevp = freep) == 0){
 930:	00000517          	auipc	a0,0x0
 934:	6d053503          	ld	a0,1744(a0) # 1000 <freep>
 938:	c905                	beqz	a0,968 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 93a:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 93c:	4798                	lw	a4,8(a5)
 93e:	09377663          	bgeu	a4,s3,9ca <malloc+0xb8>
 942:	f426                	sd	s1,40(sp)
 944:	e852                	sd	s4,16(sp)
 946:	e456                	sd	s5,8(sp)
 948:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 94a:	8a4e                	mv	s4,s3
 94c:	6705                	lui	a4,0x1
 94e:	00e9f363          	bgeu	s3,a4,954 <malloc+0x42>
 952:	6a05                	lui	s4,0x1
 954:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 958:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 95c:	00000497          	auipc	s1,0x0
 960:	6a448493          	addi	s1,s1,1700 # 1000 <freep>
  if(p == SBRK_ERROR)
 964:	5afd                	li	s5,-1
 966:	a83d                	j	9a4 <malloc+0x92>
 968:	f426                	sd	s1,40(sp)
 96a:	e852                	sd	s4,16(sp)
 96c:	e456                	sd	s5,8(sp)
 96e:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 970:	00000797          	auipc	a5,0x0
 974:	6a078793          	addi	a5,a5,1696 # 1010 <base>
 978:	00000717          	auipc	a4,0x0
 97c:	68f73423          	sd	a5,1672(a4) # 1000 <freep>
 980:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 982:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 986:	b7d1                	j	94a <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 988:	6398                	ld	a4,0(a5)
 98a:	e118                	sd	a4,0(a0)
 98c:	a899                	j	9e2 <malloc+0xd0>
  hp->s.size = nu;
 98e:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 992:	0541                	addi	a0,a0,16
 994:	ef9ff0ef          	jal	88c <free>
  return freep;
 998:	6088                	ld	a0,0(s1)
      if((p = morecore(nunits)) == 0)
 99a:	c125                	beqz	a0,9fa <malloc+0xe8>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 99c:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 99e:	4798                	lw	a4,8(a5)
 9a0:	03277163          	bgeu	a4,s2,9c2 <malloc+0xb0>
    if(p == freep)
 9a4:	6098                	ld	a4,0(s1)
 9a6:	853e                	mv	a0,a5
 9a8:	fef71ae3          	bne	a4,a5,99c <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 9ac:	8552                	mv	a0,s4
 9ae:	9fbff0ef          	jal	3a8 <sbrk>
  if(p == SBRK_ERROR)
 9b2:	fd551ee3          	bne	a0,s5,98e <malloc+0x7c>
        return 0;
 9b6:	4501                	li	a0,0
 9b8:	74a2                	ld	s1,40(sp)
 9ba:	6a42                	ld	s4,16(sp)
 9bc:	6aa2                	ld	s5,8(sp)
 9be:	6b02                	ld	s6,0(sp)
 9c0:	a03d                	j	9ee <malloc+0xdc>
 9c2:	74a2                	ld	s1,40(sp)
 9c4:	6a42                	ld	s4,16(sp)
 9c6:	6aa2                	ld	s5,8(sp)
 9c8:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 9ca:	fae90fe3          	beq	s2,a4,988 <malloc+0x76>
        p->s.size -= nunits;
 9ce:	4137073b          	subw	a4,a4,s3
 9d2:	c798                	sw	a4,8(a5)
        p += p->s.size;
 9d4:	02071693          	slli	a3,a4,0x20
 9d8:	01c6d713          	srli	a4,a3,0x1c
 9dc:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 9de:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 9e2:	00000717          	auipc	a4,0x0
 9e6:	60a73f23          	sd	a0,1566(a4) # 1000 <freep>
      return (void*)(p + 1);
 9ea:	01078513          	addi	a0,a5,16
  }
}
 9ee:	70e2                	ld	ra,56(sp)
 9f0:	7442                	ld	s0,48(sp)
 9f2:	7902                	ld	s2,32(sp)
 9f4:	69e2                	ld	s3,24(sp)
 9f6:	6121                	addi	sp,sp,64
 9f8:	8082                	ret
 9fa:	74a2                	ld	s1,40(sp)
 9fc:	6a42                	ld	s4,16(sp)
 9fe:	6aa2                	ld	s5,8(sp)
 a00:	6b02                	ld	s6,0(sp)
 a02:	b7f5                	j	9ee <malloc+0xdc>

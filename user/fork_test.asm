
user/_fork_test:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <fork_tree>:

#define MAX_CHILD 2
#define MAX_DEPTH 2

void fork_tree(int depth) {
    if (depth == 0) return;
   0:	e111                	bnez	a0,4 <fork_tree+0x4>
   2:	8082                	ret
void fork_tree(int depth) {
   4:	7139                	addi	sp,sp,-64
   6:	fc06                	sd	ra,56(sp)
   8:	f822                	sd	s0,48(sp)
   a:	f426                	sd	s1,40(sp)
   c:	f04a                	sd	s2,32(sp)
   e:	ec4e                	sd	s3,24(sp)
  10:	e852                	sd	s4,16(sp)
  12:	e456                	sd	s5,8(sp)
  14:	0080                	addi	s0,sp,64
  16:	84aa                	mv	s1,a0
  18:	8aaa                	mv	s5,a0

    int parent_pid = getpid();
  1a:	3fc000ef          	jal	416 <getpid>
  1e:	89aa                	mv	s3,a0
    
    for (int i = 0; i < MAX_CHILD; i++) {
  20:	4901                	li	s2,0
            fork_tree(depth - 1);
            exit(0);
        } else {
            // Only parent prints
            lock_acquire();
            printf("Depth %d: PID %d forked child PID %d (child #%d)\n", 
  22:	478d                	li	a5,3
  24:	9f85                	subw	a5,a5,s1
  26:	8a3e                	mv	s4,a5
        int pid = fork();
  28:	366000ef          	jal	38e <fork>
  2c:	84aa                	mv	s1,a0
        if (pid < 0) {
  2e:	04054563          	bltz	a0,78 <fork_tree+0x78>
        if (pid == 0) {
  32:	c125                	beqz	a0,92 <fork_tree+0x92>
            lock_acquire();
  34:	42a000ef          	jal	45e <lock_acquire>
            printf("Depth %d: PID %d forked child PID %d (child #%d)\n", 
  38:	0019071b          	addiw	a4,s2,1
  3c:	86a6                	mv	a3,s1
  3e:	864e                	mv	a2,s3
  40:	85d2                	mv	a1,s4
  42:	00001517          	auipc	a0,0x1
  46:	9a650513          	addi	a0,a0,-1626 # 9e8 <malloc+0x11c>
  4a:	7ca000ef          	jal	814 <printf>
                   MAX_DEPTH - depth + 1, parent_pid, pid, i + 1);
            lock_release();
  4e:	418000ef          	jal	466 <lock_release>
    for (int i = 0; i < MAX_CHILD; i++) {
  52:	2905                	addiw	s2,s2,1
  54:	4789                	li	a5,2
  56:	fcf919e3          	bne	s2,a5,28 <fork_tree+0x28>
        }
    }

    // Parent waits for children
    for (int i = 0; i < MAX_CHILD; i++) {
        wait(0);
  5a:	4501                	li	a0,0
  5c:	342000ef          	jal	39e <wait>
  60:	4501                	li	a0,0
  62:	33c000ef          	jal	39e <wait>
    }
}
  66:	70e2                	ld	ra,56(sp)
  68:	7442                	ld	s0,48(sp)
  6a:	74a2                	ld	s1,40(sp)
  6c:	7902                	ld	s2,32(sp)
  6e:	69e2                	ld	s3,24(sp)
  70:	6a42                	ld	s4,16(sp)
  72:	6aa2                	ld	s5,8(sp)
  74:	6121                	addi	sp,sp,64
  76:	8082                	ret
            lock_acquire();
  78:	3e6000ef          	jal	45e <lock_acquire>
            printf("Fork failed at depth %d, i=%d\n", depth, i);
  7c:	864a                	mv	a2,s2
  7e:	85d6                	mv	a1,s5
  80:	00001517          	auipc	a0,0x1
  84:	94050513          	addi	a0,a0,-1728 # 9c0 <malloc+0xf4>
  88:	78c000ef          	jal	814 <printf>
            lock_release();
  8c:	3da000ef          	jal	466 <lock_release>
            continue;
  90:	b7c9                	j	52 <fork_tree+0x52>
            fork_tree(depth - 1);
  92:	fffa851b          	addiw	a0,s5,-1
  96:	f6bff0ef          	jal	0 <fork_tree>
            exit(0);
  9a:	4501                	li	a0,0
  9c:	2fa000ef          	jal	396 <exit>

00000000000000a0 <main>:

int main() {
  a0:	1141                	addi	sp,sp,-16
  a2:	e406                	sd	ra,8(sp)
  a4:	e022                	sd	s0,0(sp)
  a6:	0800                	addi	s0,sp,16
    lock_init();
  a8:	3ae000ef          	jal	456 <lock_init>
    lock_acquire();
  ac:	3b2000ef          	jal	45e <lock_acquire>
    printf("Starting fork test\n");
  b0:	00001517          	auipc	a0,0x1
  b4:	97050513          	addi	a0,a0,-1680 # a20 <malloc+0x154>
  b8:	75c000ef          	jal	814 <printf>
    lock_release();
  bc:	3aa000ef          	jal	466 <lock_release>

    fork_tree(MAX_DEPTH);
  c0:	4509                	li	a0,2
  c2:	f3fff0ef          	jal	0 <fork_tree>

    lock_acquire();
  c6:	398000ef          	jal	45e <lock_acquire>
    printf("Fork test done\n");
  ca:	00001517          	auipc	a0,0x1
  ce:	96e50513          	addi	a0,a0,-1682 # a38 <malloc+0x16c>
  d2:	742000ef          	jal	814 <printf>
    lock_release();
  d6:	390000ef          	jal	466 <lock_release>

    exit(0);
  da:	4501                	li	a0,0
  dc:	2ba000ef          	jal	396 <exit>

00000000000000e0 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
  e0:	1141                	addi	sp,sp,-16
  e2:	e406                	sd	ra,8(sp)
  e4:	e022                	sd	s0,0(sp)
  e6:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
  e8:	fb9ff0ef          	jal	a0 <main>
  exit(r);
  ec:	2aa000ef          	jal	396 <exit>

00000000000000f0 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
  f0:	1141                	addi	sp,sp,-16
  f2:	e406                	sd	ra,8(sp)
  f4:	e022                	sd	s0,0(sp)
  f6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
  f8:	87aa                	mv	a5,a0
  fa:	0585                	addi	a1,a1,1
  fc:	0785                	addi	a5,a5,1
  fe:	fff5c703          	lbu	a4,-1(a1)
 102:	fee78fa3          	sb	a4,-1(a5)
 106:	fb75                	bnez	a4,fa <strcpy+0xa>
    ;
  return os;
}
 108:	60a2                	ld	ra,8(sp)
 10a:	6402                	ld	s0,0(sp)
 10c:	0141                	addi	sp,sp,16
 10e:	8082                	ret

0000000000000110 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 110:	1141                	addi	sp,sp,-16
 112:	e406                	sd	ra,8(sp)
 114:	e022                	sd	s0,0(sp)
 116:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 118:	00054783          	lbu	a5,0(a0)
 11c:	cb91                	beqz	a5,130 <strcmp+0x20>
 11e:	0005c703          	lbu	a4,0(a1)
 122:	00f71763          	bne	a4,a5,130 <strcmp+0x20>
    p++, q++;
 126:	0505                	addi	a0,a0,1
 128:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 12a:	00054783          	lbu	a5,0(a0)
 12e:	fbe5                	bnez	a5,11e <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 130:	0005c503          	lbu	a0,0(a1)
}
 134:	40a7853b          	subw	a0,a5,a0
 138:	60a2                	ld	ra,8(sp)
 13a:	6402                	ld	s0,0(sp)
 13c:	0141                	addi	sp,sp,16
 13e:	8082                	ret

0000000000000140 <strlen>:

uint
strlen(const char *s)
{
 140:	1141                	addi	sp,sp,-16
 142:	e406                	sd	ra,8(sp)
 144:	e022                	sd	s0,0(sp)
 146:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 148:	00054783          	lbu	a5,0(a0)
 14c:	cf91                	beqz	a5,168 <strlen+0x28>
 14e:	00150793          	addi	a5,a0,1
 152:	86be                	mv	a3,a5
 154:	0785                	addi	a5,a5,1
 156:	fff7c703          	lbu	a4,-1(a5)
 15a:	ff65                	bnez	a4,152 <strlen+0x12>
 15c:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 160:	60a2                	ld	ra,8(sp)
 162:	6402                	ld	s0,0(sp)
 164:	0141                	addi	sp,sp,16
 166:	8082                	ret
  for(n = 0; s[n]; n++)
 168:	4501                	li	a0,0
 16a:	bfdd                	j	160 <strlen+0x20>

000000000000016c <memset>:

void*
memset(void *dst, int c, uint n)
{
 16c:	1141                	addi	sp,sp,-16
 16e:	e406                	sd	ra,8(sp)
 170:	e022                	sd	s0,0(sp)
 172:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 174:	ca19                	beqz	a2,18a <memset+0x1e>
 176:	87aa                	mv	a5,a0
 178:	1602                	slli	a2,a2,0x20
 17a:	9201                	srli	a2,a2,0x20
 17c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 180:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 184:	0785                	addi	a5,a5,1
 186:	fee79de3          	bne	a5,a4,180 <memset+0x14>
  }
  return dst;
}
 18a:	60a2                	ld	ra,8(sp)
 18c:	6402                	ld	s0,0(sp)
 18e:	0141                	addi	sp,sp,16
 190:	8082                	ret

0000000000000192 <strchr>:

char*
strchr(const char *s, char c)
{
 192:	1141                	addi	sp,sp,-16
 194:	e406                	sd	ra,8(sp)
 196:	e022                	sd	s0,0(sp)
 198:	0800                	addi	s0,sp,16
  for(; *s; s++)
 19a:	00054783          	lbu	a5,0(a0)
 19e:	cf81                	beqz	a5,1b6 <strchr+0x24>
    if(*s == c)
 1a0:	00f58763          	beq	a1,a5,1ae <strchr+0x1c>
  for(; *s; s++)
 1a4:	0505                	addi	a0,a0,1
 1a6:	00054783          	lbu	a5,0(a0)
 1aa:	fbfd                	bnez	a5,1a0 <strchr+0xe>
      return (char*)s;
  return 0;
 1ac:	4501                	li	a0,0
}
 1ae:	60a2                	ld	ra,8(sp)
 1b0:	6402                	ld	s0,0(sp)
 1b2:	0141                	addi	sp,sp,16
 1b4:	8082                	ret
  return 0;
 1b6:	4501                	li	a0,0
 1b8:	bfdd                	j	1ae <strchr+0x1c>

00000000000001ba <gets>:

char*
gets(char *buf, int max)
{
 1ba:	711d                	addi	sp,sp,-96
 1bc:	ec86                	sd	ra,88(sp)
 1be:	e8a2                	sd	s0,80(sp)
 1c0:	e4a6                	sd	s1,72(sp)
 1c2:	e0ca                	sd	s2,64(sp)
 1c4:	fc4e                	sd	s3,56(sp)
 1c6:	f852                	sd	s4,48(sp)
 1c8:	f456                	sd	s5,40(sp)
 1ca:	f05a                	sd	s6,32(sp)
 1cc:	ec5e                	sd	s7,24(sp)
 1ce:	e862                	sd	s8,16(sp)
 1d0:	1080                	addi	s0,sp,96
 1d2:	8baa                	mv	s7,a0
 1d4:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 1d6:	892a                	mv	s2,a0
 1d8:	4481                	li	s1,0
    cc = read(0, &c, 1);
 1da:	faf40b13          	addi	s6,s0,-81
 1de:	4a85                	li	s5,1
  for(i=0; i+1 < max; ){
 1e0:	8c26                	mv	s8,s1
 1e2:	0014899b          	addiw	s3,s1,1
 1e6:	84ce                	mv	s1,s3
 1e8:	0349d463          	bge	s3,s4,210 <gets+0x56>
    cc = read(0, &c, 1);
 1ec:	8656                	mv	a2,s5
 1ee:	85da                	mv	a1,s6
 1f0:	4501                	li	a0,0
 1f2:	1bc000ef          	jal	3ae <read>
    if(cc < 1)
 1f6:	00a05d63          	blez	a0,210 <gets+0x56>
      break;
    buf[i++] = c;
 1fa:	faf44783          	lbu	a5,-81(s0)
 1fe:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 202:	0905                	addi	s2,s2,1
 204:	ff678713          	addi	a4,a5,-10
 208:	c319                	beqz	a4,20e <gets+0x54>
 20a:	17cd                	addi	a5,a5,-13
 20c:	fbf1                	bnez	a5,1e0 <gets+0x26>
    buf[i++] = c;
 20e:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 210:	9c5e                	add	s8,s8,s7
 212:	000c0023          	sb	zero,0(s8)
  return buf;
}
 216:	855e                	mv	a0,s7
 218:	60e6                	ld	ra,88(sp)
 21a:	6446                	ld	s0,80(sp)
 21c:	64a6                	ld	s1,72(sp)
 21e:	6906                	ld	s2,64(sp)
 220:	79e2                	ld	s3,56(sp)
 222:	7a42                	ld	s4,48(sp)
 224:	7aa2                	ld	s5,40(sp)
 226:	7b02                	ld	s6,32(sp)
 228:	6be2                	ld	s7,24(sp)
 22a:	6c42                	ld	s8,16(sp)
 22c:	6125                	addi	sp,sp,96
 22e:	8082                	ret

0000000000000230 <stat>:

int
stat(const char *n, struct stat *st)
{
 230:	1101                	addi	sp,sp,-32
 232:	ec06                	sd	ra,24(sp)
 234:	e822                	sd	s0,16(sp)
 236:	e04a                	sd	s2,0(sp)
 238:	1000                	addi	s0,sp,32
 23a:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 23c:	4581                	li	a1,0
 23e:	198000ef          	jal	3d6 <open>
  if(fd < 0)
 242:	02054263          	bltz	a0,266 <stat+0x36>
 246:	e426                	sd	s1,8(sp)
 248:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 24a:	85ca                	mv	a1,s2
 24c:	1a2000ef          	jal	3ee <fstat>
 250:	892a                	mv	s2,a0
  close(fd);
 252:	8526                	mv	a0,s1
 254:	16a000ef          	jal	3be <close>
  return r;
 258:	64a2                	ld	s1,8(sp)
}
 25a:	854a                	mv	a0,s2
 25c:	60e2                	ld	ra,24(sp)
 25e:	6442                	ld	s0,16(sp)
 260:	6902                	ld	s2,0(sp)
 262:	6105                	addi	sp,sp,32
 264:	8082                	ret
    return -1;
 266:	57fd                	li	a5,-1
 268:	893e                	mv	s2,a5
 26a:	bfc5                	j	25a <stat+0x2a>

000000000000026c <atoi>:

int
atoi(const char *s)
{
 26c:	1141                	addi	sp,sp,-16
 26e:	e406                	sd	ra,8(sp)
 270:	e022                	sd	s0,0(sp)
 272:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 274:	00054683          	lbu	a3,0(a0)
 278:	fd06879b          	addiw	a5,a3,-48
 27c:	0ff7f793          	zext.b	a5,a5
 280:	4625                	li	a2,9
 282:	02f66963          	bltu	a2,a5,2b4 <atoi+0x48>
 286:	872a                	mv	a4,a0
  n = 0;
 288:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 28a:	0705                	addi	a4,a4,1
 28c:	0025179b          	slliw	a5,a0,0x2
 290:	9fa9                	addw	a5,a5,a0
 292:	0017979b          	slliw	a5,a5,0x1
 296:	9fb5                	addw	a5,a5,a3
 298:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 29c:	00074683          	lbu	a3,0(a4)
 2a0:	fd06879b          	addiw	a5,a3,-48
 2a4:	0ff7f793          	zext.b	a5,a5
 2a8:	fef671e3          	bgeu	a2,a5,28a <atoi+0x1e>
  return n;
}
 2ac:	60a2                	ld	ra,8(sp)
 2ae:	6402                	ld	s0,0(sp)
 2b0:	0141                	addi	sp,sp,16
 2b2:	8082                	ret
  n = 0;
 2b4:	4501                	li	a0,0
 2b6:	bfdd                	j	2ac <atoi+0x40>

00000000000002b8 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 2b8:	1141                	addi	sp,sp,-16
 2ba:	e406                	sd	ra,8(sp)
 2bc:	e022                	sd	s0,0(sp)
 2be:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 2c0:	02b57563          	bgeu	a0,a1,2ea <memmove+0x32>
    while(n-- > 0)
 2c4:	00c05f63          	blez	a2,2e2 <memmove+0x2a>
 2c8:	1602                	slli	a2,a2,0x20
 2ca:	9201                	srli	a2,a2,0x20
 2cc:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 2d0:	872a                	mv	a4,a0
      *dst++ = *src++;
 2d2:	0585                	addi	a1,a1,1
 2d4:	0705                	addi	a4,a4,1
 2d6:	fff5c683          	lbu	a3,-1(a1)
 2da:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 2de:	fee79ae3          	bne	a5,a4,2d2 <memmove+0x1a>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 2e2:	60a2                	ld	ra,8(sp)
 2e4:	6402                	ld	s0,0(sp)
 2e6:	0141                	addi	sp,sp,16
 2e8:	8082                	ret
    while(n-- > 0)
 2ea:	fec05ce3          	blez	a2,2e2 <memmove+0x2a>
    dst += n;
 2ee:	00c50733          	add	a4,a0,a2
    src += n;
 2f2:	95b2                	add	a1,a1,a2
 2f4:	fff6079b          	addiw	a5,a2,-1
 2f8:	1782                	slli	a5,a5,0x20
 2fa:	9381                	srli	a5,a5,0x20
 2fc:	fff7c793          	not	a5,a5
 300:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 302:	15fd                	addi	a1,a1,-1
 304:	177d                	addi	a4,a4,-1
 306:	0005c683          	lbu	a3,0(a1)
 30a:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 30e:	fef71ae3          	bne	a4,a5,302 <memmove+0x4a>
 312:	bfc1                	j	2e2 <memmove+0x2a>

0000000000000314 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 314:	1141                	addi	sp,sp,-16
 316:	e406                	sd	ra,8(sp)
 318:	e022                	sd	s0,0(sp)
 31a:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 31c:	c61d                	beqz	a2,34a <memcmp+0x36>
 31e:	1602                	slli	a2,a2,0x20
 320:	9201                	srli	a2,a2,0x20
 322:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 326:	00054783          	lbu	a5,0(a0)
 32a:	0005c703          	lbu	a4,0(a1)
 32e:	00e79863          	bne	a5,a4,33e <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 332:	0505                	addi	a0,a0,1
    p2++;
 334:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 336:	fed518e3          	bne	a0,a3,326 <memcmp+0x12>
  }
  return 0;
 33a:	4501                	li	a0,0
 33c:	a019                	j	342 <memcmp+0x2e>
      return *p1 - *p2;
 33e:	40e7853b          	subw	a0,a5,a4
}
 342:	60a2                	ld	ra,8(sp)
 344:	6402                	ld	s0,0(sp)
 346:	0141                	addi	sp,sp,16
 348:	8082                	ret
  return 0;
 34a:	4501                	li	a0,0
 34c:	bfdd                	j	342 <memcmp+0x2e>

000000000000034e <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 34e:	1141                	addi	sp,sp,-16
 350:	e406                	sd	ra,8(sp)
 352:	e022                	sd	s0,0(sp)
 354:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 356:	f63ff0ef          	jal	2b8 <memmove>
}
 35a:	60a2                	ld	ra,8(sp)
 35c:	6402                	ld	s0,0(sp)
 35e:	0141                	addi	sp,sp,16
 360:	8082                	ret

0000000000000362 <sbrk>:

char *
sbrk(int n) {
 362:	1141                	addi	sp,sp,-16
 364:	e406                	sd	ra,8(sp)
 366:	e022                	sd	s0,0(sp)
 368:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 36a:	4585                	li	a1,1
 36c:	0b2000ef          	jal	41e <sys_sbrk>
}
 370:	60a2                	ld	ra,8(sp)
 372:	6402                	ld	s0,0(sp)
 374:	0141                	addi	sp,sp,16
 376:	8082                	ret

0000000000000378 <sbrklazy>:

char *
sbrklazy(int n) {
 378:	1141                	addi	sp,sp,-16
 37a:	e406                	sd	ra,8(sp)
 37c:	e022                	sd	s0,0(sp)
 37e:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 380:	4589                	li	a1,2
 382:	09c000ef          	jal	41e <sys_sbrk>
}
 386:	60a2                	ld	ra,8(sp)
 388:	6402                	ld	s0,0(sp)
 38a:	0141                	addi	sp,sp,16
 38c:	8082                	ret

000000000000038e <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 38e:	4885                	li	a7,1
 ecall
 390:	00000073          	ecall
 ret
 394:	8082                	ret

0000000000000396 <exit>:
.global exit
exit:
 li a7, SYS_exit
 396:	4889                	li	a7,2
 ecall
 398:	00000073          	ecall
 ret
 39c:	8082                	ret

000000000000039e <wait>:
.global wait
wait:
 li a7, SYS_wait
 39e:	488d                	li	a7,3
 ecall
 3a0:	00000073          	ecall
 ret
 3a4:	8082                	ret

00000000000003a6 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 3a6:	4891                	li	a7,4
 ecall
 3a8:	00000073          	ecall
 ret
 3ac:	8082                	ret

00000000000003ae <read>:
.global read
read:
 li a7, SYS_read
 3ae:	4895                	li	a7,5
 ecall
 3b0:	00000073          	ecall
 ret
 3b4:	8082                	ret

00000000000003b6 <write>:
.global write
write:
 li a7, SYS_write
 3b6:	48c1                	li	a7,16
 ecall
 3b8:	00000073          	ecall
 ret
 3bc:	8082                	ret

00000000000003be <close>:
.global close
close:
 li a7, SYS_close
 3be:	48d5                	li	a7,21
 ecall
 3c0:	00000073          	ecall
 ret
 3c4:	8082                	ret

00000000000003c6 <kill>:
.global kill
kill:
 li a7, SYS_kill
 3c6:	4899                	li	a7,6
 ecall
 3c8:	00000073          	ecall
 ret
 3cc:	8082                	ret

00000000000003ce <exec>:
.global exec
exec:
 li a7, SYS_exec
 3ce:	489d                	li	a7,7
 ecall
 3d0:	00000073          	ecall
 ret
 3d4:	8082                	ret

00000000000003d6 <open>:
.global open
open:
 li a7, SYS_open
 3d6:	48bd                	li	a7,15
 ecall
 3d8:	00000073          	ecall
 ret
 3dc:	8082                	ret

00000000000003de <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 3de:	48c5                	li	a7,17
 ecall
 3e0:	00000073          	ecall
 ret
 3e4:	8082                	ret

00000000000003e6 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 3e6:	48c9                	li	a7,18
 ecall
 3e8:	00000073          	ecall
 ret
 3ec:	8082                	ret

00000000000003ee <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 3ee:	48a1                	li	a7,8
 ecall
 3f0:	00000073          	ecall
 ret
 3f4:	8082                	ret

00000000000003f6 <link>:
.global link
link:
 li a7, SYS_link
 3f6:	48cd                	li	a7,19
 ecall
 3f8:	00000073          	ecall
 ret
 3fc:	8082                	ret

00000000000003fe <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 3fe:	48d1                	li	a7,20
 ecall
 400:	00000073          	ecall
 ret
 404:	8082                	ret

0000000000000406 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 406:	48a5                	li	a7,9
 ecall
 408:	00000073          	ecall
 ret
 40c:	8082                	ret

000000000000040e <dup>:
.global dup
dup:
 li a7, SYS_dup
 40e:	48a9                	li	a7,10
 ecall
 410:	00000073          	ecall
 ret
 414:	8082                	ret

0000000000000416 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 416:	48ad                	li	a7,11
 ecall
 418:	00000073          	ecall
 ret
 41c:	8082                	ret

000000000000041e <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 41e:	48b1                	li	a7,12
 ecall
 420:	00000073          	ecall
 ret
 424:	8082                	ret

0000000000000426 <pause>:
.global pause
pause:
 li a7, SYS_pause
 426:	48b5                	li	a7,13
 ecall
 428:	00000073          	ecall
 ret
 42c:	8082                	ret

000000000000042e <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 42e:	48b9                	li	a7,14
 ecall
 430:	00000073          	ecall
 ret
 434:	8082                	ret

0000000000000436 <pmuread>:
.global pmuread
pmuread:
 li a7, SYS_pmuread
 436:	48d9                	li	a7,22
 ecall
 438:	00000073          	ecall
 ret
 43c:	8082                	ret

000000000000043e <logset>:
.global logset
logset:
 li a7, SYS_logset
 43e:	48dd                	li	a7,23
 ecall
 440:	00000073          	ecall
 ret
 444:	8082                	ret

0000000000000446 <logr>:
.global logr
logr:
 li a7, SYS_logr
 446:	48e1                	li	a7,24
 ecall
 448:	00000073          	ecall
 ret
 44c:	8082                	ret

000000000000044e <yield>:
.global yield
yield:
 li a7, SYS_yield
 44e:	48e5                	li	a7,25
 ecall
 450:	00000073          	ecall
 ret
 454:	8082                	ret

0000000000000456 <lock_init>:
.global lock_init
lock_init:
 li a7, SYS_lock_init
 456:	48e9                	li	a7,26
 ecall
 458:	00000073          	ecall
 ret
 45c:	8082                	ret

000000000000045e <lock_acquire>:
.global lock_acquire
lock_acquire:
 li a7, SYS_lock_acquire
 45e:	48ed                	li	a7,27
 ecall
 460:	00000073          	ecall
 ret
 464:	8082                	ret

0000000000000466 <lock_release>:
.global lock_release
lock_release:
 li a7, SYS_lock_release
 466:	48f1                	li	a7,28
 ecall
 468:	00000073          	ecall
 ret
 46c:	8082                	ret

000000000000046e <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 46e:	1101                	addi	sp,sp,-32
 470:	ec06                	sd	ra,24(sp)
 472:	e822                	sd	s0,16(sp)
 474:	1000                	addi	s0,sp,32
 476:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 47a:	4605                	li	a2,1
 47c:	fef40593          	addi	a1,s0,-17
 480:	f37ff0ef          	jal	3b6 <write>
}
 484:	60e2                	ld	ra,24(sp)
 486:	6442                	ld	s0,16(sp)
 488:	6105                	addi	sp,sp,32
 48a:	8082                	ret

000000000000048c <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 48c:	715d                	addi	sp,sp,-80
 48e:	e486                	sd	ra,72(sp)
 490:	e0a2                	sd	s0,64(sp)
 492:	f84a                	sd	s2,48(sp)
 494:	f44e                	sd	s3,40(sp)
 496:	0880                	addi	s0,sp,80
 498:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 49a:	c6d1                	beqz	a3,526 <printint+0x9a>
 49c:	0805d563          	bgez	a1,526 <printint+0x9a>
    neg = 1;
    x = -xx;
 4a0:	40b005b3          	neg	a1,a1
    neg = 1;
 4a4:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 4a6:	fb840993          	addi	s3,s0,-72
  neg = 0;
 4aa:	86ce                	mv	a3,s3
  i = 0;
 4ac:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 4ae:	00000817          	auipc	a6,0x0
 4b2:	5a280813          	addi	a6,a6,1442 # a50 <digits>
 4b6:	88ba                	mv	a7,a4
 4b8:	0017051b          	addiw	a0,a4,1
 4bc:	872a                	mv	a4,a0
 4be:	02c5f7b3          	remu	a5,a1,a2
 4c2:	97c2                	add	a5,a5,a6
 4c4:	0007c783          	lbu	a5,0(a5)
 4c8:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 4cc:	87ae                	mv	a5,a1
 4ce:	02c5d5b3          	divu	a1,a1,a2
 4d2:	0685                	addi	a3,a3,1
 4d4:	fec7f1e3          	bgeu	a5,a2,4b6 <printint+0x2a>
  if(neg)
 4d8:	00030c63          	beqz	t1,4f0 <printint+0x64>
    buf[i++] = '-';
 4dc:	fd050793          	addi	a5,a0,-48
 4e0:	00878533          	add	a0,a5,s0
 4e4:	02d00793          	li	a5,45
 4e8:	fef50423          	sb	a5,-24(a0)
 4ec:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
 4f0:	02e05563          	blez	a4,51a <printint+0x8e>
 4f4:	fc26                	sd	s1,56(sp)
 4f6:	377d                	addiw	a4,a4,-1
 4f8:	00e984b3          	add	s1,s3,a4
 4fc:	19fd                	addi	s3,s3,-1
 4fe:	99ba                	add	s3,s3,a4
 500:	1702                	slli	a4,a4,0x20
 502:	9301                	srli	a4,a4,0x20
 504:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 508:	0004c583          	lbu	a1,0(s1)
 50c:	854a                	mv	a0,s2
 50e:	f61ff0ef          	jal	46e <putc>
  while(--i >= 0)
 512:	14fd                	addi	s1,s1,-1
 514:	ff349ae3          	bne	s1,s3,508 <printint+0x7c>
 518:	74e2                	ld	s1,56(sp)
}
 51a:	60a6                	ld	ra,72(sp)
 51c:	6406                	ld	s0,64(sp)
 51e:	7942                	ld	s2,48(sp)
 520:	79a2                	ld	s3,40(sp)
 522:	6161                	addi	sp,sp,80
 524:	8082                	ret
  neg = 0;
 526:	4301                	li	t1,0
 528:	bfbd                	j	4a6 <printint+0x1a>

000000000000052a <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 52a:	711d                	addi	sp,sp,-96
 52c:	ec86                	sd	ra,88(sp)
 52e:	e8a2                	sd	s0,80(sp)
 530:	e4a6                	sd	s1,72(sp)
 532:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 534:	0005c483          	lbu	s1,0(a1)
 538:	22048363          	beqz	s1,75e <vprintf+0x234>
 53c:	e0ca                	sd	s2,64(sp)
 53e:	fc4e                	sd	s3,56(sp)
 540:	f852                	sd	s4,48(sp)
 542:	f456                	sd	s5,40(sp)
 544:	f05a                	sd	s6,32(sp)
 546:	ec5e                	sd	s7,24(sp)
 548:	e862                	sd	s8,16(sp)
 54a:	8b2a                	mv	s6,a0
 54c:	8a2e                	mv	s4,a1
 54e:	8bb2                	mv	s7,a2
  state = 0;
 550:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 552:	4901                	li	s2,0
 554:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 556:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 55a:	06400c13          	li	s8,100
 55e:	a00d                	j	580 <vprintf+0x56>
        putc(fd, c0);
 560:	85a6                	mv	a1,s1
 562:	855a                	mv	a0,s6
 564:	f0bff0ef          	jal	46e <putc>
 568:	a019                	j	56e <vprintf+0x44>
    } else if(state == '%'){
 56a:	03598363          	beq	s3,s5,590 <vprintf+0x66>
  for(i = 0; fmt[i]; i++){
 56e:	0019079b          	addiw	a5,s2,1
 572:	893e                	mv	s2,a5
 574:	873e                	mv	a4,a5
 576:	97d2                	add	a5,a5,s4
 578:	0007c483          	lbu	s1,0(a5)
 57c:	1c048a63          	beqz	s1,750 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 580:	0004879b          	sext.w	a5,s1
    if(state == 0){
 584:	fe0993e3          	bnez	s3,56a <vprintf+0x40>
      if(c0 == '%'){
 588:	fd579ce3          	bne	a5,s5,560 <vprintf+0x36>
        state = '%';
 58c:	89be                	mv	s3,a5
 58e:	b7c5                	j	56e <vprintf+0x44>
      if(c0) c1 = fmt[i+1] & 0xff;
 590:	00ea06b3          	add	a3,s4,a4
 594:	0016c603          	lbu	a2,1(a3)
      if(c1) c2 = fmt[i+2] & 0xff;
 598:	1c060863          	beqz	a2,768 <vprintf+0x23e>
      if(c0 == 'd'){
 59c:	03878763          	beq	a5,s8,5ca <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 5a0:	f9478693          	addi	a3,a5,-108
 5a4:	0016b693          	seqz	a3,a3
 5a8:	f9c60593          	addi	a1,a2,-100
 5ac:	e99d                	bnez	a1,5e2 <vprintf+0xb8>
 5ae:	ca95                	beqz	a3,5e2 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 5b0:	008b8493          	addi	s1,s7,8
 5b4:	4685                	li	a3,1
 5b6:	4629                	li	a2,10
 5b8:	000bb583          	ld	a1,0(s7)
 5bc:	855a                	mv	a0,s6
 5be:	ecfff0ef          	jal	48c <printint>
        i += 1;
 5c2:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 5c4:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 5c6:	4981                	li	s3,0
 5c8:	b75d                	j	56e <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 5ca:	008b8493          	addi	s1,s7,8
 5ce:	4685                	li	a3,1
 5d0:	4629                	li	a2,10
 5d2:	000ba583          	lw	a1,0(s7)
 5d6:	855a                	mv	a0,s6
 5d8:	eb5ff0ef          	jal	48c <printint>
 5dc:	8ba6                	mv	s7,s1
      state = 0;
 5de:	4981                	li	s3,0
 5e0:	b779                	j	56e <vprintf+0x44>
      if(c1) c2 = fmt[i+2] & 0xff;
 5e2:	9752                	add	a4,a4,s4
 5e4:	00274583          	lbu	a1,2(a4)
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 5e8:	f9460713          	addi	a4,a2,-108
 5ec:	00173713          	seqz	a4,a4
 5f0:	8f75                	and	a4,a4,a3
 5f2:	f9c58513          	addi	a0,a1,-100
 5f6:	18051363          	bnez	a0,77c <vprintf+0x252>
 5fa:	18070163          	beqz	a4,77c <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 5fe:	008b8493          	addi	s1,s7,8
 602:	4685                	li	a3,1
 604:	4629                	li	a2,10
 606:	000bb583          	ld	a1,0(s7)
 60a:	855a                	mv	a0,s6
 60c:	e81ff0ef          	jal	48c <printint>
        i += 2;
 610:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 612:	8ba6                	mv	s7,s1
      state = 0;
 614:	4981                	li	s3,0
        i += 2;
 616:	bfa1                	j	56e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 618:	008b8493          	addi	s1,s7,8
 61c:	4681                	li	a3,0
 61e:	4629                	li	a2,10
 620:	000be583          	lwu	a1,0(s7)
 624:	855a                	mv	a0,s6
 626:	e67ff0ef          	jal	48c <printint>
 62a:	8ba6                	mv	s7,s1
      state = 0;
 62c:	4981                	li	s3,0
 62e:	b781                	j	56e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 630:	008b8493          	addi	s1,s7,8
 634:	4681                	li	a3,0
 636:	4629                	li	a2,10
 638:	000bb583          	ld	a1,0(s7)
 63c:	855a                	mv	a0,s6
 63e:	e4fff0ef          	jal	48c <printint>
        i += 1;
 642:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 644:	8ba6                	mv	s7,s1
      state = 0;
 646:	4981                	li	s3,0
 648:	b71d                	j	56e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 64a:	008b8493          	addi	s1,s7,8
 64e:	4681                	li	a3,0
 650:	4629                	li	a2,10
 652:	000bb583          	ld	a1,0(s7)
 656:	855a                	mv	a0,s6
 658:	e35ff0ef          	jal	48c <printint>
        i += 2;
 65c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 65e:	8ba6                	mv	s7,s1
      state = 0;
 660:	4981                	li	s3,0
        i += 2;
 662:	b731                	j	56e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 664:	008b8493          	addi	s1,s7,8
 668:	4681                	li	a3,0
 66a:	4641                	li	a2,16
 66c:	000be583          	lwu	a1,0(s7)
 670:	855a                	mv	a0,s6
 672:	e1bff0ef          	jal	48c <printint>
 676:	8ba6                	mv	s7,s1
      state = 0;
 678:	4981                	li	s3,0
 67a:	bdd5                	j	56e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 67c:	008b8493          	addi	s1,s7,8
 680:	4681                	li	a3,0
 682:	4641                	li	a2,16
 684:	000bb583          	ld	a1,0(s7)
 688:	855a                	mv	a0,s6
 68a:	e03ff0ef          	jal	48c <printint>
        i += 1;
 68e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 690:	8ba6                	mv	s7,s1
      state = 0;
 692:	4981                	li	s3,0
 694:	bde9                	j	56e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 696:	008b8493          	addi	s1,s7,8
 69a:	4681                	li	a3,0
 69c:	4641                	li	a2,16
 69e:	000bb583          	ld	a1,0(s7)
 6a2:	855a                	mv	a0,s6
 6a4:	de9ff0ef          	jal	48c <printint>
        i += 2;
 6a8:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 6aa:	8ba6                	mv	s7,s1
      state = 0;
 6ac:	4981                	li	s3,0
        i += 2;
 6ae:	b5c1                	j	56e <vprintf+0x44>
 6b0:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 6b2:	008b8793          	addi	a5,s7,8
 6b6:	8cbe                	mv	s9,a5
 6b8:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 6bc:	03000593          	li	a1,48
 6c0:	855a                	mv	a0,s6
 6c2:	dadff0ef          	jal	46e <putc>
  putc(fd, 'x');
 6c6:	07800593          	li	a1,120
 6ca:	855a                	mv	a0,s6
 6cc:	da3ff0ef          	jal	46e <putc>
 6d0:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 6d2:	00000b97          	auipc	s7,0x0
 6d6:	37eb8b93          	addi	s7,s7,894 # a50 <digits>
 6da:	03c9d793          	srli	a5,s3,0x3c
 6de:	97de                	add	a5,a5,s7
 6e0:	0007c583          	lbu	a1,0(a5)
 6e4:	855a                	mv	a0,s6
 6e6:	d89ff0ef          	jal	46e <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 6ea:	0992                	slli	s3,s3,0x4
 6ec:	34fd                	addiw	s1,s1,-1
 6ee:	f4f5                	bnez	s1,6da <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 6f0:	8be6                	mv	s7,s9
      state = 0;
 6f2:	4981                	li	s3,0
 6f4:	6ca2                	ld	s9,8(sp)
 6f6:	bda5                	j	56e <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 6f8:	008b8493          	addi	s1,s7,8
 6fc:	000bc583          	lbu	a1,0(s7)
 700:	855a                	mv	a0,s6
 702:	d6dff0ef          	jal	46e <putc>
 706:	8ba6                	mv	s7,s1
      state = 0;
 708:	4981                	li	s3,0
 70a:	b595                	j	56e <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 70c:	008b8993          	addi	s3,s7,8
 710:	000bb483          	ld	s1,0(s7)
 714:	cc91                	beqz	s1,730 <vprintf+0x206>
        for(; *s; s++)
 716:	0004c583          	lbu	a1,0(s1)
 71a:	c985                	beqz	a1,74a <vprintf+0x220>
          putc(fd, *s);
 71c:	855a                	mv	a0,s6
 71e:	d51ff0ef          	jal	46e <putc>
        for(; *s; s++)
 722:	0485                	addi	s1,s1,1
 724:	0004c583          	lbu	a1,0(s1)
 728:	f9f5                	bnez	a1,71c <vprintf+0x1f2>
        if((s = va_arg(ap, char*)) == 0)
 72a:	8bce                	mv	s7,s3
      state = 0;
 72c:	4981                	li	s3,0
 72e:	b581                	j	56e <vprintf+0x44>
          s = "(null)";
 730:	00000497          	auipc	s1,0x0
 734:	31848493          	addi	s1,s1,792 # a48 <malloc+0x17c>
        for(; *s; s++)
 738:	02800593          	li	a1,40
 73c:	b7c5                	j	71c <vprintf+0x1f2>
        putc(fd, '%');
 73e:	85be                	mv	a1,a5
 740:	855a                	mv	a0,s6
 742:	d2dff0ef          	jal	46e <putc>
      state = 0;
 746:	4981                	li	s3,0
 748:	b51d                	j	56e <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 74a:	8bce                	mv	s7,s3
      state = 0;
 74c:	4981                	li	s3,0
 74e:	b505                	j	56e <vprintf+0x44>
 750:	6906                	ld	s2,64(sp)
 752:	79e2                	ld	s3,56(sp)
 754:	7a42                	ld	s4,48(sp)
 756:	7aa2                	ld	s5,40(sp)
 758:	7b02                	ld	s6,32(sp)
 75a:	6be2                	ld	s7,24(sp)
 75c:	6c42                	ld	s8,16(sp)
    }
  }
}
 75e:	60e6                	ld	ra,88(sp)
 760:	6446                	ld	s0,80(sp)
 762:	64a6                	ld	s1,72(sp)
 764:	6125                	addi	sp,sp,96
 766:	8082                	ret
      if(c0 == 'd'){
 768:	06400713          	li	a4,100
 76c:	e4e78fe3          	beq	a5,a4,5ca <vprintf+0xa0>
      } else if(c0 == 'l' && c1 == 'd'){
 770:	f9478693          	addi	a3,a5,-108
 774:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 778:	85b2                	mv	a1,a2
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 77a:	4701                	li	a4,0
      } else if(c0 == 'u'){
 77c:	07500513          	li	a0,117
 780:	e8a78ce3          	beq	a5,a0,618 <vprintf+0xee>
      } else if(c0 == 'l' && c1 == 'u'){
 784:	f8b60513          	addi	a0,a2,-117
 788:	e119                	bnez	a0,78e <vprintf+0x264>
 78a:	ea0693e3          	bnez	a3,630 <vprintf+0x106>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 78e:	f8b58513          	addi	a0,a1,-117
 792:	e119                	bnez	a0,798 <vprintf+0x26e>
 794:	ea071be3          	bnez	a4,64a <vprintf+0x120>
      } else if(c0 == 'x'){
 798:	07800513          	li	a0,120
 79c:	eca784e3          	beq	a5,a0,664 <vprintf+0x13a>
      } else if(c0 == 'l' && c1 == 'x'){
 7a0:	f8860613          	addi	a2,a2,-120
 7a4:	e219                	bnez	a2,7aa <vprintf+0x280>
 7a6:	ec069be3          	bnez	a3,67c <vprintf+0x152>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 7aa:	f8858593          	addi	a1,a1,-120
 7ae:	e199                	bnez	a1,7b4 <vprintf+0x28a>
 7b0:	ee0713e3          	bnez	a4,696 <vprintf+0x16c>
      } else if(c0 == 'p'){
 7b4:	07000713          	li	a4,112
 7b8:	eee78ce3          	beq	a5,a4,6b0 <vprintf+0x186>
      } else if(c0 == 'c'){
 7bc:	06300713          	li	a4,99
 7c0:	f2e78ce3          	beq	a5,a4,6f8 <vprintf+0x1ce>
      } else if(c0 == 's'){
 7c4:	07300713          	li	a4,115
 7c8:	f4e782e3          	beq	a5,a4,70c <vprintf+0x1e2>
      } else if(c0 == '%'){
 7cc:	02500713          	li	a4,37
 7d0:	f6e787e3          	beq	a5,a4,73e <vprintf+0x214>
        putc(fd, '%');
 7d4:	02500593          	li	a1,37
 7d8:	855a                	mv	a0,s6
 7da:	c95ff0ef          	jal	46e <putc>
        putc(fd, c0);
 7de:	85a6                	mv	a1,s1
 7e0:	855a                	mv	a0,s6
 7e2:	c8dff0ef          	jal	46e <putc>
      state = 0;
 7e6:	4981                	li	s3,0
 7e8:	b359                	j	56e <vprintf+0x44>

00000000000007ea <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 7ea:	715d                	addi	sp,sp,-80
 7ec:	ec06                	sd	ra,24(sp)
 7ee:	e822                	sd	s0,16(sp)
 7f0:	1000                	addi	s0,sp,32
 7f2:	e010                	sd	a2,0(s0)
 7f4:	e414                	sd	a3,8(s0)
 7f6:	e818                	sd	a4,16(s0)
 7f8:	ec1c                	sd	a5,24(s0)
 7fa:	03043023          	sd	a6,32(s0)
 7fe:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 802:	8622                	mv	a2,s0
 804:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 808:	d23ff0ef          	jal	52a <vprintf>
}
 80c:	60e2                	ld	ra,24(sp)
 80e:	6442                	ld	s0,16(sp)
 810:	6161                	addi	sp,sp,80
 812:	8082                	ret

0000000000000814 <printf>:

void
printf(const char *fmt, ...)
{
 814:	711d                	addi	sp,sp,-96
 816:	ec06                	sd	ra,24(sp)
 818:	e822                	sd	s0,16(sp)
 81a:	1000                	addi	s0,sp,32
 81c:	e40c                	sd	a1,8(s0)
 81e:	e810                	sd	a2,16(s0)
 820:	ec14                	sd	a3,24(s0)
 822:	f018                	sd	a4,32(s0)
 824:	f41c                	sd	a5,40(s0)
 826:	03043823          	sd	a6,48(s0)
 82a:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 82e:	00840613          	addi	a2,s0,8
 832:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 836:	85aa                	mv	a1,a0
 838:	4505                	li	a0,1
 83a:	cf1ff0ef          	jal	52a <vprintf>
}
 83e:	60e2                	ld	ra,24(sp)
 840:	6442                	ld	s0,16(sp)
 842:	6125                	addi	sp,sp,96
 844:	8082                	ret

0000000000000846 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 846:	1141                	addi	sp,sp,-16
 848:	e406                	sd	ra,8(sp)
 84a:	e022                	sd	s0,0(sp)
 84c:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 84e:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 852:	00000797          	auipc	a5,0x0
 856:	7ae7b783          	ld	a5,1966(a5) # 1000 <freep>
 85a:	a039                	j	868 <free+0x22>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 85c:	6398                	ld	a4,0(a5)
 85e:	00e7e463          	bltu	a5,a4,866 <free+0x20>
 862:	00e6ea63          	bltu	a3,a4,876 <free+0x30>
{
 866:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 868:	fed7fae3          	bgeu	a5,a3,85c <free+0x16>
 86c:	6398                	ld	a4,0(a5)
 86e:	00e6e463          	bltu	a3,a4,876 <free+0x30>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 872:	fee7eae3          	bltu	a5,a4,866 <free+0x20>
      break;
  if(bp + bp->s.size == p->s.ptr){
 876:	ff852583          	lw	a1,-8(a0)
 87a:	6390                	ld	a2,0(a5)
 87c:	02059813          	slli	a6,a1,0x20
 880:	01c85713          	srli	a4,a6,0x1c
 884:	9736                	add	a4,a4,a3
 886:	02e60563          	beq	a2,a4,8b0 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 88a:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
 88e:	4790                	lw	a2,8(a5)
 890:	02061593          	slli	a1,a2,0x20
 894:	01c5d713          	srli	a4,a1,0x1c
 898:	973e                	add	a4,a4,a5
 89a:	02e68263          	beq	a3,a4,8be <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 89e:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 8a0:	00000717          	auipc	a4,0x0
 8a4:	76f73023          	sd	a5,1888(a4) # 1000 <freep>
}
 8a8:	60a2                	ld	ra,8(sp)
 8aa:	6402                	ld	s0,0(sp)
 8ac:	0141                	addi	sp,sp,16
 8ae:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 8b0:	4618                	lw	a4,8(a2)
 8b2:	9f2d                	addw	a4,a4,a1
 8b4:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 8b8:	6398                	ld	a4,0(a5)
 8ba:	6310                	ld	a2,0(a4)
 8bc:	b7f9                	j	88a <free+0x44>
    p->s.size += bp->s.size;
 8be:	ff852703          	lw	a4,-8(a0)
 8c2:	9f31                	addw	a4,a4,a2
 8c4:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 8c6:	ff053683          	ld	a3,-16(a0)
 8ca:	bfd1                	j	89e <free+0x58>

00000000000008cc <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 8cc:	7139                	addi	sp,sp,-64
 8ce:	fc06                	sd	ra,56(sp)
 8d0:	f822                	sd	s0,48(sp)
 8d2:	f04a                	sd	s2,32(sp)
 8d4:	ec4e                	sd	s3,24(sp)
 8d6:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 8d8:	02051993          	slli	s3,a0,0x20
 8dc:	0209d993          	srli	s3,s3,0x20
 8e0:	09bd                	addi	s3,s3,15
 8e2:	0049d993          	srli	s3,s3,0x4
 8e6:	2985                	addiw	s3,s3,1
 8e8:	894e                	mv	s2,s3
  if((prevp = freep) == 0){
 8ea:	00000517          	auipc	a0,0x0
 8ee:	71653503          	ld	a0,1814(a0) # 1000 <freep>
 8f2:	c905                	beqz	a0,922 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 8f4:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 8f6:	4798                	lw	a4,8(a5)
 8f8:	09377663          	bgeu	a4,s3,984 <malloc+0xb8>
 8fc:	f426                	sd	s1,40(sp)
 8fe:	e852                	sd	s4,16(sp)
 900:	e456                	sd	s5,8(sp)
 902:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 904:	8a4e                	mv	s4,s3
 906:	6705                	lui	a4,0x1
 908:	00e9f363          	bgeu	s3,a4,90e <malloc+0x42>
 90c:	6a05                	lui	s4,0x1
 90e:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 912:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 916:	00000497          	auipc	s1,0x0
 91a:	6ea48493          	addi	s1,s1,1770 # 1000 <freep>
  if(p == SBRK_ERROR)
 91e:	5afd                	li	s5,-1
 920:	a83d                	j	95e <malloc+0x92>
 922:	f426                	sd	s1,40(sp)
 924:	e852                	sd	s4,16(sp)
 926:	e456                	sd	s5,8(sp)
 928:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 92a:	00000797          	auipc	a5,0x0
 92e:	6e678793          	addi	a5,a5,1766 # 1010 <base>
 932:	00000717          	auipc	a4,0x0
 936:	6cf73723          	sd	a5,1742(a4) # 1000 <freep>
 93a:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 93c:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 940:	b7d1                	j	904 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 942:	6398                	ld	a4,0(a5)
 944:	e118                	sd	a4,0(a0)
 946:	a899                	j	99c <malloc+0xd0>
  hp->s.size = nu;
 948:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 94c:	0541                	addi	a0,a0,16
 94e:	ef9ff0ef          	jal	846 <free>
  return freep;
 952:	6088                	ld	a0,0(s1)
      if((p = morecore(nunits)) == 0)
 954:	c125                	beqz	a0,9b4 <malloc+0xe8>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 956:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 958:	4798                	lw	a4,8(a5)
 95a:	03277163          	bgeu	a4,s2,97c <malloc+0xb0>
    if(p == freep)
 95e:	6098                	ld	a4,0(s1)
 960:	853e                	mv	a0,a5
 962:	fef71ae3          	bne	a4,a5,956 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 966:	8552                	mv	a0,s4
 968:	9fbff0ef          	jal	362 <sbrk>
  if(p == SBRK_ERROR)
 96c:	fd551ee3          	bne	a0,s5,948 <malloc+0x7c>
        return 0;
 970:	4501                	li	a0,0
 972:	74a2                	ld	s1,40(sp)
 974:	6a42                	ld	s4,16(sp)
 976:	6aa2                	ld	s5,8(sp)
 978:	6b02                	ld	s6,0(sp)
 97a:	a03d                	j	9a8 <malloc+0xdc>
 97c:	74a2                	ld	s1,40(sp)
 97e:	6a42                	ld	s4,16(sp)
 980:	6aa2                	ld	s5,8(sp)
 982:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 984:	fae90fe3          	beq	s2,a4,942 <malloc+0x76>
        p->s.size -= nunits;
 988:	4137073b          	subw	a4,a4,s3
 98c:	c798                	sw	a4,8(a5)
        p += p->s.size;
 98e:	02071693          	slli	a3,a4,0x20
 992:	01c6d713          	srli	a4,a3,0x1c
 996:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 998:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 99c:	00000717          	auipc	a4,0x0
 9a0:	66a73223          	sd	a0,1636(a4) # 1000 <freep>
      return (void*)(p + 1);
 9a4:	01078513          	addi	a0,a5,16
  }
}
 9a8:	70e2                	ld	ra,56(sp)
 9aa:	7442                	ld	s0,48(sp)
 9ac:	7902                	ld	s2,32(sp)
 9ae:	69e2                	ld	s3,24(sp)
 9b0:	6121                	addi	sp,sp,64
 9b2:	8082                	ret
 9b4:	74a2                	ld	s1,40(sp)
 9b6:	6a42                	ld	s4,16(sp)
 9b8:	6aa2                	ld	s5,8(sp)
 9ba:	6b02                	ld	s6,0(sp)
 9bc:	b7f5                	j	9a8 <malloc+0xdc>

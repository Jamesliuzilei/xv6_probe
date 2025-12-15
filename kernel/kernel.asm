
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	00008117          	auipc	sp,0x8
    80000004:	95010113          	addi	sp,sp,-1712 # 80007950 <stack0>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	04e000ef          	jal	80000064 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e406                	sd	ra,8(sp)
    80000020:	e022                	sd	s0,0(sp)
    80000022:	0800                	addi	s0,sp,16
#define MIE_STIE (1L << 5)  // supervisor timer
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000024:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80000028:	0207e793          	ori	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002c:	30479073          	csrw	mie,a5
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    80000030:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000034:	577d                	li	a4,-1
    80000036:	177e                	slli	a4,a4,0x3f
    80000038:	8fd9                	or	a5,a5,a4

static inline void 
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    8000003a:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003e:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000042:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000046:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    8000004a:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    8000004e:	000f4737          	lui	a4,0xf4
    80000052:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000056:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80000058:	14d79073          	csrw	stimecmp,a5
}
    8000005c:	60a2                	ld	ra,8(sp)
    8000005e:	6402                	ld	s0,0(sp)
    80000060:	0141                	addi	sp,sp,16
    80000062:	8082                	ret

0000000080000064 <start>:
{
    80000064:	1141                	addi	sp,sp,-16
    80000066:	e406                	sd	ra,8(sp)
    80000068:	e022                	sd	s0,0(sp)
    8000006a:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    8000006c:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000070:	7779                	lui	a4,0xffffe
    80000072:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7e692b4f>
    80000076:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000078:	6705                	lui	a4,0x1
    8000007a:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007e:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80000080:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000084:	00001797          	auipc	a5,0x1
    80000088:	e3078793          	addi	a5,a5,-464 # 80000eb4 <main>
    8000008c:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    80000090:	4781                	li	a5,0
    80000092:	18079073          	csrw	satp,a5
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000096:	479d                	li	a5,7
    80000098:	30679073          	csrw	mcounteren,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    8000009c:	67c1                	lui	a5,0x10
    8000009e:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    800000a0:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    800000a4:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    800000a8:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    800000ac:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r" (x));
    800000b0:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000b4:	57fd                	li	a5,-1
    800000b6:	83a9                	srli	a5,a5,0xa
    800000b8:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000bc:	47bd                	li	a5,15
    800000be:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000c2:	f5bff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000c6:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000ca:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000cc:	823e                	mv	tp,a5
  asm volatile("mret");
    800000ce:	30200073          	mret
}
    800000d2:	60a2                	ld	ra,8(sp)
    800000d4:	6402                	ld	s0,0(sp)
    800000d6:	0141                	addi	sp,sp,16
    800000d8:	8082                	ret

00000000800000da <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000da:	7119                	addi	sp,sp,-128
    800000dc:	fc86                	sd	ra,120(sp)
    800000de:	f8a2                	sd	s0,112(sp)
    800000e0:	f4a6                	sd	s1,104(sp)
    800000e2:	0100                	addi	s0,sp,128
  char buf[32];
  int i = 0;

  while(i < n){
    800000e4:	06c05b63          	blez	a2,8000015a <consolewrite+0x80>
    800000e8:	f0ca                	sd	s2,96(sp)
    800000ea:	ecce                	sd	s3,88(sp)
    800000ec:	e8d2                	sd	s4,80(sp)
    800000ee:	e4d6                	sd	s5,72(sp)
    800000f0:	e0da                	sd	s6,64(sp)
    800000f2:	fc5e                	sd	s7,56(sp)
    800000f4:	f862                	sd	s8,48(sp)
    800000f6:	f466                	sd	s9,40(sp)
    800000f8:	f06a                	sd	s10,32(sp)
    800000fa:	8b2a                	mv	s6,a0
    800000fc:	8bae                	mv	s7,a1
    800000fe:	8a32                	mv	s4,a2
  int i = 0;
    80000100:	4481                	li	s1,0
    int nn = sizeof(buf);
    if(nn > n - i)
    80000102:	02000c93          	li	s9,32
    80000106:	02000d13          	li	s10,32
      nn = n - i;
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    8000010a:	f8040a93          	addi	s5,s0,-128
    8000010e:	5c7d                	li	s8,-1
    80000110:	a025                	j	80000138 <consolewrite+0x5e>
    if(nn > n - i)
    80000112:	0009099b          	sext.w	s3,s2
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80000116:	86ce                	mv	a3,s3
    80000118:	01748633          	add	a2,s1,s7
    8000011c:	85da                	mv	a1,s6
    8000011e:	8556                	mv	a0,s5
    80000120:	1f6020ef          	jal	80002316 <either_copyin>
    80000124:	03850d63          	beq	a0,s8,8000015e <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80000128:	85ce                	mv	a1,s3
    8000012a:	8556                	mv	a0,s5
    8000012c:	7b4000ef          	jal	800008e0 <uartwrite>
    i += nn;
    80000130:	009904bb          	addw	s1,s2,s1
  while(i < n){
    80000134:	0144d963          	bge	s1,s4,80000146 <consolewrite+0x6c>
    if(nn > n - i)
    80000138:	409a07bb          	subw	a5,s4,s1
    8000013c:	893e                	mv	s2,a5
    8000013e:	fcfcdae3          	bge	s9,a5,80000112 <consolewrite+0x38>
    80000142:	896a                	mv	s2,s10
    80000144:	b7f9                	j	80000112 <consolewrite+0x38>
    80000146:	7906                	ld	s2,96(sp)
    80000148:	69e6                	ld	s3,88(sp)
    8000014a:	6a46                	ld	s4,80(sp)
    8000014c:	6aa6                	ld	s5,72(sp)
    8000014e:	6b06                	ld	s6,64(sp)
    80000150:	7be2                	ld	s7,56(sp)
    80000152:	7c42                	ld	s8,48(sp)
    80000154:	7ca2                	ld	s9,40(sp)
    80000156:	7d02                	ld	s10,32(sp)
    80000158:	a821                	j	80000170 <consolewrite+0x96>
  int i = 0;
    8000015a:	4481                	li	s1,0
    8000015c:	a811                	j	80000170 <consolewrite+0x96>
    8000015e:	7906                	ld	s2,96(sp)
    80000160:	69e6                	ld	s3,88(sp)
    80000162:	6a46                	ld	s4,80(sp)
    80000164:	6aa6                	ld	s5,72(sp)
    80000166:	6b06                	ld	s6,64(sp)
    80000168:	7be2                	ld	s7,56(sp)
    8000016a:	7c42                	ld	s8,48(sp)
    8000016c:	7ca2                	ld	s9,40(sp)
    8000016e:	7d02                	ld	s10,32(sp)
  }

  return i;
}
    80000170:	8526                	mv	a0,s1
    80000172:	70e6                	ld	ra,120(sp)
    80000174:	7446                	ld	s0,112(sp)
    80000176:	74a6                	ld	s1,104(sp)
    80000178:	6109                	addi	sp,sp,128
    8000017a:	8082                	ret

000000008000017c <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000017c:	711d                	addi	sp,sp,-96
    8000017e:	ec86                	sd	ra,88(sp)
    80000180:	e8a2                	sd	s0,80(sp)
    80000182:	e4a6                	sd	s1,72(sp)
    80000184:	e0ca                	sd	s2,64(sp)
    80000186:	fc4e                	sd	s3,56(sp)
    80000188:	f852                	sd	s4,48(sp)
    8000018a:	f05a                	sd	s6,32(sp)
    8000018c:	ec5e                	sd	s7,24(sp)
    8000018e:	1080                	addi	s0,sp,96
    80000190:	8b2a                	mv	s6,a0
    80000192:	8a2e                	mv	s4,a1
    80000194:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000196:	8bb2                	mv	s7,a2
  acquire(&cons.lock);
    80000198:	0000f517          	auipc	a0,0xf
    8000019c:	7b850513          	addi	a0,a0,1976 # 8000f950 <cons>
    800001a0:	28f000ef          	jal	80000c2e <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    800001a4:	0000f497          	auipc	s1,0xf
    800001a8:	7ac48493          	addi	s1,s1,1964 # 8000f950 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001ac:	00010917          	auipc	s2,0x10
    800001b0:	83c90913          	addi	s2,s2,-1988 # 8000f9e8 <cons+0x98>
  while(n > 0){
    800001b4:	0b305b63          	blez	s3,8000026a <consoleread+0xee>
    while(cons.r == cons.w){
    800001b8:	0984a783          	lw	a5,152(s1)
    800001bc:	09c4a703          	lw	a4,156(s1)
    800001c0:	0af71063          	bne	a4,a5,80000260 <consoleread+0xe4>
      if(killed(myproc())){
    800001c4:	774010ef          	jal	80001938 <myproc>
    800001c8:	7e7010ef          	jal	800021ae <killed>
    800001cc:	e12d                	bnez	a0,8000022e <consoleread+0xb2>
      sleep(&cons.r, &cons.lock);
    800001ce:	85a6                	mv	a1,s1
    800001d0:	854a                	mv	a0,s2
    800001d2:	5a1010ef          	jal	80001f72 <sleep>
    while(cons.r == cons.w){
    800001d6:	0984a783          	lw	a5,152(s1)
    800001da:	09c4a703          	lw	a4,156(s1)
    800001de:	fef703e3          	beq	a4,a5,800001c4 <consoleread+0x48>
    800001e2:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001e4:	0000f717          	auipc	a4,0xf
    800001e8:	76c70713          	addi	a4,a4,1900 # 8000f950 <cons>
    800001ec:	0017869b          	addiw	a3,a5,1
    800001f0:	08d72c23          	sw	a3,152(a4)
    800001f4:	07f7f693          	andi	a3,a5,127
    800001f8:	9736                	add	a4,a4,a3
    800001fa:	01874703          	lbu	a4,24(a4)
    800001fe:	00070a9b          	sext.w	s5,a4

    if(c == C('D')){  // end-of-file
    80000202:	4691                	li	a3,4
    80000204:	04da8663          	beq	s5,a3,80000250 <consoleread+0xd4>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80000208:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    8000020c:	4685                	li	a3,1
    8000020e:	faf40613          	addi	a2,s0,-81
    80000212:	85d2                	mv	a1,s4
    80000214:	855a                	mv	a0,s6
    80000216:	0b6020ef          	jal	800022cc <either_copyout>
    8000021a:	57fd                	li	a5,-1
    8000021c:	04f50663          	beq	a0,a5,80000268 <consoleread+0xec>
      break;

    dst++;
    80000220:	0a05                	addi	s4,s4,1
    --n;
    80000222:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    80000224:	47a9                	li	a5,10
    80000226:	04fa8b63          	beq	s5,a5,8000027c <consoleread+0x100>
    8000022a:	7aa2                	ld	s5,40(sp)
    8000022c:	b761                	j	800001b4 <consoleread+0x38>
        release(&cons.lock);
    8000022e:	0000f517          	auipc	a0,0xf
    80000232:	72250513          	addi	a0,a0,1826 # 8000f950 <cons>
    80000236:	28d000ef          	jal	80000cc2 <release>
        return -1;
    8000023a:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    8000023c:	60e6                	ld	ra,88(sp)
    8000023e:	6446                	ld	s0,80(sp)
    80000240:	64a6                	ld	s1,72(sp)
    80000242:	6906                	ld	s2,64(sp)
    80000244:	79e2                	ld	s3,56(sp)
    80000246:	7a42                	ld	s4,48(sp)
    80000248:	7b02                	ld	s6,32(sp)
    8000024a:	6be2                	ld	s7,24(sp)
    8000024c:	6125                	addi	sp,sp,96
    8000024e:	8082                	ret
      if(n < target){
    80000250:	0179fa63          	bgeu	s3,s7,80000264 <consoleread+0xe8>
        cons.r--;
    80000254:	0000f717          	auipc	a4,0xf
    80000258:	78f72a23          	sw	a5,1940(a4) # 8000f9e8 <cons+0x98>
    8000025c:	7aa2                	ld	s5,40(sp)
    8000025e:	a031                	j	8000026a <consoleread+0xee>
    80000260:	f456                	sd	s5,40(sp)
    80000262:	b749                	j	800001e4 <consoleread+0x68>
    80000264:	7aa2                	ld	s5,40(sp)
    80000266:	a011                	j	8000026a <consoleread+0xee>
    80000268:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    8000026a:	0000f517          	auipc	a0,0xf
    8000026e:	6e650513          	addi	a0,a0,1766 # 8000f950 <cons>
    80000272:	251000ef          	jal	80000cc2 <release>
  return target - n;
    80000276:	413b853b          	subw	a0,s7,s3
    8000027a:	b7c9                	j	8000023c <consoleread+0xc0>
    8000027c:	7aa2                	ld	s5,40(sp)
    8000027e:	b7f5                	j	8000026a <consoleread+0xee>

0000000080000280 <consputc>:
{
    80000280:	1141                	addi	sp,sp,-16
    80000282:	e406                	sd	ra,8(sp)
    80000284:	e022                	sd	s0,0(sp)
    80000286:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80000288:	10000793          	li	a5,256
    8000028c:	00f50863          	beq	a0,a5,8000029c <consputc+0x1c>
    uartputc_sync(c);
    80000290:	6e4000ef          	jal	80000974 <uartputc_sync>
}
    80000294:	60a2                	ld	ra,8(sp)
    80000296:	6402                	ld	s0,0(sp)
    80000298:	0141                	addi	sp,sp,16
    8000029a:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    8000029c:	4521                	li	a0,8
    8000029e:	6d6000ef          	jal	80000974 <uartputc_sync>
    800002a2:	02000513          	li	a0,32
    800002a6:	6ce000ef          	jal	80000974 <uartputc_sync>
    800002aa:	4521                	li	a0,8
    800002ac:	6c8000ef          	jal	80000974 <uartputc_sync>
    800002b0:	b7d5                	j	80000294 <consputc+0x14>

00000000800002b2 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002b2:	1101                	addi	sp,sp,-32
    800002b4:	ec06                	sd	ra,24(sp)
    800002b6:	e822                	sd	s0,16(sp)
    800002b8:	e426                	sd	s1,8(sp)
    800002ba:	1000                	addi	s0,sp,32
    800002bc:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002be:	0000f517          	auipc	a0,0xf
    800002c2:	69250513          	addi	a0,a0,1682 # 8000f950 <cons>
    800002c6:	169000ef          	jal	80000c2e <acquire>

  switch(c){
    800002ca:	47d5                	li	a5,21
    800002cc:	08f48d63          	beq	s1,a5,80000366 <consoleintr+0xb4>
    800002d0:	0297c563          	blt	a5,s1,800002fa <consoleintr+0x48>
    800002d4:	47a1                	li	a5,8
    800002d6:	0ef48263          	beq	s1,a5,800003ba <consoleintr+0x108>
    800002da:	47c1                	li	a5,16
    800002dc:	10f49363          	bne	s1,a5,800003e2 <consoleintr+0x130>
  case C('P'):  // Print process list.
    procdump();
    800002e0:	080020ef          	jal	80002360 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002e4:	0000f517          	auipc	a0,0xf
    800002e8:	66c50513          	addi	a0,a0,1644 # 8000f950 <cons>
    800002ec:	1d7000ef          	jal	80000cc2 <release>
}
    800002f0:	60e2                	ld	ra,24(sp)
    800002f2:	6442                	ld	s0,16(sp)
    800002f4:	64a2                	ld	s1,8(sp)
    800002f6:	6105                	addi	sp,sp,32
    800002f8:	8082                	ret
  switch(c){
    800002fa:	07f00793          	li	a5,127
    800002fe:	0af48e63          	beq	s1,a5,800003ba <consoleintr+0x108>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    80000302:	0000f717          	auipc	a4,0xf
    80000306:	64e70713          	addi	a4,a4,1614 # 8000f950 <cons>
    8000030a:	0a072783          	lw	a5,160(a4)
    8000030e:	09872703          	lw	a4,152(a4)
    80000312:	9f99                	subw	a5,a5,a4
    80000314:	07f00713          	li	a4,127
    80000318:	fcf766e3          	bltu	a4,a5,800002e4 <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    8000031c:	47b5                	li	a5,13
    8000031e:	0cf48563          	beq	s1,a5,800003e8 <consoleintr+0x136>
      consputc(c);
    80000322:	8526                	mv	a0,s1
    80000324:	f5dff0ef          	jal	80000280 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000328:	0000f717          	auipc	a4,0xf
    8000032c:	62870713          	addi	a4,a4,1576 # 8000f950 <cons>
    80000330:	0a072683          	lw	a3,160(a4)
    80000334:	0016879b          	addiw	a5,a3,1
    80000338:	863e                	mv	a2,a5
    8000033a:	0af72023          	sw	a5,160(a4)
    8000033e:	07f6f693          	andi	a3,a3,127
    80000342:	9736                	add	a4,a4,a3
    80000344:	00970c23          	sb	s1,24(a4)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80000348:	ff648713          	addi	a4,s1,-10
    8000034c:	c371                	beqz	a4,80000410 <consoleintr+0x15e>
    8000034e:	14f1                	addi	s1,s1,-4
    80000350:	c0e1                	beqz	s1,80000410 <consoleintr+0x15e>
    80000352:	0000f717          	auipc	a4,0xf
    80000356:	69672703          	lw	a4,1686(a4) # 8000f9e8 <cons+0x98>
    8000035a:	9f99                	subw	a5,a5,a4
    8000035c:	08000713          	li	a4,128
    80000360:	f8e792e3          	bne	a5,a4,800002e4 <consoleintr+0x32>
    80000364:	a075                	j	80000410 <consoleintr+0x15e>
    80000366:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000368:	0000f717          	auipc	a4,0xf
    8000036c:	5e870713          	addi	a4,a4,1512 # 8000f950 <cons>
    80000370:	0a072783          	lw	a5,160(a4)
    80000374:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000378:	0000f497          	auipc	s1,0xf
    8000037c:	5d848493          	addi	s1,s1,1496 # 8000f950 <cons>
    while(cons.e != cons.w &&
    80000380:	4929                	li	s2,10
    80000382:	02f70863          	beq	a4,a5,800003b2 <consoleintr+0x100>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000386:	37fd                	addiw	a5,a5,-1
    80000388:	07f7f713          	andi	a4,a5,127
    8000038c:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    8000038e:	01874703          	lbu	a4,24(a4)
    80000392:	03270263          	beq	a4,s2,800003b6 <consoleintr+0x104>
      cons.e--;
    80000396:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    8000039a:	10000513          	li	a0,256
    8000039e:	ee3ff0ef          	jal	80000280 <consputc>
    while(cons.e != cons.w &&
    800003a2:	0a04a783          	lw	a5,160(s1)
    800003a6:	09c4a703          	lw	a4,156(s1)
    800003aa:	fcf71ee3          	bne	a4,a5,80000386 <consoleintr+0xd4>
    800003ae:	6902                	ld	s2,0(sp)
    800003b0:	bf15                	j	800002e4 <consoleintr+0x32>
    800003b2:	6902                	ld	s2,0(sp)
    800003b4:	bf05                	j	800002e4 <consoleintr+0x32>
    800003b6:	6902                	ld	s2,0(sp)
    800003b8:	b735                	j	800002e4 <consoleintr+0x32>
    if(cons.e != cons.w){
    800003ba:	0000f717          	auipc	a4,0xf
    800003be:	59670713          	addi	a4,a4,1430 # 8000f950 <cons>
    800003c2:	0a072783          	lw	a5,160(a4)
    800003c6:	09c72703          	lw	a4,156(a4)
    800003ca:	f0f70de3          	beq	a4,a5,800002e4 <consoleintr+0x32>
      cons.e--;
    800003ce:	37fd                	addiw	a5,a5,-1
    800003d0:	0000f717          	auipc	a4,0xf
    800003d4:	62f72023          	sw	a5,1568(a4) # 8000f9f0 <cons+0xa0>
      consputc(BACKSPACE);
    800003d8:	10000513          	li	a0,256
    800003dc:	ea5ff0ef          	jal	80000280 <consputc>
    800003e0:	b711                	j	800002e4 <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800003e2:	f00481e3          	beqz	s1,800002e4 <consoleintr+0x32>
    800003e6:	bf31                	j	80000302 <consoleintr+0x50>
      consputc(c);
    800003e8:	4529                	li	a0,10
    800003ea:	e97ff0ef          	jal	80000280 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003ee:	0000f797          	auipc	a5,0xf
    800003f2:	56278793          	addi	a5,a5,1378 # 8000f950 <cons>
    800003f6:	0a07a703          	lw	a4,160(a5)
    800003fa:	0017069b          	addiw	a3,a4,1
    800003fe:	8636                	mv	a2,a3
    80000400:	0ad7a023          	sw	a3,160(a5)
    80000404:	07f77713          	andi	a4,a4,127
    80000408:	97ba                	add	a5,a5,a4
    8000040a:	4729                	li	a4,10
    8000040c:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    80000410:	0000f797          	auipc	a5,0xf
    80000414:	5cc7ae23          	sw	a2,1500(a5) # 8000f9ec <cons+0x9c>
        wakeup(&cons.r);
    80000418:	0000f517          	auipc	a0,0xf
    8000041c:	5d050513          	addi	a0,a0,1488 # 8000f9e8 <cons+0x98>
    80000420:	39f010ef          	jal	80001fbe <wakeup>
    80000424:	b5c1                	j	800002e4 <consoleintr+0x32>

0000000080000426 <consoleinit>:

void
consoleinit(void)
{
    80000426:	1141                	addi	sp,sp,-16
    80000428:	e406                	sd	ra,8(sp)
    8000042a:	e022                	sd	s0,0(sp)
    8000042c:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000042e:	00007597          	auipc	a1,0x7
    80000432:	bd258593          	addi	a1,a1,-1070 # 80007000 <etext>
    80000436:	0000f517          	auipc	a0,0xf
    8000043a:	51a50513          	addi	a0,a0,1306 # 8000f950 <cons>
    8000043e:	766000ef          	jal	80000ba4 <initlock>

  uartinit();
    80000442:	448000ef          	jal	8000088a <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000446:	0001f797          	auipc	a5,0x1f
    8000044a:	6aa78793          	addi	a5,a5,1706 # 8001faf0 <devsw>
    8000044e:	00000717          	auipc	a4,0x0
    80000452:	d2e70713          	addi	a4,a4,-722 # 8000017c <consoleread>
    80000456:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000458:	00000717          	auipc	a4,0x0
    8000045c:	c8270713          	addi	a4,a4,-894 # 800000da <consolewrite>
    80000460:	ef98                	sd	a4,24(a5)
}
    80000462:	60a2                	ld	ra,8(sp)
    80000464:	6402                	ld	s0,0(sp)
    80000466:	0141                	addi	sp,sp,16
    80000468:	8082                	ret

000000008000046a <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    8000046a:	7139                	addi	sp,sp,-64
    8000046c:	fc06                	sd	ra,56(sp)
    8000046e:	f822                	sd	s0,48(sp)
    80000470:	f04a                	sd	s2,32(sp)
    80000472:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    80000474:	c219                	beqz	a2,8000047a <printint+0x10>
    80000476:	08054163          	bltz	a0,800004f8 <printint+0x8e>
    x = -xx;
  else
    x = xx;
    8000047a:	4301                	li	t1,0

  i = 0;
    8000047c:	fc840913          	addi	s2,s0,-56
    x = xx;
    80000480:	86ca                	mv	a3,s2
  i = 0;
    80000482:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    80000484:	00007817          	auipc	a6,0x7
    80000488:	33480813          	addi	a6,a6,820 # 800077b8 <digits>
    8000048c:	88ba                	mv	a7,a4
    8000048e:	0017061b          	addiw	a2,a4,1
    80000492:	8732                	mv	a4,a2
    80000494:	02b577b3          	remu	a5,a0,a1
    80000498:	97c2                	add	a5,a5,a6
    8000049a:	0007c783          	lbu	a5,0(a5)
    8000049e:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    800004a2:	87aa                	mv	a5,a0
    800004a4:	02b55533          	divu	a0,a0,a1
    800004a8:	0685                	addi	a3,a3,1
    800004aa:	feb7f1e3          	bgeu	a5,a1,8000048c <printint+0x22>

  if(sign)
    800004ae:	00030c63          	beqz	t1,800004c6 <printint+0x5c>
    buf[i++] = '-';
    800004b2:	fe060793          	addi	a5,a2,-32
    800004b6:	00878633          	add	a2,a5,s0
    800004ba:	02d00793          	li	a5,45
    800004be:	fef60423          	sb	a5,-24(a2)
    800004c2:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
    800004c6:	02e05463          	blez	a4,800004ee <printint+0x84>
    800004ca:	f426                	sd	s1,40(sp)
    800004cc:	377d                	addiw	a4,a4,-1
    800004ce:	00e904b3          	add	s1,s2,a4
    800004d2:	197d                	addi	s2,s2,-1
    800004d4:	993a                	add	s2,s2,a4
    800004d6:	1702                	slli	a4,a4,0x20
    800004d8:	9301                	srli	a4,a4,0x20
    800004da:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    800004de:	0004c503          	lbu	a0,0(s1)
    800004e2:	d9fff0ef          	jal	80000280 <consputc>
  while(--i >= 0)
    800004e6:	14fd                	addi	s1,s1,-1
    800004e8:	ff249be3          	bne	s1,s2,800004de <printint+0x74>
    800004ec:	74a2                	ld	s1,40(sp)
}
    800004ee:	70e2                	ld	ra,56(sp)
    800004f0:	7442                	ld	s0,48(sp)
    800004f2:	7902                	ld	s2,32(sp)
    800004f4:	6121                	addi	sp,sp,64
    800004f6:	8082                	ret
    x = -xx;
    800004f8:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    800004fc:	4305                	li	t1,1
    x = -xx;
    800004fe:	bfbd                	j	8000047c <printint+0x12>

0000000080000500 <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    80000500:	7131                	addi	sp,sp,-192
    80000502:	fc86                	sd	ra,120(sp)
    80000504:	f8a2                	sd	s0,112(sp)
    80000506:	f0ca                	sd	s2,96(sp)
    80000508:	0100                	addi	s0,sp,128
    8000050a:	892a                	mv	s2,a0
    8000050c:	e40c                	sd	a1,8(s0)
    8000050e:	e810                	sd	a2,16(s0)
    80000510:	ec14                	sd	a3,24(s0)
    80000512:	f018                	sd	a4,32(s0)
    80000514:	f41c                	sd	a5,40(s0)
    80000516:	03043823          	sd	a6,48(s0)
    8000051a:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if(panicking == 0)
    8000051e:	00007797          	auipc	a5,0x7
    80000522:	3f67a783          	lw	a5,1014(a5) # 80007914 <panicking>
    80000526:	cf9d                	beqz	a5,80000564 <printf+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000528:	00840793          	addi	a5,s0,8
    8000052c:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000530:	00094503          	lbu	a0,0(s2)
    80000534:	22050663          	beqz	a0,80000760 <printf+0x260>
    80000538:	f4a6                	sd	s1,104(sp)
    8000053a:	ecce                	sd	s3,88(sp)
    8000053c:	e8d2                	sd	s4,80(sp)
    8000053e:	e4d6                	sd	s5,72(sp)
    80000540:	e0da                	sd	s6,64(sp)
    80000542:	fc5e                	sd	s7,56(sp)
    80000544:	f862                	sd	s8,48(sp)
    80000546:	f06a                	sd	s10,32(sp)
    80000548:	ec6e                	sd	s11,24(sp)
    8000054a:	4a01                	li	s4,0
    if(cx != '%'){
    8000054c:	02500993          	li	s3,37
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    80000550:	07500c13          	li	s8,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    80000554:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    80000558:	07000d93          	li	s11,112
      printint(va_arg(ap, uint64), 10, 0);
    8000055c:	4b29                	li	s6,10
    if(c0 == 'd'){
    8000055e:	06400b93          	li	s7,100
    80000562:	a015                	j	80000586 <printf+0x86>
    acquire(&pr.lock);
    80000564:	0000f517          	auipc	a0,0xf
    80000568:	49450513          	addi	a0,a0,1172 # 8000f9f8 <pr>
    8000056c:	6c2000ef          	jal	80000c2e <acquire>
    80000570:	bf65                	j	80000528 <printf+0x28>
      consputc(cx);
    80000572:	d0fff0ef          	jal	80000280 <consputc>
      continue;
    80000576:	84d2                	mv	s1,s4
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000578:	2485                	addiw	s1,s1,1
    8000057a:	8a26                	mv	s4,s1
    8000057c:	94ca                	add	s1,s1,s2
    8000057e:	0004c503          	lbu	a0,0(s1)
    80000582:	1c050663          	beqz	a0,8000074e <printf+0x24e>
    if(cx != '%'){
    80000586:	ff3516e3          	bne	a0,s3,80000572 <printf+0x72>
    i++;
    8000058a:	001a079b          	addiw	a5,s4,1
    8000058e:	84be                	mv	s1,a5
    c0 = fmt[i+0] & 0xff;
    80000590:	00f90733          	add	a4,s2,a5
    80000594:	00074a83          	lbu	s5,0(a4)
    if(c0) c1 = fmt[i+1] & 0xff;
    80000598:	200a8963          	beqz	s5,800007aa <printf+0x2aa>
    8000059c:	00174683          	lbu	a3,1(a4)
    if(c1) c2 = fmt[i+2] & 0xff;
    800005a0:	1e068c63          	beqz	a3,80000798 <printf+0x298>
    if(c0 == 'd'){
    800005a4:	037a8863          	beq	s5,s7,800005d4 <printf+0xd4>
    } else if(c0 == 'l' && c1 == 'd'){
    800005a8:	f94a8713          	addi	a4,s5,-108
    800005ac:	00173713          	seqz	a4,a4
    800005b0:	f9c68613          	addi	a2,a3,-100
    800005b4:	ee05                	bnez	a2,800005ec <printf+0xec>
    800005b6:	cb1d                	beqz	a4,800005ec <printf+0xec>
      printint(va_arg(ap, uint64), 10, 1);
    800005b8:	f8843783          	ld	a5,-120(s0)
    800005bc:	00878713          	addi	a4,a5,8
    800005c0:	f8e43423          	sd	a4,-120(s0)
    800005c4:	4605                	li	a2,1
    800005c6:	85da                	mv	a1,s6
    800005c8:	6388                	ld	a0,0(a5)
    800005ca:	ea1ff0ef          	jal	8000046a <printint>
      i += 1;
    800005ce:	002a049b          	addiw	s1,s4,2
    800005d2:	b75d                	j	80000578 <printf+0x78>
      printint(va_arg(ap, int), 10, 1);
    800005d4:	f8843783          	ld	a5,-120(s0)
    800005d8:	00878713          	addi	a4,a5,8
    800005dc:	f8e43423          	sd	a4,-120(s0)
    800005e0:	4605                	li	a2,1
    800005e2:	85da                	mv	a1,s6
    800005e4:	4388                	lw	a0,0(a5)
    800005e6:	e85ff0ef          	jal	8000046a <printint>
    800005ea:	b779                	j	80000578 <printf+0x78>
    if(c1) c2 = fmt[i+2] & 0xff;
    800005ec:	97ca                	add	a5,a5,s2
    800005ee:	8636                	mv	a2,a3
    800005f0:	0027c683          	lbu	a3,2(a5)
    800005f4:	a2c9                	j	800007b6 <printf+0x2b6>
      printint(va_arg(ap, uint64), 10, 1);
    800005f6:	f8843783          	ld	a5,-120(s0)
    800005fa:	00878713          	addi	a4,a5,8
    800005fe:	f8e43423          	sd	a4,-120(s0)
    80000602:	4605                	li	a2,1
    80000604:	45a9                	li	a1,10
    80000606:	6388                	ld	a0,0(a5)
    80000608:	e63ff0ef          	jal	8000046a <printint>
      i += 2;
    8000060c:	003a049b          	addiw	s1,s4,3
    80000610:	b7a5                	j	80000578 <printf+0x78>
      printint(va_arg(ap, uint32), 10, 0);
    80000612:	f8843783          	ld	a5,-120(s0)
    80000616:	00878713          	addi	a4,a5,8
    8000061a:	f8e43423          	sd	a4,-120(s0)
    8000061e:	4601                	li	a2,0
    80000620:	85da                	mv	a1,s6
    80000622:	0007e503          	lwu	a0,0(a5)
    80000626:	e45ff0ef          	jal	8000046a <printint>
    8000062a:	b7b9                	j	80000578 <printf+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    8000062c:	f8843783          	ld	a5,-120(s0)
    80000630:	00878713          	addi	a4,a5,8
    80000634:	f8e43423          	sd	a4,-120(s0)
    80000638:	4601                	li	a2,0
    8000063a:	85da                	mv	a1,s6
    8000063c:	6388                	ld	a0,0(a5)
    8000063e:	e2dff0ef          	jal	8000046a <printint>
      i += 1;
    80000642:	002a049b          	addiw	s1,s4,2
    80000646:	bf0d                	j	80000578 <printf+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000648:	f8843783          	ld	a5,-120(s0)
    8000064c:	00878713          	addi	a4,a5,8
    80000650:	f8e43423          	sd	a4,-120(s0)
    80000654:	4601                	li	a2,0
    80000656:	45a9                	li	a1,10
    80000658:	6388                	ld	a0,0(a5)
    8000065a:	e11ff0ef          	jal	8000046a <printint>
      i += 2;
    8000065e:	003a049b          	addiw	s1,s4,3
    80000662:	bf19                	j	80000578 <printf+0x78>
      printint(va_arg(ap, uint32), 16, 0);
    80000664:	f8843783          	ld	a5,-120(s0)
    80000668:	00878713          	addi	a4,a5,8
    8000066c:	f8e43423          	sd	a4,-120(s0)
    80000670:	4601                	li	a2,0
    80000672:	45c1                	li	a1,16
    80000674:	0007e503          	lwu	a0,0(a5)
    80000678:	df3ff0ef          	jal	8000046a <printint>
    8000067c:	bdf5                	j	80000578 <printf+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    8000067e:	f8843783          	ld	a5,-120(s0)
    80000682:	00878713          	addi	a4,a5,8
    80000686:	f8e43423          	sd	a4,-120(s0)
    8000068a:	45c1                	li	a1,16
    8000068c:	6388                	ld	a0,0(a5)
    8000068e:	dddff0ef          	jal	8000046a <printint>
      i += 1;
    80000692:	002a049b          	addiw	s1,s4,2
    80000696:	b5cd                	j	80000578 <printf+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    80000698:	f8843783          	ld	a5,-120(s0)
    8000069c:	00878713          	addi	a4,a5,8
    800006a0:	f8e43423          	sd	a4,-120(s0)
    800006a4:	4601                	li	a2,0
    800006a6:	45c1                	li	a1,16
    800006a8:	6388                	ld	a0,0(a5)
    800006aa:	dc1ff0ef          	jal	8000046a <printint>
      i += 2;
    800006ae:	003a049b          	addiw	s1,s4,3
    800006b2:	b5d9                	j	80000578 <printf+0x78>
    800006b4:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    800006b6:	f8843783          	ld	a5,-120(s0)
    800006ba:	00878713          	addi	a4,a5,8
    800006be:	f8e43423          	sd	a4,-120(s0)
    800006c2:	0007ba83          	ld	s5,0(a5)
  consputc('0');
    800006c6:	03000513          	li	a0,48
    800006ca:	bb7ff0ef          	jal	80000280 <consputc>
  consputc('x');
    800006ce:	07800513          	li	a0,120
    800006d2:	bafff0ef          	jal	80000280 <consputc>
    800006d6:	4a41                	li	s4,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006d8:	00007c97          	auipc	s9,0x7
    800006dc:	0e0c8c93          	addi	s9,s9,224 # 800077b8 <digits>
    800006e0:	03cad793          	srli	a5,s5,0x3c
    800006e4:	97e6                	add	a5,a5,s9
    800006e6:	0007c503          	lbu	a0,0(a5)
    800006ea:	b97ff0ef          	jal	80000280 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006ee:	0a92                	slli	s5,s5,0x4
    800006f0:	3a7d                	addiw	s4,s4,-1
    800006f2:	fe0a17e3          	bnez	s4,800006e0 <printf+0x1e0>
    800006f6:	7ca2                	ld	s9,40(sp)
    800006f8:	b541                	j	80000578 <printf+0x78>
    } else if(c0 == 'c'){
      consputc(va_arg(ap, uint));
    800006fa:	f8843783          	ld	a5,-120(s0)
    800006fe:	00878713          	addi	a4,a5,8
    80000702:	f8e43423          	sd	a4,-120(s0)
    80000706:	4388                	lw	a0,0(a5)
    80000708:	b79ff0ef          	jal	80000280 <consputc>
    8000070c:	b5b5                	j	80000578 <printf+0x78>
    } else if(c0 == 's'){
      if((s = va_arg(ap, char*)) == 0)
    8000070e:	f8843783          	ld	a5,-120(s0)
    80000712:	00878713          	addi	a4,a5,8
    80000716:	f8e43423          	sd	a4,-120(s0)
    8000071a:	0007ba03          	ld	s4,0(a5)
    8000071e:	000a0d63          	beqz	s4,80000738 <printf+0x238>
        s = "(null)";
      for(; *s; s++)
    80000722:	000a4503          	lbu	a0,0(s4)
    80000726:	e40509e3          	beqz	a0,80000578 <printf+0x78>
        consputc(*s);
    8000072a:	b57ff0ef          	jal	80000280 <consputc>
      for(; *s; s++)
    8000072e:	0a05                	addi	s4,s4,1
    80000730:	000a4503          	lbu	a0,0(s4)
    80000734:	f97d                	bnez	a0,8000072a <printf+0x22a>
    80000736:	b589                	j	80000578 <printf+0x78>
        s = "(null)";
    80000738:	00007a17          	auipc	s4,0x7
    8000073c:	8d0a0a13          	addi	s4,s4,-1840 # 80007008 <etext+0x8>
      for(; *s; s++)
    80000740:	02800513          	li	a0,40
    80000744:	b7dd                	j	8000072a <printf+0x22a>
    } else if(c0 == '%'){
      consputc('%');
    80000746:	8556                	mv	a0,s5
    80000748:	b39ff0ef          	jal	80000280 <consputc>
    8000074c:	b535                	j	80000578 <printf+0x78>
    8000074e:	74a6                	ld	s1,104(sp)
    80000750:	69e6                	ld	s3,88(sp)
    80000752:	6a46                	ld	s4,80(sp)
    80000754:	6aa6                	ld	s5,72(sp)
    80000756:	6b06                	ld	s6,64(sp)
    80000758:	7be2                	ld	s7,56(sp)
    8000075a:	7c42                	ld	s8,48(sp)
    8000075c:	7d02                	ld	s10,32(sp)
    8000075e:	6de2                	ld	s11,24(sp)
    }

  }
  va_end(ap);

  if(panicking == 0)
    80000760:	00007797          	auipc	a5,0x7
    80000764:	1b47a783          	lw	a5,436(a5) # 80007914 <panicking>
    80000768:	c38d                	beqz	a5,8000078a <printf+0x28a>
    release(&pr.lock);

  return 0;
}
    8000076a:	4501                	li	a0,0
    8000076c:	70e6                	ld	ra,120(sp)
    8000076e:	7446                	ld	s0,112(sp)
    80000770:	7906                	ld	s2,96(sp)
    80000772:	6129                	addi	sp,sp,192
    80000774:	8082                	ret
    80000776:	74a6                	ld	s1,104(sp)
    80000778:	69e6                	ld	s3,88(sp)
    8000077a:	6a46                	ld	s4,80(sp)
    8000077c:	6aa6                	ld	s5,72(sp)
    8000077e:	6b06                	ld	s6,64(sp)
    80000780:	7be2                	ld	s7,56(sp)
    80000782:	7c42                	ld	s8,48(sp)
    80000784:	7d02                	ld	s10,32(sp)
    80000786:	6de2                	ld	s11,24(sp)
    80000788:	bfe1                	j	80000760 <printf+0x260>
    release(&pr.lock);
    8000078a:	0000f517          	auipc	a0,0xf
    8000078e:	26e50513          	addi	a0,a0,622 # 8000f9f8 <pr>
    80000792:	530000ef          	jal	80000cc2 <release>
  return 0;
    80000796:	bfd1                	j	8000076a <printf+0x26a>
    if(c0 == 'd'){
    80000798:	e37a8ee3          	beq	s5,s7,800005d4 <printf+0xd4>
    } else if(c0 == 'l' && c1 == 'd'){
    8000079c:	f94a8713          	addi	a4,s5,-108
    800007a0:	00173713          	seqz	a4,a4
    800007a4:	8636                	mv	a2,a3
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800007a6:	4781                	li	a5,0
    800007a8:	a00d                	j	800007ca <printf+0x2ca>
    } else if(c0 == 'l' && c1 == 'd'){
    800007aa:	f94a8713          	addi	a4,s5,-108
    800007ae:	00173713          	seqz	a4,a4
    c1 = c2 = 0;
    800007b2:	8656                	mv	a2,s5
    800007b4:	86d6                	mv	a3,s5
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800007b6:	f9460793          	addi	a5,a2,-108
    800007ba:	0017b793          	seqz	a5,a5
    800007be:	8ff9                	and	a5,a5,a4
    800007c0:	f9c68593          	addi	a1,a3,-100
    800007c4:	e199                	bnez	a1,800007ca <printf+0x2ca>
    800007c6:	e20798e3          	bnez	a5,800005f6 <printf+0xf6>
    } else if(c0 == 'u'){
    800007ca:	e58a84e3          	beq	s5,s8,80000612 <printf+0x112>
    } else if(c0 == 'l' && c1 == 'u'){
    800007ce:	f8b60593          	addi	a1,a2,-117
    800007d2:	e199                	bnez	a1,800007d8 <printf+0x2d8>
    800007d4:	e4071ce3          	bnez	a4,8000062c <printf+0x12c>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    800007d8:	f8b68593          	addi	a1,a3,-117
    800007dc:	e199                	bnez	a1,800007e2 <printf+0x2e2>
    800007de:	e60795e3          	bnez	a5,80000648 <printf+0x148>
    } else if(c0 == 'x'){
    800007e2:	e9aa81e3          	beq	s5,s10,80000664 <printf+0x164>
    } else if(c0 == 'l' && c1 == 'x'){
    800007e6:	f8860613          	addi	a2,a2,-120
    800007ea:	e219                	bnez	a2,800007f0 <printf+0x2f0>
    800007ec:	e80719e3          	bnez	a4,8000067e <printf+0x17e>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    800007f0:	f8868693          	addi	a3,a3,-120
    800007f4:	e299                	bnez	a3,800007fa <printf+0x2fa>
    800007f6:	ea0791e3          	bnez	a5,80000698 <printf+0x198>
    } else if(c0 == 'p'){
    800007fa:	ebba8de3          	beq	s5,s11,800006b4 <printf+0x1b4>
    } else if(c0 == 'c'){
    800007fe:	06300793          	li	a5,99
    80000802:	eefa8ce3          	beq	s5,a5,800006fa <printf+0x1fa>
    } else if(c0 == 's'){
    80000806:	07300793          	li	a5,115
    8000080a:	f0fa82e3          	beq	s5,a5,8000070e <printf+0x20e>
    } else if(c0 == '%'){
    8000080e:	02500793          	li	a5,37
    80000812:	f2fa8ae3          	beq	s5,a5,80000746 <printf+0x246>
    } else if(c0 == 0){
    80000816:	f60a80e3          	beqz	s5,80000776 <printf+0x276>
      consputc('%');
    8000081a:	02500513          	li	a0,37
    8000081e:	a63ff0ef          	jal	80000280 <consputc>
      consputc(c0);
    80000822:	8556                	mv	a0,s5
    80000824:	a5dff0ef          	jal	80000280 <consputc>
    80000828:	bb81                	j	80000578 <printf+0x78>

000000008000082a <panic>:

void
panic(char *s)
{
    8000082a:	1101                	addi	sp,sp,-32
    8000082c:	ec06                	sd	ra,24(sp)
    8000082e:	e822                	sd	s0,16(sp)
    80000830:	e426                	sd	s1,8(sp)
    80000832:	e04a                	sd	s2,0(sp)
    80000834:	1000                	addi	s0,sp,32
    80000836:	892a                	mv	s2,a0
  panicking = 1;
    80000838:	4485                	li	s1,1
    8000083a:	00007797          	auipc	a5,0x7
    8000083e:	0c97ad23          	sw	s1,218(a5) # 80007914 <panicking>
  printf("panic: ");
    80000842:	00006517          	auipc	a0,0x6
    80000846:	7d650513          	addi	a0,a0,2006 # 80007018 <etext+0x18>
    8000084a:	cb7ff0ef          	jal	80000500 <printf>
  printf("%s\n", s);
    8000084e:	85ca                	mv	a1,s2
    80000850:	00006517          	auipc	a0,0x6
    80000854:	7d050513          	addi	a0,a0,2000 # 80007020 <etext+0x20>
    80000858:	ca9ff0ef          	jal	80000500 <printf>
  panicked = 1; // freeze uart output from other CPUs
    8000085c:	00007797          	auipc	a5,0x7
    80000860:	0a97aa23          	sw	s1,180(a5) # 80007910 <panicked>
  for(;;)
    80000864:	a001                	j	80000864 <panic+0x3a>

0000000080000866 <printfinit>:
    ;
}

void
printfinit(void)
{
    80000866:	1141                	addi	sp,sp,-16
    80000868:	e406                	sd	ra,8(sp)
    8000086a:	e022                	sd	s0,0(sp)
    8000086c:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    8000086e:	00006597          	auipc	a1,0x6
    80000872:	7ba58593          	addi	a1,a1,1978 # 80007028 <etext+0x28>
    80000876:	0000f517          	auipc	a0,0xf
    8000087a:	18250513          	addi	a0,a0,386 # 8000f9f8 <pr>
    8000087e:	326000ef          	jal	80000ba4 <initlock>
}
    80000882:	60a2                	ld	ra,8(sp)
    80000884:	6402                	ld	s0,0(sp)
    80000886:	0141                	addi	sp,sp,16
    80000888:	8082                	ret

000000008000088a <uartinit>:
extern volatile int panicking; // from printf.c
extern volatile int panicked; // from printf.c

void
uartinit(void)
{
    8000088a:	1141                	addi	sp,sp,-16
    8000088c:	e406                	sd	ra,8(sp)
    8000088e:	e022                	sd	s0,0(sp)
    80000890:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80000892:	100007b7          	lui	a5,0x10000
    80000896:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    8000089a:	10000737          	lui	a4,0x10000
    8000089e:	f8000693          	li	a3,-128
    800008a2:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800008a6:	468d                	li	a3,3
    800008a8:	10000637          	lui	a2,0x10000
    800008ac:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800008b0:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800008b4:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800008b8:	8732                	mv	a4,a2
    800008ba:	461d                	li	a2,7
    800008bc:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800008c0:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    800008c4:	00006597          	auipc	a1,0x6
    800008c8:	76c58593          	addi	a1,a1,1900 # 80007030 <etext+0x30>
    800008cc:	0000f517          	auipc	a0,0xf
    800008d0:	14450513          	addi	a0,a0,324 # 8000fa10 <tx_lock>
    800008d4:	2d0000ef          	jal	80000ba4 <initlock>
}
    800008d8:	60a2                	ld	ra,8(sp)
    800008da:	6402                	ld	s0,0(sp)
    800008dc:	0141                	addi	sp,sp,16
    800008de:	8082                	ret

00000000800008e0 <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800008e0:	715d                	addi	sp,sp,-80
    800008e2:	e486                	sd	ra,72(sp)
    800008e4:	e0a2                	sd	s0,64(sp)
    800008e6:	fc26                	sd	s1,56(sp)
    800008e8:	ec56                	sd	s5,24(sp)
    800008ea:	0880                	addi	s0,sp,80
    800008ec:	8aaa                	mv	s5,a0
    800008ee:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008f0:	0000f517          	auipc	a0,0xf
    800008f4:	12050513          	addi	a0,a0,288 # 8000fa10 <tx_lock>
    800008f8:	336000ef          	jal	80000c2e <acquire>

  int i = 0;
  while(i < n){ 
    800008fc:	06905063          	blez	s1,8000095c <uartwrite+0x7c>
    80000900:	f84a                	sd	s2,48(sp)
    80000902:	f44e                	sd	s3,40(sp)
    80000904:	f052                	sd	s4,32(sp)
    80000906:	e85a                	sd	s6,16(sp)
    80000908:	e45e                	sd	s7,8(sp)
    8000090a:	8a56                	mv	s4,s5
    8000090c:	9aa6                	add	s5,s5,s1
    while(tx_busy != 0){
    8000090e:	00007497          	auipc	s1,0x7
    80000912:	00e48493          	addi	s1,s1,14 # 8000791c <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    80000916:	0000f997          	auipc	s3,0xf
    8000091a:	0fa98993          	addi	s3,s3,250 # 8000fa10 <tx_lock>
    8000091e:	00007917          	auipc	s2,0x7
    80000922:	ffa90913          	addi	s2,s2,-6 # 80007918 <tx_chan>
    }   
      
    WriteReg(THR, buf[i]);
    80000926:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    8000092a:	4b05                	li	s6,1
    8000092c:	a005                	j	8000094c <uartwrite+0x6c>
      sleep(&tx_chan, &tx_lock);
    8000092e:	85ce                	mv	a1,s3
    80000930:	854a                	mv	a0,s2
    80000932:	640010ef          	jal	80001f72 <sleep>
    while(tx_busy != 0){
    80000936:	409c                	lw	a5,0(s1)
    80000938:	fbfd                	bnez	a5,8000092e <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    8000093a:	000a4783          	lbu	a5,0(s4)
    8000093e:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    80000942:	0164a023          	sw	s6,0(s1)
  while(i < n){ 
    80000946:	0a05                	addi	s4,s4,1
    80000948:	015a0563          	beq	s4,s5,80000952 <uartwrite+0x72>
    while(tx_busy != 0){
    8000094c:	409c                	lw	a5,0(s1)
    8000094e:	f3e5                	bnez	a5,8000092e <uartwrite+0x4e>
    80000950:	b7ed                	j	8000093a <uartwrite+0x5a>
    80000952:	7942                	ld	s2,48(sp)
    80000954:	79a2                	ld	s3,40(sp)
    80000956:	7a02                	ld	s4,32(sp)
    80000958:	6b42                	ld	s6,16(sp)
    8000095a:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    8000095c:	0000f517          	auipc	a0,0xf
    80000960:	0b450513          	addi	a0,a0,180 # 8000fa10 <tx_lock>
    80000964:	35e000ef          	jal	80000cc2 <release>
}
    80000968:	60a6                	ld	ra,72(sp)
    8000096a:	6406                	ld	s0,64(sp)
    8000096c:	74e2                	ld	s1,56(sp)
    8000096e:	6ae2                	ld	s5,24(sp)
    80000970:	6161                	addi	sp,sp,80
    80000972:	8082                	ret

0000000080000974 <uartputc_sync>:
// interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000974:	1101                	addi	sp,sp,-32
    80000976:	ec06                	sd	ra,24(sp)
    80000978:	e822                	sd	s0,16(sp)
    8000097a:	e426                	sd	s1,8(sp)
    8000097c:	1000                	addi	s0,sp,32
    8000097e:	84aa                	mv	s1,a0
  if(panicking == 0)
    80000980:	00007797          	auipc	a5,0x7
    80000984:	f947a783          	lw	a5,-108(a5) # 80007914 <panicking>
    80000988:	cf95                	beqz	a5,800009c4 <uartputc_sync+0x50>
    push_off();

  if(panicked){
    8000098a:	00007797          	auipc	a5,0x7
    8000098e:	f867a783          	lw	a5,-122(a5) # 80007910 <panicked>
    80000992:	ef85                	bnez	a5,800009ca <uartputc_sync+0x56>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80000994:	10000737          	lui	a4,0x10000
    80000998:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    8000099a:	00074783          	lbu	a5,0(a4)
    8000099e:	0207f793          	andi	a5,a5,32
    800009a2:	dfe5                	beqz	a5,8000099a <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    800009a4:	0ff4f513          	zext.b	a0,s1
    800009a8:	100007b7          	lui	a5,0x10000
    800009ac:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if(panicking == 0)
    800009b0:	00007797          	auipc	a5,0x7
    800009b4:	f647a783          	lw	a5,-156(a5) # 80007914 <panicking>
    800009b8:	cb91                	beqz	a5,800009cc <uartputc_sync+0x58>
    pop_off();
}
    800009ba:	60e2                	ld	ra,24(sp)
    800009bc:	6442                	ld	s0,16(sp)
    800009be:	64a2                	ld	s1,8(sp)
    800009c0:	6105                	addi	sp,sp,32
    800009c2:	8082                	ret
    push_off();
    800009c4:	226000ef          	jal	80000bea <push_off>
    800009c8:	b7c9                	j	8000098a <uartputc_sync+0x16>
    for(;;)
    800009ca:	a001                	j	800009ca <uartputc_sync+0x56>
    pop_off();
    800009cc:	2a6000ef          	jal	80000c72 <pop_off>
}
    800009d0:	b7ed                	j	800009ba <uartputc_sync+0x46>

00000000800009d2 <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    800009d2:	1141                	addi	sp,sp,-16
    800009d4:	e406                	sd	ra,8(sp)
    800009d6:	e022                	sd	s0,0(sp)
    800009d8:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & LSR_RX_READY){
    800009da:	100007b7          	lui	a5,0x10000
    800009de:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    800009e2:	8b85                	andi	a5,a5,1
    800009e4:	cb89                	beqz	a5,800009f6 <uartgetc+0x24>
    // input data is ready.
    return ReadReg(RHR);
    800009e6:	100007b7          	lui	a5,0x10000
    800009ea:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009ee:	60a2                	ld	ra,8(sp)
    800009f0:	6402                	ld	s0,0(sp)
    800009f2:	0141                	addi	sp,sp,16
    800009f4:	8082                	ret
    return -1;
    800009f6:	557d                	li	a0,-1
    800009f8:	bfdd                	j	800009ee <uartgetc+0x1c>

00000000800009fa <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009fa:	1101                	addi	sp,sp,-32
    800009fc:	ec06                	sd	ra,24(sp)
    800009fe:	e822                	sd	s0,16(sp)
    80000a00:	e426                	sd	s1,8(sp)
    80000a02:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    80000a04:	100007b7          	lui	a5,0x10000
    80000a08:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  acquire(&tx_lock);
    80000a0c:	0000f517          	auipc	a0,0xf
    80000a10:	00450513          	addi	a0,a0,4 # 8000fa10 <tx_lock>
    80000a14:	21a000ef          	jal	80000c2e <acquire>
  if(ReadReg(LSR) & LSR_TX_IDLE){
    80000a18:	100007b7          	lui	a5,0x10000
    80000a1c:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80000a20:	0207f793          	andi	a5,a5,32
    80000a24:	ef99                	bnez	a5,80000a42 <uartintr+0x48>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    80000a26:	0000f517          	auipc	a0,0xf
    80000a2a:	fea50513          	addi	a0,a0,-22 # 8000fa10 <tx_lock>
    80000a2e:	294000ef          	jal	80000cc2 <release>

  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    80000a32:	54fd                	li	s1,-1
    int c = uartgetc();
    80000a34:	f9fff0ef          	jal	800009d2 <uartgetc>
    if(c == -1)
    80000a38:	02950063          	beq	a0,s1,80000a58 <uartintr+0x5e>
      break;
    consoleintr(c);
    80000a3c:	877ff0ef          	jal	800002b2 <consoleintr>
  while(1){
    80000a40:	bfd5                	j	80000a34 <uartintr+0x3a>
    tx_busy = 0;
    80000a42:	00007797          	auipc	a5,0x7
    80000a46:	ec07ad23          	sw	zero,-294(a5) # 8000791c <tx_busy>
    wakeup(&tx_chan);
    80000a4a:	00007517          	auipc	a0,0x7
    80000a4e:	ece50513          	addi	a0,a0,-306 # 80007918 <tx_chan>
    80000a52:	56c010ef          	jal	80001fbe <wakeup>
    80000a56:	bfc1                	j	80000a26 <uartintr+0x2c>
  }
}
    80000a58:	60e2                	ld	ra,24(sp)
    80000a5a:	6442                	ld	s0,16(sp)
    80000a5c:	64a2                	ld	s1,8(sp)
    80000a5e:	6105                	addi	sp,sp,32
    80000a60:	8082                	ret

0000000080000a62 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a62:	1101                	addi	sp,sp,-32
    80000a64:	ec06                	sd	ra,24(sp)
    80000a66:	e822                	sd	s0,16(sp)
    80000a68:	e426                	sd	s1,8(sp)
    80000a6a:	e04a                	sd	s2,0(sp)
    80000a6c:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a6e:	0196b797          	auipc	a5,0x196b
    80000a72:	24278793          	addi	a5,a5,578 # 8196bcb0 <end>
    80000a76:	00f53733          	sltu	a4,a0,a5
    80000a7a:	47c5                	li	a5,17
    80000a7c:	07ee                	slli	a5,a5,0x1b
    80000a7e:	17fd                	addi	a5,a5,-1
    80000a80:	00a7b7b3          	sltu	a5,a5,a0
    80000a84:	8fd9                	or	a5,a5,a4
    80000a86:	ef95                	bnez	a5,80000ac2 <kfree+0x60>
    80000a88:	84aa                	mv	s1,a0
    80000a8a:	03451793          	slli	a5,a0,0x34
    80000a8e:	eb95                	bnez	a5,80000ac2 <kfree+0x60>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a90:	6605                	lui	a2,0x1
    80000a92:	4585                	li	a1,1
    80000a94:	26a000ef          	jal	80000cfe <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a98:	0000f917          	auipc	s2,0xf
    80000a9c:	f9090913          	addi	s2,s2,-112 # 8000fa28 <kmem>
    80000aa0:	854a                	mv	a0,s2
    80000aa2:	18c000ef          	jal	80000c2e <acquire>
  r->next = kmem.freelist;
    80000aa6:	01893783          	ld	a5,24(s2)
    80000aaa:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000aac:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000ab0:	854a                	mv	a0,s2
    80000ab2:	210000ef          	jal	80000cc2 <release>
}
    80000ab6:	60e2                	ld	ra,24(sp)
    80000ab8:	6442                	ld	s0,16(sp)
    80000aba:	64a2                	ld	s1,8(sp)
    80000abc:	6902                	ld	s2,0(sp)
    80000abe:	6105                	addi	sp,sp,32
    80000ac0:	8082                	ret
    panic("kfree");
    80000ac2:	00006517          	auipc	a0,0x6
    80000ac6:	57650513          	addi	a0,a0,1398 # 80007038 <etext+0x38>
    80000aca:	d61ff0ef          	jal	8000082a <panic>

0000000080000ace <freerange>:
{
    80000ace:	7179                	addi	sp,sp,-48
    80000ad0:	f406                	sd	ra,40(sp)
    80000ad2:	f022                	sd	s0,32(sp)
    80000ad4:	ec26                	sd	s1,24(sp)
    80000ad6:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000ad8:	6785                	lui	a5,0x1
    80000ada:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000ade:	00e504b3          	add	s1,a0,a4
    80000ae2:	777d                	lui	a4,0xfffff
    80000ae4:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ae6:	94be                	add	s1,s1,a5
    80000ae8:	0295e263          	bltu	a1,s1,80000b0c <freerange+0x3e>
    80000aec:	e84a                	sd	s2,16(sp)
    80000aee:	e44e                	sd	s3,8(sp)
    80000af0:	e052                	sd	s4,0(sp)
    80000af2:	892e                	mv	s2,a1
    kfree(p);
    80000af4:	8a3a                	mv	s4,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000af6:	89be                	mv	s3,a5
    kfree(p);
    80000af8:	01448533          	add	a0,s1,s4
    80000afc:	f67ff0ef          	jal	80000a62 <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000b00:	94ce                	add	s1,s1,s3
    80000b02:	fe997be3          	bgeu	s2,s1,80000af8 <freerange+0x2a>
    80000b06:	6942                	ld	s2,16(sp)
    80000b08:	69a2                	ld	s3,8(sp)
    80000b0a:	6a02                	ld	s4,0(sp)
}
    80000b0c:	70a2                	ld	ra,40(sp)
    80000b0e:	7402                	ld	s0,32(sp)
    80000b10:	64e2                	ld	s1,24(sp)
    80000b12:	6145                	addi	sp,sp,48
    80000b14:	8082                	ret

0000000080000b16 <kinit>:
{
    80000b16:	1141                	addi	sp,sp,-16
    80000b18:	e406                	sd	ra,8(sp)
    80000b1a:	e022                	sd	s0,0(sp)
    80000b1c:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b1e:	00006597          	auipc	a1,0x6
    80000b22:	52258593          	addi	a1,a1,1314 # 80007040 <etext+0x40>
    80000b26:	0000f517          	auipc	a0,0xf
    80000b2a:	f0250513          	addi	a0,a0,-254 # 8000fa28 <kmem>
    80000b2e:	076000ef          	jal	80000ba4 <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b32:	45c5                	li	a1,17
    80000b34:	05ee                	slli	a1,a1,0x1b
    80000b36:	0196b517          	auipc	a0,0x196b
    80000b3a:	17a50513          	addi	a0,a0,378 # 8196bcb0 <end>
    80000b3e:	f91ff0ef          	jal	80000ace <freerange>
}
    80000b42:	60a2                	ld	ra,8(sp)
    80000b44:	6402                	ld	s0,0(sp)
    80000b46:	0141                	addi	sp,sp,16
    80000b48:	8082                	ret

0000000080000b4a <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b4a:	1101                	addi	sp,sp,-32
    80000b4c:	ec06                	sd	ra,24(sp)
    80000b4e:	e822                	sd	s0,16(sp)
    80000b50:	e426                	sd	s1,8(sp)
    80000b52:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b54:	0000f517          	auipc	a0,0xf
    80000b58:	ed450513          	addi	a0,a0,-300 # 8000fa28 <kmem>
    80000b5c:	0d2000ef          	jal	80000c2e <acquire>
  r = kmem.freelist;
    80000b60:	0000f497          	auipc	s1,0xf
    80000b64:	ee04b483          	ld	s1,-288(s1) # 8000fa40 <kmem+0x18>
  if(r)
    80000b68:	c49d                	beqz	s1,80000b96 <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b6a:	609c                	ld	a5,0(s1)
    80000b6c:	0000f717          	auipc	a4,0xf
    80000b70:	ecf73a23          	sd	a5,-300(a4) # 8000fa40 <kmem+0x18>
  release(&kmem.lock);
    80000b74:	0000f517          	auipc	a0,0xf
    80000b78:	eb450513          	addi	a0,a0,-332 # 8000fa28 <kmem>
    80000b7c:	146000ef          	jal	80000cc2 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b80:	6605                	lui	a2,0x1
    80000b82:	4595                	li	a1,5
    80000b84:	8526                	mv	a0,s1
    80000b86:	178000ef          	jal	80000cfe <memset>
  return (void*)r;
}
    80000b8a:	8526                	mv	a0,s1
    80000b8c:	60e2                	ld	ra,24(sp)
    80000b8e:	6442                	ld	s0,16(sp)
    80000b90:	64a2                	ld	s1,8(sp)
    80000b92:	6105                	addi	sp,sp,32
    80000b94:	8082                	ret
  release(&kmem.lock);
    80000b96:	0000f517          	auipc	a0,0xf
    80000b9a:	e9250513          	addi	a0,a0,-366 # 8000fa28 <kmem>
    80000b9e:	124000ef          	jal	80000cc2 <release>
  if(r)
    80000ba2:	b7e5                	j	80000b8a <kalloc+0x40>

0000000080000ba4 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000ba4:	1141                	addi	sp,sp,-16
    80000ba6:	e406                	sd	ra,8(sp)
    80000ba8:	e022                	sd	s0,0(sp)
    80000baa:	0800                	addi	s0,sp,16
  lk->name = name;
    80000bac:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000bae:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bb2:	00053823          	sd	zero,16(a0)
}
    80000bb6:	60a2                	ld	ra,8(sp)
    80000bb8:	6402                	ld	s0,0(sp)
    80000bba:	0141                	addi	sp,sp,16
    80000bbc:	8082                	ret

0000000080000bbe <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000bbe:	411c                	lw	a5,0(a0)
    80000bc0:	e399                	bnez	a5,80000bc6 <holding+0x8>
    80000bc2:	4501                	li	a0,0
  return r;
}
    80000bc4:	8082                	ret
{
    80000bc6:	1101                	addi	sp,sp,-32
    80000bc8:	ec06                	sd	ra,24(sp)
    80000bca:	e822                	sd	s0,16(sp)
    80000bcc:	e426                	sd	s1,8(sp)
    80000bce:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000bd0:	691c                	ld	a5,16(a0)
    80000bd2:	84be                	mv	s1,a5
    80000bd4:	545000ef          	jal	80001918 <mycpu>
    80000bd8:	40a48533          	sub	a0,s1,a0
    80000bdc:	00153513          	seqz	a0,a0
}
    80000be0:	60e2                	ld	ra,24(sp)
    80000be2:	6442                	ld	s0,16(sp)
    80000be4:	64a2                	ld	s1,8(sp)
    80000be6:	6105                	addi	sp,sp,32
    80000be8:	8082                	ret

0000000080000bea <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000bea:	1101                	addi	sp,sp,-32
    80000bec:	ec06                	sd	ra,24(sp)
    80000bee:	e822                	sd	s0,16(sp)
    80000bf0:	e426                	sd	s1,8(sp)
    80000bf2:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000bf4:	100027f3          	csrr	a5,sstatus
    80000bf8:	84be                	mv	s1,a5
    80000bfa:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000bfe:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c00:	10079073          	csrw	sstatus,a5

  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  intr_off();

  if(mycpu()->noff == 0)
    80000c04:	515000ef          	jal	80001918 <mycpu>
    80000c08:	5d3c                	lw	a5,120(a0)
    80000c0a:	cb99                	beqz	a5,80000c20 <push_off+0x36>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c0c:	50d000ef          	jal	80001918 <mycpu>
    80000c10:	5d3c                	lw	a5,120(a0)
    80000c12:	2785                	addiw	a5,a5,1
    80000c14:	dd3c                	sw	a5,120(a0)
}
    80000c16:	60e2                	ld	ra,24(sp)
    80000c18:	6442                	ld	s0,16(sp)
    80000c1a:	64a2                	ld	s1,8(sp)
    80000c1c:	6105                	addi	sp,sp,32
    80000c1e:	8082                	ret
    mycpu()->intena = old;
    80000c20:	4f9000ef          	jal	80001918 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000c24:	0014d793          	srli	a5,s1,0x1
    80000c28:	8b85                	andi	a5,a5,1
    80000c2a:	dd7c                	sw	a5,124(a0)
    80000c2c:	b7c5                	j	80000c0c <push_off+0x22>

0000000080000c2e <acquire>:
{
    80000c2e:	1101                	addi	sp,sp,-32
    80000c30:	ec06                	sd	ra,24(sp)
    80000c32:	e822                	sd	s0,16(sp)
    80000c34:	e426                	sd	s1,8(sp)
    80000c36:	1000                	addi	s0,sp,32
    80000c38:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c3a:	fb1ff0ef          	jal	80000bea <push_off>
  if(holding(lk))
    80000c3e:	8526                	mv	a0,s1
    80000c40:	f7fff0ef          	jal	80000bbe <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c44:	4705                	li	a4,1
  if(holding(lk))
    80000c46:	e105                	bnez	a0,80000c66 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c48:	87ba                	mv	a5,a4
    80000c4a:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c4e:	2781                	sext.w	a5,a5
    80000c50:	ffe5                	bnez	a5,80000c48 <acquire+0x1a>
  __sync_synchronize();
    80000c52:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80000c56:	4c3000ef          	jal	80001918 <mycpu>
    80000c5a:	e888                	sd	a0,16(s1)
}
    80000c5c:	60e2                	ld	ra,24(sp)
    80000c5e:	6442                	ld	s0,16(sp)
    80000c60:	64a2                	ld	s1,8(sp)
    80000c62:	6105                	addi	sp,sp,32
    80000c64:	8082                	ret
    panic("acquire");
    80000c66:	00006517          	auipc	a0,0x6
    80000c6a:	3e250513          	addi	a0,a0,994 # 80007048 <etext+0x48>
    80000c6e:	bbdff0ef          	jal	8000082a <panic>

0000000080000c72 <pop_off>:

void
pop_off(void)
{
    80000c72:	1141                	addi	sp,sp,-16
    80000c74:	e406                	sd	ra,8(sp)
    80000c76:	e022                	sd	s0,0(sp)
    80000c78:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c7a:	49f000ef          	jal	80001918 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c7e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c82:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000c84:	e39d                	bnez	a5,80000caa <pop_off+0x38>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000c86:	5d3c                	lw	a5,120(a0)
    80000c88:	02f05763          	blez	a5,80000cb6 <pop_off+0x44>
    panic("pop_off");
  c->noff -= 1;
    80000c8c:	37fd                	addiw	a5,a5,-1
    80000c8e:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c90:	eb89                	bnez	a5,80000ca2 <pop_off+0x30>
    80000c92:	5d7c                	lw	a5,124(a0)
    80000c94:	c799                	beqz	a5,80000ca2 <pop_off+0x30>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c96:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c9a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c9e:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000ca2:	60a2                	ld	ra,8(sp)
    80000ca4:	6402                	ld	s0,0(sp)
    80000ca6:	0141                	addi	sp,sp,16
    80000ca8:	8082                	ret
    panic("pop_off - interruptible");
    80000caa:	00006517          	auipc	a0,0x6
    80000cae:	3a650513          	addi	a0,a0,934 # 80007050 <etext+0x50>
    80000cb2:	b79ff0ef          	jal	8000082a <panic>
    panic("pop_off");
    80000cb6:	00006517          	auipc	a0,0x6
    80000cba:	3b250513          	addi	a0,a0,946 # 80007068 <etext+0x68>
    80000cbe:	b6dff0ef          	jal	8000082a <panic>

0000000080000cc2 <release>:
{
    80000cc2:	1101                	addi	sp,sp,-32
    80000cc4:	ec06                	sd	ra,24(sp)
    80000cc6:	e822                	sd	s0,16(sp)
    80000cc8:	e426                	sd	s1,8(sp)
    80000cca:	1000                	addi	s0,sp,32
    80000ccc:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000cce:	ef1ff0ef          	jal	80000bbe <holding>
    80000cd2:	c105                	beqz	a0,80000cf2 <release+0x30>
  lk->cpu = 0;
    80000cd4:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000cd8:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80000cdc:	0310000f          	fence	rw,w
    80000ce0:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000ce4:	f8fff0ef          	jal	80000c72 <pop_off>
}
    80000ce8:	60e2                	ld	ra,24(sp)
    80000cea:	6442                	ld	s0,16(sp)
    80000cec:	64a2                	ld	s1,8(sp)
    80000cee:	6105                	addi	sp,sp,32
    80000cf0:	8082                	ret
    panic("release");
    80000cf2:	00006517          	auipc	a0,0x6
    80000cf6:	37e50513          	addi	a0,a0,894 # 80007070 <etext+0x70>
    80000cfa:	b31ff0ef          	jal	8000082a <panic>

0000000080000cfe <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000cfe:	1141                	addi	sp,sp,-16
    80000d00:	e406                	sd	ra,8(sp)
    80000d02:	e022                	sd	s0,0(sp)
    80000d04:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000d06:	ca19                	beqz	a2,80000d1c <memset+0x1e>
    80000d08:	87aa                	mv	a5,a0
    80000d0a:	1602                	slli	a2,a2,0x20
    80000d0c:	9201                	srli	a2,a2,0x20
    80000d0e:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000d12:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000d16:	0785                	addi	a5,a5,1
    80000d18:	fee79de3          	bne	a5,a4,80000d12 <memset+0x14>
  }
  return dst;
}
    80000d1c:	60a2                	ld	ra,8(sp)
    80000d1e:	6402                	ld	s0,0(sp)
    80000d20:	0141                	addi	sp,sp,16
    80000d22:	8082                	ret

0000000080000d24 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d24:	1141                	addi	sp,sp,-16
    80000d26:	e406                	sd	ra,8(sp)
    80000d28:	e022                	sd	s0,0(sp)
    80000d2a:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000d2c:	c61d                	beqz	a2,80000d5a <memcmp+0x36>
    80000d2e:	1602                	slli	a2,a2,0x20
    80000d30:	9201                	srli	a2,a2,0x20
    80000d32:	00c506b3          	add	a3,a0,a2
    if(*s1 != *s2)
    80000d36:	00054783          	lbu	a5,0(a0)
    80000d3a:	0005c703          	lbu	a4,0(a1)
    80000d3e:	00e79863          	bne	a5,a4,80000d4e <memcmp+0x2a>
      return *s1 - *s2;
    s1++, s2++;
    80000d42:	0505                	addi	a0,a0,1
    80000d44:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000d46:	fed518e3          	bne	a0,a3,80000d36 <memcmp+0x12>
  }

  return 0;
    80000d4a:	4501                	li	a0,0
    80000d4c:	a019                	j	80000d52 <memcmp+0x2e>
      return *s1 - *s2;
    80000d4e:	40e7853b          	subw	a0,a5,a4
}
    80000d52:	60a2                	ld	ra,8(sp)
    80000d54:	6402                	ld	s0,0(sp)
    80000d56:	0141                	addi	sp,sp,16
    80000d58:	8082                	ret
  return 0;
    80000d5a:	4501                	li	a0,0
    80000d5c:	bfdd                	j	80000d52 <memcmp+0x2e>

0000000080000d5e <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000d5e:	1141                	addi	sp,sp,-16
    80000d60:	e406                	sd	ra,8(sp)
    80000d62:	e022                	sd	s0,0(sp)
    80000d64:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000d66:	c205                	beqz	a2,80000d86 <memmove+0x28>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d68:	02a5e363          	bltu	a1,a0,80000d8e <memmove+0x30>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d6c:	1602                	slli	a2,a2,0x20
    80000d6e:	9201                	srli	a2,a2,0x20
    80000d70:	00c587b3          	add	a5,a1,a2
{
    80000d74:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d76:	0585                	addi	a1,a1,1
    80000d78:	0705                	addi	a4,a4,1
    80000d7a:	fff5c683          	lbu	a3,-1(a1)
    80000d7e:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000d82:	feb79ae3          	bne	a5,a1,80000d76 <memmove+0x18>

  return dst;
}
    80000d86:	60a2                	ld	ra,8(sp)
    80000d88:	6402                	ld	s0,0(sp)
    80000d8a:	0141                	addi	sp,sp,16
    80000d8c:	8082                	ret
  if(s < d && s + n > d){
    80000d8e:	02061693          	slli	a3,a2,0x20
    80000d92:	9281                	srli	a3,a3,0x20
    80000d94:	00d58733          	add	a4,a1,a3
    80000d98:	fce57ae3          	bgeu	a0,a4,80000d6c <memmove+0xe>
    d += n;
    80000d9c:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000d9e:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    80000da2:	1782                	slli	a5,a5,0x20
    80000da4:	9381                	srli	a5,a5,0x20
    80000da6:	fff7c793          	not	a5,a5
    80000daa:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000dac:	177d                	addi	a4,a4,-1
    80000dae:	16fd                	addi	a3,a3,-1
    80000db0:	00074603          	lbu	a2,0(a4)
    80000db4:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000db8:	fee79ae3          	bne	a5,a4,80000dac <memmove+0x4e>
    80000dbc:	b7e9                	j	80000d86 <memmove+0x28>

0000000080000dbe <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000dbe:	1141                	addi	sp,sp,-16
    80000dc0:	e406                	sd	ra,8(sp)
    80000dc2:	e022                	sd	s0,0(sp)
    80000dc4:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000dc6:	f99ff0ef          	jal	80000d5e <memmove>
}
    80000dca:	60a2                	ld	ra,8(sp)
    80000dcc:	6402                	ld	s0,0(sp)
    80000dce:	0141                	addi	sp,sp,16
    80000dd0:	8082                	ret

0000000080000dd2 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000dd2:	1141                	addi	sp,sp,-16
    80000dd4:	e406                	sd	ra,8(sp)
    80000dd6:	e022                	sd	s0,0(sp)
    80000dd8:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000dda:	ce11                	beqz	a2,80000df6 <strncmp+0x24>
    80000ddc:	00054783          	lbu	a5,0(a0)
    80000de0:	cf89                	beqz	a5,80000dfa <strncmp+0x28>
    80000de2:	0005c703          	lbu	a4,0(a1)
    80000de6:	00f71a63          	bne	a4,a5,80000dfa <strncmp+0x28>
    n--, p++, q++;
    80000dea:	367d                	addiw	a2,a2,-1
    80000dec:	0505                	addi	a0,a0,1
    80000dee:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000df0:	f675                	bnez	a2,80000ddc <strncmp+0xa>
  if(n == 0)
    return 0;
    80000df2:	4501                	li	a0,0
    80000df4:	a801                	j	80000e04 <strncmp+0x32>
    80000df6:	4501                	li	a0,0
    80000df8:	a031                	j	80000e04 <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    80000dfa:	00054503          	lbu	a0,0(a0)
    80000dfe:	0005c783          	lbu	a5,0(a1)
    80000e02:	9d1d                	subw	a0,a0,a5
}
    80000e04:	60a2                	ld	ra,8(sp)
    80000e06:	6402                	ld	s0,0(sp)
    80000e08:	0141                	addi	sp,sp,16
    80000e0a:	8082                	ret

0000000080000e0c <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000e0c:	1141                	addi	sp,sp,-16
    80000e0e:	e406                	sd	ra,8(sp)
    80000e10:	e022                	sd	s0,0(sp)
    80000e12:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000e14:	87aa                	mv	a5,a0
    80000e16:	a011                	j	80000e1a <strncpy+0xe>
    80000e18:	8636                	mv	a2,a3
    80000e1a:	02c05863          	blez	a2,80000e4a <strncpy+0x3e>
    80000e1e:	fff6069b          	addiw	a3,a2,-1
    80000e22:	8836                	mv	a6,a3
    80000e24:	0785                	addi	a5,a5,1
    80000e26:	0005c703          	lbu	a4,0(a1)
    80000e2a:	fee78fa3          	sb	a4,-1(a5)
    80000e2e:	0585                	addi	a1,a1,1
    80000e30:	f765                	bnez	a4,80000e18 <strncpy+0xc>
    ;
  while(n-- > 0)
    80000e32:	873e                	mv	a4,a5
    80000e34:	01005b63          	blez	a6,80000e4a <strncpy+0x3e>
    80000e38:	9fb1                	addw	a5,a5,a2
    80000e3a:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000e3c:	0705                	addi	a4,a4,1
    80000e3e:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000e42:	40e786bb          	subw	a3,a5,a4
    80000e46:	fed04be3          	bgtz	a3,80000e3c <strncpy+0x30>
  return os;
}
    80000e4a:	60a2                	ld	ra,8(sp)
    80000e4c:	6402                	ld	s0,0(sp)
    80000e4e:	0141                	addi	sp,sp,16
    80000e50:	8082                	ret

0000000080000e52 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000e52:	1141                	addi	sp,sp,-16
    80000e54:	e406                	sd	ra,8(sp)
    80000e56:	e022                	sd	s0,0(sp)
    80000e58:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000e5a:	02c05363          	blez	a2,80000e80 <safestrcpy+0x2e>
    80000e5e:	fff6069b          	addiw	a3,a2,-1
    80000e62:	1682                	slli	a3,a3,0x20
    80000e64:	9281                	srli	a3,a3,0x20
    80000e66:	96ae                	add	a3,a3,a1
    80000e68:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000e6a:	00d58963          	beq	a1,a3,80000e7c <safestrcpy+0x2a>
    80000e6e:	0585                	addi	a1,a1,1
    80000e70:	0785                	addi	a5,a5,1
    80000e72:	fff5c703          	lbu	a4,-1(a1)
    80000e76:	fee78fa3          	sb	a4,-1(a5)
    80000e7a:	fb65                	bnez	a4,80000e6a <safestrcpy+0x18>
    ;
  *s = 0;
    80000e7c:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e80:	60a2                	ld	ra,8(sp)
    80000e82:	6402                	ld	s0,0(sp)
    80000e84:	0141                	addi	sp,sp,16
    80000e86:	8082                	ret

0000000080000e88 <strlen>:

int
strlen(const char *s)
{
    80000e88:	1141                	addi	sp,sp,-16
    80000e8a:	e406                	sd	ra,8(sp)
    80000e8c:	e022                	sd	s0,0(sp)
    80000e8e:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000e90:	00054783          	lbu	a5,0(a0)
    80000e94:	cf91                	beqz	a5,80000eb0 <strlen+0x28>
    80000e96:	00150793          	addi	a5,a0,1
    80000e9a:	86be                	mv	a3,a5
    80000e9c:	0785                	addi	a5,a5,1
    80000e9e:	fff7c703          	lbu	a4,-1(a5)
    80000ea2:	ff65                	bnez	a4,80000e9a <strlen+0x12>
    80000ea4:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    80000ea8:	60a2                	ld	ra,8(sp)
    80000eaa:	6402                	ld	s0,0(sp)
    80000eac:	0141                	addi	sp,sp,16
    80000eae:	8082                	ret
  for(n = 0; s[n]; n++)
    80000eb0:	4501                	li	a0,0
    80000eb2:	bfdd                	j	80000ea8 <strlen+0x20>

0000000080000eb4 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000eb4:	1141                	addi	sp,sp,-16
    80000eb6:	e406                	sd	ra,8(sp)
    80000eb8:	e022                	sd	s0,0(sp)
    80000eba:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000ebc:	249000ef          	jal	80001904 <cpuid>

    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000ec0:	00007717          	auipc	a4,0x7
    80000ec4:	a6070713          	addi	a4,a4,-1440 # 80007920 <started>
  if(cpuid() == 0){
    80000ec8:	c51d                	beqz	a0,80000ef6 <main+0x42>
    while(started == 0)
    80000eca:	431c                	lw	a5,0(a4)
    80000ecc:	2781                	sext.w	a5,a5
    80000ece:	dff5                	beqz	a5,80000eca <main+0x16>
      ;
    __sync_synchronize();
    80000ed0:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    80000ed4:	231000ef          	jal	80001904 <cpuid>
    80000ed8:	85aa                	mv	a1,a0
    80000eda:	00006517          	auipc	a0,0x6
    80000ede:	1be50513          	addi	a0,a0,446 # 80007098 <etext+0x98>
    80000ee2:	e1eff0ef          	jal	80000500 <printf>
    kvminithart();    // turn on paging
    80000ee6:	084000ef          	jal	80000f6a <kvminithart>
    trapinithart();   // install kernel trap vector
    80000eea:	5a8010ef          	jal	80002492 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000eee:	10b040ef          	jal	800057f8 <plicinithart>
  }
  
  scheduler(); 
    80000ef2:	6d5000ef          	jal	80001dc6 <scheduler>
    consoleinit();
    80000ef6:	d30ff0ef          	jal	80000426 <consoleinit>
    printfinit();
    80000efa:	96dff0ef          	jal	80000866 <printfinit>
    printf("\n");
    80000efe:	00006517          	auipc	a0,0x6
    80000f02:	17a50513          	addi	a0,a0,378 # 80007078 <etext+0x78>
    80000f06:	dfaff0ef          	jal	80000500 <printf>
    printf("xv6 kernel is booting\n");
    80000f0a:	00006517          	auipc	a0,0x6
    80000f0e:	17650513          	addi	a0,a0,374 # 80007080 <etext+0x80>
    80000f12:	deeff0ef          	jal	80000500 <printf>
    printf("\n");
    80000f16:	00006517          	auipc	a0,0x6
    80000f1a:	16250513          	addi	a0,a0,354 # 80007078 <etext+0x78>
    80000f1e:	de2ff0ef          	jal	80000500 <printf>
    kinit();         // physical page allocator
    80000f22:	bf5ff0ef          	jal	80000b16 <kinit>
    kvminit();       // create kernel page table
    80000f26:	2d0000ef          	jal	800011f6 <kvminit>
    kvminithart();   // turn on paging
    80000f2a:	040000ef          	jal	80000f6a <kvminithart>
    procinit();      // process table
    80000f2e:	121000ef          	jal	8000184e <procinit>
    trapinit();      // trap vectors
    80000f32:	53c010ef          	jal	8000246e <trapinit>
    trapinithart();  // install kernel trap vector
    80000f36:	55c010ef          	jal	80002492 <trapinithart>
    plicinit();      // set up interrupt controller
    80000f3a:	0a5040ef          	jal	800057de <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000f3e:	0bb040ef          	jal	800057f8 <plicinithart>
    binit();         // buffer cache
    80000f42:	6fd010ef          	jal	80002e3e <binit>
    iinit();         // inode table
    80000f46:	44e020ef          	jal	80003394 <iinit>
    fileinit();      // file table
    80000f4a:	37a030ef          	jal	800042c4 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f4e:	19b040ef          	jal	800058e8 <virtio_disk_init>
    event_table_init(); // initialize event table. Modifications by Z. Liu and Y. Wang, 2025
    80000f52:	61d040ef          	jal	80005d6e <event_table_init>
    userinit();      // first user process
    80000f56:	4ad000ef          	jal	80001c02 <userinit>
    __sync_synchronize();
    80000f5a:	0330000f          	fence	rw,rw
    started = 1;
    80000f5e:	4785                	li	a5,1
    80000f60:	00007717          	auipc	a4,0x7
    80000f64:	9cf72023          	sw	a5,-1600(a4) # 80007920 <started>
    80000f68:	b769                	j	80000ef2 <main+0x3e>

0000000080000f6a <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000f6a:	1141                	addi	sp,sp,-16
    80000f6c:	e406                	sd	ra,8(sp)
    80000f6e:	e022                	sd	s0,0(sp)
    80000f70:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000f72:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000f76:	00007797          	auipc	a5,0x7
    80000f7a:	9b27b783          	ld	a5,-1614(a5) # 80007928 <kernel_pagetable>
    80000f7e:	83b1                	srli	a5,a5,0xc
    80000f80:	577d                	li	a4,-1
    80000f82:	177e                	slli	a4,a4,0x3f
    80000f84:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000f86:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80000f8a:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f8e:	60a2                	ld	ra,8(sp)
    80000f90:	6402                	ld	s0,0(sp)
    80000f92:	0141                	addi	sp,sp,16
    80000f94:	8082                	ret

0000000080000f96 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f96:	7139                	addi	sp,sp,-64
    80000f98:	fc06                	sd	ra,56(sp)
    80000f9a:	f822                	sd	s0,48(sp)
    80000f9c:	f426                	sd	s1,40(sp)
    80000f9e:	f04a                	sd	s2,32(sp)
    80000fa0:	ec4e                	sd	s3,24(sp)
    80000fa2:	e852                	sd	s4,16(sp)
    80000fa4:	e456                	sd	s5,8(sp)
    80000fa6:	e05a                	sd	s6,0(sp)
    80000fa8:	0080                	addi	s0,sp,64
    80000faa:	84aa                	mv	s1,a0
    80000fac:	89ae                	mv	s3,a1
    80000fae:	8b32                	mv	s6,a2
  if(va >= MAXVA)
    80000fb0:	57fd                	li	a5,-1
    80000fb2:	83e9                	srli	a5,a5,0x1a
    80000fb4:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80000fb6:	4ab1                	li	s5,12
  if(va >= MAXVA)
    80000fb8:	04b7e263          	bltu	a5,a1,80000ffc <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80000fbc:	0149d933          	srl	s2,s3,s4
    80000fc0:	1ff97913          	andi	s2,s2,511
    80000fc4:	090e                	slli	s2,s2,0x3
    80000fc6:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80000fc8:	00093483          	ld	s1,0(s2)
    80000fcc:	0014f793          	andi	a5,s1,1
    80000fd0:	cf85                	beqz	a5,80001008 <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000fd2:	80a9                	srli	s1,s1,0xa
    80000fd4:	04b2                	slli	s1,s1,0xc
  for(int level = 2; level > 0; level--) {
    80000fd6:	3a5d                	addiw	s4,s4,-9
    80000fd8:	ff5a12e3          	bne	s4,s5,80000fbc <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80000fdc:	00c9d513          	srli	a0,s3,0xc
    80000fe0:	1ff57513          	andi	a0,a0,511
    80000fe4:	050e                	slli	a0,a0,0x3
    80000fe6:	9526                	add	a0,a0,s1
}
    80000fe8:	70e2                	ld	ra,56(sp)
    80000fea:	7442                	ld	s0,48(sp)
    80000fec:	74a2                	ld	s1,40(sp)
    80000fee:	7902                	ld	s2,32(sp)
    80000ff0:	69e2                	ld	s3,24(sp)
    80000ff2:	6a42                	ld	s4,16(sp)
    80000ff4:	6aa2                	ld	s5,8(sp)
    80000ff6:	6b02                	ld	s6,0(sp)
    80000ff8:	6121                	addi	sp,sp,64
    80000ffa:	8082                	ret
    panic("walk");
    80000ffc:	00006517          	auipc	a0,0x6
    80001000:	0b450513          	addi	a0,a0,180 # 800070b0 <etext+0xb0>
    80001004:	827ff0ef          	jal	8000082a <panic>
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80001008:	020b0263          	beqz	s6,8000102c <walk+0x96>
    8000100c:	b3fff0ef          	jal	80000b4a <kalloc>
    80001010:	84aa                	mv	s1,a0
    80001012:	d979                	beqz	a0,80000fe8 <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    80001014:	6605                	lui	a2,0x1
    80001016:	4581                	li	a1,0
    80001018:	ce7ff0ef          	jal	80000cfe <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    8000101c:	00c4d793          	srli	a5,s1,0xc
    80001020:	07aa                	slli	a5,a5,0xa
    80001022:	0017e793          	ori	a5,a5,1
    80001026:	00f93023          	sd	a5,0(s2)
    8000102a:	b775                	j	80000fd6 <walk+0x40>
        return 0;
    8000102c:	4501                	li	a0,0
    8000102e:	bf6d                	j	80000fe8 <walk+0x52>

0000000080001030 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80001030:	57fd                	li	a5,-1
    80001032:	83e9                	srli	a5,a5,0x1a
    80001034:	00b7f463          	bgeu	a5,a1,8000103c <walkaddr+0xc>
    return 0;
    80001038:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    8000103a:	8082                	ret
{
    8000103c:	1141                	addi	sp,sp,-16
    8000103e:	e406                	sd	ra,8(sp)
    80001040:	e022                	sd	s0,0(sp)
    80001042:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80001044:	4601                	li	a2,0
    80001046:	f51ff0ef          	jal	80000f96 <walk>
  if(pte == 0)
    8000104a:	c901                	beqz	a0,8000105a <walkaddr+0x2a>
  if((*pte & PTE_V) == 0)
    8000104c:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    8000104e:	0117f693          	andi	a3,a5,17
    80001052:	4745                	li	a4,17
    return 0;
    80001054:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80001056:	00e68663          	beq	a3,a4,80001062 <walkaddr+0x32>
}
    8000105a:	60a2                	ld	ra,8(sp)
    8000105c:	6402                	ld	s0,0(sp)
    8000105e:	0141                	addi	sp,sp,16
    80001060:	8082                	ret
  pa = PTE2PA(*pte);
    80001062:	83a9                	srli	a5,a5,0xa
    80001064:	00c79513          	slli	a0,a5,0xc
  return pa;
    80001068:	bfcd                	j	8000105a <walkaddr+0x2a>

000000008000106a <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    8000106a:	715d                	addi	sp,sp,-80
    8000106c:	e486                	sd	ra,72(sp)
    8000106e:	e0a2                	sd	s0,64(sp)
    80001070:	fc26                	sd	s1,56(sp)
    80001072:	f84a                	sd	s2,48(sp)
    80001074:	f44e                	sd	s3,40(sp)
    80001076:	f052                	sd	s4,32(sp)
    80001078:	ec56                	sd	s5,24(sp)
    8000107a:	e85a                	sd	s6,16(sp)
    8000107c:	e45e                	sd	s7,8(sp)
    8000107e:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001080:	03459793          	slli	a5,a1,0x34
    80001084:	eba1                	bnez	a5,800010d4 <mappages+0x6a>
    80001086:	8a2a                	mv	s4,a0
    80001088:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    8000108a:	03461793          	slli	a5,a2,0x34
    8000108e:	eba9                	bnez	a5,800010e0 <mappages+0x76>
    panic("mappages: size not aligned");

  if(size == 0)
    80001090:	ce31                	beqz	a2,800010ec <mappages+0x82>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    80001092:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    80001096:	80060613          	addi	a2,a2,-2048
    8000109a:	00b60933          	add	s2,a2,a1
  a = va;
    8000109e:	84ae                	mv	s1,a1
  for(;;){
    if((pte = walk(pagetable, a, 1)) == 0)
    800010a0:	4b05                	li	s6,1
    800010a2:	40b689b3          	sub	s3,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    800010a6:	6b85                	lui	s7,0x1
    if((pte = walk(pagetable, a, 1)) == 0)
    800010a8:	865a                	mv	a2,s6
    800010aa:	85a6                	mv	a1,s1
    800010ac:	8552                	mv	a0,s4
    800010ae:	ee9ff0ef          	jal	80000f96 <walk>
    800010b2:	c929                	beqz	a0,80001104 <mappages+0x9a>
    if(*pte & PTE_V)
    800010b4:	611c                	ld	a5,0(a0)
    800010b6:	8b85                	andi	a5,a5,1
    800010b8:	e3a1                	bnez	a5,800010f8 <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800010ba:	013487b3          	add	a5,s1,s3
    800010be:	83b1                	srli	a5,a5,0xc
    800010c0:	07aa                	slli	a5,a5,0xa
    800010c2:	0157e7b3          	or	a5,a5,s5
    800010c6:	0017e793          	ori	a5,a5,1
    800010ca:	e11c                	sd	a5,0(a0)
    if(a == last)
    800010cc:	05248863          	beq	s1,s2,8000111c <mappages+0xb2>
    a += PGSIZE;
    800010d0:	94de                	add	s1,s1,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    800010d2:	bfd9                	j	800010a8 <mappages+0x3e>
    panic("mappages: va not aligned");
    800010d4:	00006517          	auipc	a0,0x6
    800010d8:	fe450513          	addi	a0,a0,-28 # 800070b8 <etext+0xb8>
    800010dc:	f4eff0ef          	jal	8000082a <panic>
    panic("mappages: size not aligned");
    800010e0:	00006517          	auipc	a0,0x6
    800010e4:	ff850513          	addi	a0,a0,-8 # 800070d8 <etext+0xd8>
    800010e8:	f42ff0ef          	jal	8000082a <panic>
    panic("mappages: size");
    800010ec:	00006517          	auipc	a0,0x6
    800010f0:	00c50513          	addi	a0,a0,12 # 800070f8 <etext+0xf8>
    800010f4:	f36ff0ef          	jal	8000082a <panic>
      panic("mappages: remap");
    800010f8:	00006517          	auipc	a0,0x6
    800010fc:	01050513          	addi	a0,a0,16 # 80007108 <etext+0x108>
    80001100:	f2aff0ef          	jal	8000082a <panic>
      return -1;
    80001104:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001106:	60a6                	ld	ra,72(sp)
    80001108:	6406                	ld	s0,64(sp)
    8000110a:	74e2                	ld	s1,56(sp)
    8000110c:	7942                	ld	s2,48(sp)
    8000110e:	79a2                	ld	s3,40(sp)
    80001110:	7a02                	ld	s4,32(sp)
    80001112:	6ae2                	ld	s5,24(sp)
    80001114:	6b42                	ld	s6,16(sp)
    80001116:	6ba2                	ld	s7,8(sp)
    80001118:	6161                	addi	sp,sp,80
    8000111a:	8082                	ret
  return 0;
    8000111c:	4501                	li	a0,0
    8000111e:	b7e5                	j	80001106 <mappages+0x9c>

0000000080001120 <kvmmap>:
{
    80001120:	1141                	addi	sp,sp,-16
    80001122:	e406                	sd	ra,8(sp)
    80001124:	e022                	sd	s0,0(sp)
    80001126:	0800                	addi	s0,sp,16
    80001128:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    8000112a:	86b2                	mv	a3,a2
    8000112c:	863e                	mv	a2,a5
    8000112e:	f3dff0ef          	jal	8000106a <mappages>
    80001132:	e509                	bnez	a0,8000113c <kvmmap+0x1c>
}
    80001134:	60a2                	ld	ra,8(sp)
    80001136:	6402                	ld	s0,0(sp)
    80001138:	0141                	addi	sp,sp,16
    8000113a:	8082                	ret
    panic("kvmmap");
    8000113c:	00006517          	auipc	a0,0x6
    80001140:	fdc50513          	addi	a0,a0,-36 # 80007118 <etext+0x118>
    80001144:	ee6ff0ef          	jal	8000082a <panic>

0000000080001148 <kvmmake>:
{
    80001148:	1101                	addi	sp,sp,-32
    8000114a:	ec06                	sd	ra,24(sp)
    8000114c:	e822                	sd	s0,16(sp)
    8000114e:	e426                	sd	s1,8(sp)
    80001150:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    80001152:	9f9ff0ef          	jal	80000b4a <kalloc>
    80001156:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    80001158:	6605                	lui	a2,0x1
    8000115a:	4581                	li	a1,0
    8000115c:	ba3ff0ef          	jal	80000cfe <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001160:	4719                	li	a4,6
    80001162:	6685                	lui	a3,0x1
    80001164:	10000637          	lui	a2,0x10000
    80001168:	85b2                	mv	a1,a2
    8000116a:	8526                	mv	a0,s1
    8000116c:	fb5ff0ef          	jal	80001120 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001170:	4719                	li	a4,6
    80001172:	6685                	lui	a3,0x1
    80001174:	10001637          	lui	a2,0x10001
    80001178:	85b2                	mv	a1,a2
    8000117a:	8526                	mv	a0,s1
    8000117c:	fa5ff0ef          	jal	80001120 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001180:	4719                	li	a4,6
    80001182:	040006b7          	lui	a3,0x4000
    80001186:	0c000637          	lui	a2,0xc000
    8000118a:	85b2                	mv	a1,a2
    8000118c:	8526                	mv	a0,s1
    8000118e:	f93ff0ef          	jal	80001120 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    80001192:	4729                	li	a4,10
    80001194:	80006697          	auipc	a3,0x80006
    80001198:	e6c68693          	addi	a3,a3,-404 # 7000 <_entry-0x7fff9000>
    8000119c:	4605                	li	a2,1
    8000119e:	067e                	slli	a2,a2,0x1f
    800011a0:	85b2                	mv	a1,a2
    800011a2:	8526                	mv	a0,s1
    800011a4:	f7dff0ef          	jal	80001120 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    800011a8:	4719                	li	a4,6
    800011aa:	00006697          	auipc	a3,0x6
    800011ae:	e5668693          	addi	a3,a3,-426 # 80007000 <etext>
    800011b2:	47c5                	li	a5,17
    800011b4:	07ee                	slli	a5,a5,0x1b
    800011b6:	40d786b3          	sub	a3,a5,a3
    800011ba:	00006617          	auipc	a2,0x6
    800011be:	e4660613          	addi	a2,a2,-442 # 80007000 <etext>
    800011c2:	85b2                	mv	a1,a2
    800011c4:	8526                	mv	a0,s1
    800011c6:	f5bff0ef          	jal	80001120 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800011ca:	4729                	li	a4,10
    800011cc:	6685                	lui	a3,0x1
    800011ce:	00005617          	auipc	a2,0x5
    800011d2:	e3260613          	addi	a2,a2,-462 # 80006000 <_trampoline>
    800011d6:	040005b7          	lui	a1,0x4000
    800011da:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800011dc:	05b2                	slli	a1,a1,0xc
    800011de:	8526                	mv	a0,s1
    800011e0:	f41ff0ef          	jal	80001120 <kvmmap>
  proc_mapstacks(kpgtbl);
    800011e4:	8526                	mv	a0,s1
    800011e6:	5c4000ef          	jal	800017aa <proc_mapstacks>
}
    800011ea:	8526                	mv	a0,s1
    800011ec:	60e2                	ld	ra,24(sp)
    800011ee:	6442                	ld	s0,16(sp)
    800011f0:	64a2                	ld	s1,8(sp)
    800011f2:	6105                	addi	sp,sp,32
    800011f4:	8082                	ret

00000000800011f6 <kvminit>:
{
    800011f6:	1141                	addi	sp,sp,-16
    800011f8:	e406                	sd	ra,8(sp)
    800011fa:	e022                	sd	s0,0(sp)
    800011fc:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800011fe:	f4bff0ef          	jal	80001148 <kvmmake>
    80001202:	00006797          	auipc	a5,0x6
    80001206:	72a7b323          	sd	a0,1830(a5) # 80007928 <kernel_pagetable>
}
    8000120a:	60a2                	ld	ra,8(sp)
    8000120c:	6402                	ld	s0,0(sp)
    8000120e:	0141                	addi	sp,sp,16
    80001210:	8082                	ret

0000000080001212 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001212:	1101                	addi	sp,sp,-32
    80001214:	ec06                	sd	ra,24(sp)
    80001216:	e822                	sd	s0,16(sp)
    80001218:	e426                	sd	s1,8(sp)
    8000121a:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    8000121c:	92fff0ef          	jal	80000b4a <kalloc>
    80001220:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001222:	c509                	beqz	a0,8000122c <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80001224:	6605                	lui	a2,0x1
    80001226:	4581                	li	a1,0
    80001228:	ad7ff0ef          	jal	80000cfe <memset>
  return pagetable;
}
    8000122c:	8526                	mv	a0,s1
    8000122e:	60e2                	ld	ra,24(sp)
    80001230:	6442                	ld	s0,16(sp)
    80001232:	64a2                	ld	s1,8(sp)
    80001234:	6105                	addi	sp,sp,32
    80001236:	8082                	ret

0000000080001238 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001238:	7139                	addi	sp,sp,-64
    8000123a:	fc06                	sd	ra,56(sp)
    8000123c:	f822                	sd	s0,48(sp)
    8000123e:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001240:	03459793          	slli	a5,a1,0x34
    80001244:	e38d                	bnez	a5,80001266 <uvmunmap+0x2e>
    80001246:	f04a                	sd	s2,32(sp)
    80001248:	ec4e                	sd	s3,24(sp)
    8000124a:	e852                	sd	s4,16(sp)
    8000124c:	e456                	sd	s5,8(sp)
    8000124e:	e05a                	sd	s6,0(sp)
    80001250:	8a2a                	mv	s4,a0
    80001252:	892e                	mv	s2,a1
    80001254:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001256:	0632                	slli	a2,a2,0xc
    80001258:	00b609b3          	add	s3,a2,a1
    8000125c:	6b05                	lui	s6,0x1
    8000125e:	0535f963          	bgeu	a1,s3,800012b0 <uvmunmap+0x78>
    80001262:	f426                	sd	s1,40(sp)
    80001264:	a015                	j	80001288 <uvmunmap+0x50>
    80001266:	f426                	sd	s1,40(sp)
    80001268:	f04a                	sd	s2,32(sp)
    8000126a:	ec4e                	sd	s3,24(sp)
    8000126c:	e852                	sd	s4,16(sp)
    8000126e:	e456                	sd	s5,8(sp)
    80001270:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    80001272:	00006517          	auipc	a0,0x6
    80001276:	eae50513          	addi	a0,a0,-338 # 80007120 <etext+0x120>
    8000127a:	db0ff0ef          	jal	8000082a <panic>
      continue;
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    8000127e:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001282:	995a                	add	s2,s2,s6
    80001284:	03397563          	bgeu	s2,s3,800012ae <uvmunmap+0x76>
    if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    80001288:	4601                	li	a2,0
    8000128a:	85ca                	mv	a1,s2
    8000128c:	8552                	mv	a0,s4
    8000128e:	d09ff0ef          	jal	80000f96 <walk>
    80001292:	84aa                	mv	s1,a0
    80001294:	d57d                	beqz	a0,80001282 <uvmunmap+0x4a>
    if((*pte & PTE_V) == 0)  // has physical page been allocated?
    80001296:	611c                	ld	a5,0(a0)
    80001298:	0017f713          	andi	a4,a5,1
    8000129c:	d37d                	beqz	a4,80001282 <uvmunmap+0x4a>
    if(do_free){
    8000129e:	fe0a80e3          	beqz	s5,8000127e <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    800012a2:	83a9                	srli	a5,a5,0xa
      kfree((void*)pa);
    800012a4:	00c79513          	slli	a0,a5,0xc
    800012a8:	fbaff0ef          	jal	80000a62 <kfree>
    800012ac:	bfc9                	j	8000127e <uvmunmap+0x46>
    800012ae:	74a2                	ld	s1,40(sp)
    800012b0:	7902                	ld	s2,32(sp)
    800012b2:	69e2                	ld	s3,24(sp)
    800012b4:	6a42                	ld	s4,16(sp)
    800012b6:	6aa2                	ld	s5,8(sp)
    800012b8:	6b02                	ld	s6,0(sp)
  }
}
    800012ba:	70e2                	ld	ra,56(sp)
    800012bc:	7442                	ld	s0,48(sp)
    800012be:	6121                	addi	sp,sp,64
    800012c0:	8082                	ret

00000000800012c2 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800012c2:	1101                	addi	sp,sp,-32
    800012c4:	ec06                	sd	ra,24(sp)
    800012c6:	e822                	sd	s0,16(sp)
    800012c8:	e426                	sd	s1,8(sp)
    800012ca:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800012cc:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800012ce:	00b67d63          	bgeu	a2,a1,800012e8 <uvmdealloc+0x26>
    800012d2:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800012d4:	6785                	lui	a5,0x1
    800012d6:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012d8:	00f60733          	add	a4,a2,a5
    800012dc:	76fd                	lui	a3,0xfffff
    800012de:	8f75                	and	a4,a4,a3
    800012e0:	97ae                	add	a5,a5,a1
    800012e2:	8ff5                	and	a5,a5,a3
    800012e4:	00f76863          	bltu	a4,a5,800012f4 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800012e8:	8526                	mv	a0,s1
    800012ea:	60e2                	ld	ra,24(sp)
    800012ec:	6442                	ld	s0,16(sp)
    800012ee:	64a2                	ld	s1,8(sp)
    800012f0:	6105                	addi	sp,sp,32
    800012f2:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800012f4:	8f99                	sub	a5,a5,a4
    800012f6:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800012f8:	4685                	li	a3,1
    800012fa:	0007861b          	sext.w	a2,a5
    800012fe:	85ba                	mv	a1,a4
    80001300:	f39ff0ef          	jal	80001238 <uvmunmap>
    80001304:	b7d5                	j	800012e8 <uvmdealloc+0x26>

0000000080001306 <uvmalloc>:
  if(newsz < oldsz)
    80001306:	0ab66163          	bltu	a2,a1,800013a8 <uvmalloc+0xa2>
{
    8000130a:	715d                	addi	sp,sp,-80
    8000130c:	e486                	sd	ra,72(sp)
    8000130e:	e0a2                	sd	s0,64(sp)
    80001310:	f84a                	sd	s2,48(sp)
    80001312:	f052                	sd	s4,32(sp)
    80001314:	ec56                	sd	s5,24(sp)
    80001316:	e45e                	sd	s7,8(sp)
    80001318:	0880                	addi	s0,sp,80
    8000131a:	8aaa                	mv	s5,a0
    8000131c:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    8000131e:	6785                	lui	a5,0x1
    80001320:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001322:	95be                	add	a1,a1,a5
    80001324:	77fd                	lui	a5,0xfffff
    80001326:	00f5f933          	and	s2,a1,a5
    8000132a:	8bca                	mv	s7,s2
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000132c:	08c97063          	bgeu	s2,a2,800013ac <uvmalloc+0xa6>
    80001330:	fc26                	sd	s1,56(sp)
    80001332:	f44e                	sd	s3,40(sp)
    80001334:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    80001336:	6985                	lui	s3,0x1
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001338:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    8000133c:	80fff0ef          	jal	80000b4a <kalloc>
    80001340:	84aa                	mv	s1,a0
    if(mem == 0){
    80001342:	c50d                	beqz	a0,8000136c <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    80001344:	864e                	mv	a2,s3
    80001346:	4581                	li	a1,0
    80001348:	9b7ff0ef          	jal	80000cfe <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    8000134c:	875a                	mv	a4,s6
    8000134e:	86a6                	mv	a3,s1
    80001350:	864e                	mv	a2,s3
    80001352:	85ca                	mv	a1,s2
    80001354:	8556                	mv	a0,s5
    80001356:	d15ff0ef          	jal	8000106a <mappages>
    8000135a:	e915                	bnez	a0,8000138e <uvmalloc+0x88>
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000135c:	994e                	add	s2,s2,s3
    8000135e:	fd496fe3          	bltu	s2,s4,8000133c <uvmalloc+0x36>
  return newsz;
    80001362:	8552                	mv	a0,s4
    80001364:	74e2                	ld	s1,56(sp)
    80001366:	79a2                	ld	s3,40(sp)
    80001368:	6b42                	ld	s6,16(sp)
    8000136a:	a811                	j	8000137e <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    8000136c:	865e                	mv	a2,s7
    8000136e:	85ca                	mv	a1,s2
    80001370:	8556                	mv	a0,s5
    80001372:	f51ff0ef          	jal	800012c2 <uvmdealloc>
      return 0;
    80001376:	4501                	li	a0,0
    80001378:	74e2                	ld	s1,56(sp)
    8000137a:	79a2                	ld	s3,40(sp)
    8000137c:	6b42                	ld	s6,16(sp)
}
    8000137e:	60a6                	ld	ra,72(sp)
    80001380:	6406                	ld	s0,64(sp)
    80001382:	7942                	ld	s2,48(sp)
    80001384:	7a02                	ld	s4,32(sp)
    80001386:	6ae2                	ld	s5,24(sp)
    80001388:	6ba2                	ld	s7,8(sp)
    8000138a:	6161                	addi	sp,sp,80
    8000138c:	8082                	ret
      kfree(mem);
    8000138e:	8526                	mv	a0,s1
    80001390:	ed2ff0ef          	jal	80000a62 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001394:	865e                	mv	a2,s7
    80001396:	85ca                	mv	a1,s2
    80001398:	8556                	mv	a0,s5
    8000139a:	f29ff0ef          	jal	800012c2 <uvmdealloc>
      return 0;
    8000139e:	4501                	li	a0,0
    800013a0:	74e2                	ld	s1,56(sp)
    800013a2:	79a2                	ld	s3,40(sp)
    800013a4:	6b42                	ld	s6,16(sp)
    800013a6:	bfe1                	j	8000137e <uvmalloc+0x78>
    return oldsz;
    800013a8:	852e                	mv	a0,a1
}
    800013aa:	8082                	ret
  return newsz;
    800013ac:	8532                	mv	a0,a2
    800013ae:	bfc1                	j	8000137e <uvmalloc+0x78>

00000000800013b0 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800013b0:	7179                	addi	sp,sp,-48
    800013b2:	f406                	sd	ra,40(sp)
    800013b4:	f022                	sd	s0,32(sp)
    800013b6:	ec26                	sd	s1,24(sp)
    800013b8:	e84a                	sd	s2,16(sp)
    800013ba:	e44e                	sd	s3,8(sp)
    800013bc:	1800                	addi	s0,sp,48
    800013be:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    800013c0:	84aa                	mv	s1,a0
    800013c2:	6905                	lui	s2,0x1
    800013c4:	992a                	add	s2,s2,a0
    800013c6:	a811                	j	800013da <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if(pte & PTE_V){
      panic("freewalk: leaf");
    800013c8:	00006517          	auipc	a0,0x6
    800013cc:	d7050513          	addi	a0,a0,-656 # 80007138 <etext+0x138>
    800013d0:	c5aff0ef          	jal	8000082a <panic>
  for(int i = 0; i < 512; i++){
    800013d4:	04a1                	addi	s1,s1,8
    800013d6:	03248163          	beq	s1,s2,800013f8 <freewalk+0x48>
    pte_t pte = pagetable[i];
    800013da:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800013dc:	0017f713          	andi	a4,a5,1
    800013e0:	db75                	beqz	a4,800013d4 <freewalk+0x24>
    800013e2:	00e7f713          	andi	a4,a5,14
    800013e6:	f36d                	bnez	a4,800013c8 <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    800013e8:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800013ea:	00c79513          	slli	a0,a5,0xc
    800013ee:	fc3ff0ef          	jal	800013b0 <freewalk>
      pagetable[i] = 0;
    800013f2:	0004b023          	sd	zero,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800013f6:	bff9                	j	800013d4 <freewalk+0x24>
    }
  }
  kfree((void*)pagetable);
    800013f8:	854e                	mv	a0,s3
    800013fa:	e68ff0ef          	jal	80000a62 <kfree>
}
    800013fe:	70a2                	ld	ra,40(sp)
    80001400:	7402                	ld	s0,32(sp)
    80001402:	64e2                	ld	s1,24(sp)
    80001404:	6942                	ld	s2,16(sp)
    80001406:	69a2                	ld	s3,8(sp)
    80001408:	6145                	addi	sp,sp,48
    8000140a:	8082                	ret

000000008000140c <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    8000140c:	1101                	addi	sp,sp,-32
    8000140e:	ec06                	sd	ra,24(sp)
    80001410:	e822                	sd	s0,16(sp)
    80001412:	e426                	sd	s1,8(sp)
    80001414:	1000                	addi	s0,sp,32
    80001416:	84aa                	mv	s1,a0
  if(sz > 0)
    80001418:	e989                	bnez	a1,8000142a <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    8000141a:	8526                	mv	a0,s1
    8000141c:	f95ff0ef          	jal	800013b0 <freewalk>
}
    80001420:	60e2                	ld	ra,24(sp)
    80001422:	6442                	ld	s0,16(sp)
    80001424:	64a2                	ld	s1,8(sp)
    80001426:	6105                	addi	sp,sp,32
    80001428:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    8000142a:	6785                	lui	a5,0x1
    8000142c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000142e:	95be                	add	a1,a1,a5
    80001430:	4685                	li	a3,1
    80001432:	00c5d613          	srli	a2,a1,0xc
    80001436:	4581                	li	a1,0
    80001438:	e01ff0ef          	jal	80001238 <uvmunmap>
    8000143c:	bff9                	j	8000141a <uvmfree+0xe>

000000008000143e <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    8000143e:	ca59                	beqz	a2,800014d4 <uvmcopy+0x96>
{
    80001440:	715d                	addi	sp,sp,-80
    80001442:	e486                	sd	ra,72(sp)
    80001444:	e0a2                	sd	s0,64(sp)
    80001446:	fc26                	sd	s1,56(sp)
    80001448:	f84a                	sd	s2,48(sp)
    8000144a:	f44e                	sd	s3,40(sp)
    8000144c:	f052                	sd	s4,32(sp)
    8000144e:	ec56                	sd	s5,24(sp)
    80001450:	e85a                	sd	s6,16(sp)
    80001452:	e45e                	sd	s7,8(sp)
    80001454:	0880                	addi	s0,sp,80
    80001456:	8b2a                	mv	s6,a0
    80001458:	8bae                	mv	s7,a1
    8000145a:	8ab2                	mv	s5,a2
  for(i = 0; i < sz; i += PGSIZE){
    8000145c:	4481                	li	s1,0
      continue;   // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    8000145e:	6a05                	lui	s4,0x1
    80001460:	a021                	j	80001468 <uvmcopy+0x2a>
  for(i = 0; i < sz; i += PGSIZE){
    80001462:	94d2                	add	s1,s1,s4
    80001464:	0554fc63          	bgeu	s1,s5,800014bc <uvmcopy+0x7e>
    if((pte = walk(old, i, 0)) == 0)
    80001468:	4601                	li	a2,0
    8000146a:	85a6                	mv	a1,s1
    8000146c:	855a                	mv	a0,s6
    8000146e:	b29ff0ef          	jal	80000f96 <walk>
    80001472:	d965                	beqz	a0,80001462 <uvmcopy+0x24>
    if((*pte & PTE_V) == 0)
    80001474:	00053983          	ld	s3,0(a0)
    80001478:	0019f793          	andi	a5,s3,1
    8000147c:	d3fd                	beqz	a5,80001462 <uvmcopy+0x24>
    if((mem = kalloc()) == 0)
    8000147e:	eccff0ef          	jal	80000b4a <kalloc>
    80001482:	892a                	mv	s2,a0
    80001484:	c11d                	beqz	a0,800014aa <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    80001486:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char*)pa, PGSIZE);
    8000148a:	8652                	mv	a2,s4
    8000148c:	05b2                	slli	a1,a1,0xc
    8000148e:	8d1ff0ef          	jal	80000d5e <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    80001492:	3ff9f713          	andi	a4,s3,1023
    80001496:	86ca                	mv	a3,s2
    80001498:	8652                	mv	a2,s4
    8000149a:	85a6                	mv	a1,s1
    8000149c:	855e                	mv	a0,s7
    8000149e:	bcdff0ef          	jal	8000106a <mappages>
    800014a2:	d161                	beqz	a0,80001462 <uvmcopy+0x24>
      kfree(mem);
    800014a4:	854a                	mv	a0,s2
    800014a6:	dbcff0ef          	jal	80000a62 <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800014aa:	4685                	li	a3,1
    800014ac:	00c4d613          	srli	a2,s1,0xc
    800014b0:	4581                	li	a1,0
    800014b2:	855e                	mv	a0,s7
    800014b4:	d85ff0ef          	jal	80001238 <uvmunmap>
  return -1;
    800014b8:	557d                	li	a0,-1
    800014ba:	a011                	j	800014be <uvmcopy+0x80>
  return 0;
    800014bc:	4501                	li	a0,0
}
    800014be:	60a6                	ld	ra,72(sp)
    800014c0:	6406                	ld	s0,64(sp)
    800014c2:	74e2                	ld	s1,56(sp)
    800014c4:	7942                	ld	s2,48(sp)
    800014c6:	79a2                	ld	s3,40(sp)
    800014c8:	7a02                	ld	s4,32(sp)
    800014ca:	6ae2                	ld	s5,24(sp)
    800014cc:	6b42                	ld	s6,16(sp)
    800014ce:	6ba2                	ld	s7,8(sp)
    800014d0:	6161                	addi	sp,sp,80
    800014d2:	8082                	ret
  return 0;
    800014d4:	4501                	li	a0,0
}
    800014d6:	8082                	ret

00000000800014d8 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800014d8:	1141                	addi	sp,sp,-16
    800014da:	e406                	sd	ra,8(sp)
    800014dc:	e022                	sd	s0,0(sp)
    800014de:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    800014e0:	4601                	li	a2,0
    800014e2:	ab5ff0ef          	jal	80000f96 <walk>
  if(pte == 0)
    800014e6:	c901                	beqz	a0,800014f6 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800014e8:	611c                	ld	a5,0(a0)
    800014ea:	9bbd                	andi	a5,a5,-17
    800014ec:	e11c                	sd	a5,0(a0)
}
    800014ee:	60a2                	ld	ra,8(sp)
    800014f0:	6402                	ld	s0,0(sp)
    800014f2:	0141                	addi	sp,sp,16
    800014f4:	8082                	ret
    panic("uvmclear");
    800014f6:	00006517          	auipc	a0,0x6
    800014fa:	c5250513          	addi	a0,a0,-942 # 80007148 <etext+0x148>
    800014fe:	b2cff0ef          	jal	8000082a <panic>

0000000080001502 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80001502:	cac5                	beqz	a3,800015b2 <copyinstr+0xb0>
{
    80001504:	715d                	addi	sp,sp,-80
    80001506:	e486                	sd	ra,72(sp)
    80001508:	e0a2                	sd	s0,64(sp)
    8000150a:	fc26                	sd	s1,56(sp)
    8000150c:	f84a                	sd	s2,48(sp)
    8000150e:	f44e                	sd	s3,40(sp)
    80001510:	f052                	sd	s4,32(sp)
    80001512:	ec56                	sd	s5,24(sp)
    80001514:	e85a                	sd	s6,16(sp)
    80001516:	e45e                	sd	s7,8(sp)
    80001518:	0880                	addi	s0,sp,80
    8000151a:	8aaa                	mv	s5,a0
    8000151c:	84ae                	mv	s1,a1
    8000151e:	8bb2                	mv	s7,a2
    80001520:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    80001522:	7b7d                	lui	s6,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80001524:	6a05                	lui	s4,0x1
    80001526:	a82d                	j	80001560 <copyinstr+0x5e>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    80001528:	00078023          	sb	zero,0(a5)
        got_null = 1;
    8000152c:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    8000152e:	0017c793          	xori	a5,a5,1
    80001532:	40f0053b          	negw	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    80001536:	60a6                	ld	ra,72(sp)
    80001538:	6406                	ld	s0,64(sp)
    8000153a:	74e2                	ld	s1,56(sp)
    8000153c:	7942                	ld	s2,48(sp)
    8000153e:	79a2                	ld	s3,40(sp)
    80001540:	7a02                	ld	s4,32(sp)
    80001542:	6ae2                	ld	s5,24(sp)
    80001544:	6b42                	ld	s6,16(sp)
    80001546:	6ba2                	ld	s7,8(sp)
    80001548:	6161                	addi	sp,sp,80
    8000154a:	8082                	ret
    8000154c:	fff98713          	addi	a4,s3,-1 # fff <_entry-0x7ffff001>
    80001550:	9726                	add	a4,a4,s1
      --max;
    80001552:	40b709b3          	sub	s3,a4,a1
    srcva = va0 + PGSIZE;
    80001556:	01490bb3          	add	s7,s2,s4
  while(got_null == 0 && max > 0){
    8000155a:	04e58463          	beq	a1,a4,800015a2 <copyinstr+0xa0>
{
    8000155e:	84be                	mv	s1,a5
    va0 = PGROUNDDOWN(srcva);
    80001560:	016bf933          	and	s2,s7,s6
    pa0 = walkaddr(pagetable, va0);
    80001564:	85ca                	mv	a1,s2
    80001566:	8556                	mv	a0,s5
    80001568:	ac9ff0ef          	jal	80001030 <walkaddr>
    if(pa0 == 0)
    8000156c:	cd0d                	beqz	a0,800015a6 <copyinstr+0xa4>
    n = PGSIZE - (srcva - va0);
    8000156e:	417906b3          	sub	a3,s2,s7
    80001572:	96d2                	add	a3,a3,s4
    if(n > max)
    80001574:	00d9f363          	bgeu	s3,a3,8000157a <copyinstr+0x78>
    80001578:	86ce                	mv	a3,s3
    while(n > 0){
    8000157a:	ca85                	beqz	a3,800015aa <copyinstr+0xa8>
    char *p = (char *) (pa0 + (srcva - va0));
    8000157c:	01750633          	add	a2,a0,s7
    80001580:	41260633          	sub	a2,a2,s2
    80001584:	87a6                	mv	a5,s1
      if(*p == '\0'){
    80001586:	8e05                	sub	a2,a2,s1
    while(n > 0){
    80001588:	96a6                	add	a3,a3,s1
    8000158a:	85be                	mv	a1,a5
      if(*p == '\0'){
    8000158c:	00f60733          	add	a4,a2,a5
    80001590:	00074703          	lbu	a4,0(a4)
    80001594:	db51                	beqz	a4,80001528 <copyinstr+0x26>
        *dst = *p;
    80001596:	00e78023          	sb	a4,0(a5)
      dst++;
    8000159a:	0785                	addi	a5,a5,1
    while(n > 0){
    8000159c:	fed797e3          	bne	a5,a3,8000158a <copyinstr+0x88>
    800015a0:	b775                	j	8000154c <copyinstr+0x4a>
    800015a2:	4781                	li	a5,0
    800015a4:	b769                	j	8000152e <copyinstr+0x2c>
      return -1;
    800015a6:	557d                	li	a0,-1
    800015a8:	b779                	j	80001536 <copyinstr+0x34>
    srcva = va0 + PGSIZE;
    800015aa:	6b85                	lui	s7,0x1
    800015ac:	9bca                	add	s7,s7,s2
    800015ae:	87a6                	mv	a5,s1
    800015b0:	b77d                	j	8000155e <copyinstr+0x5c>
  int got_null = 0;
    800015b2:	4781                	li	a5,0
  if(got_null){
    800015b4:	0017c793          	xori	a5,a5,1
    800015b8:	40f0053b          	negw	a0,a5
}
    800015bc:	8082                	ret

00000000800015be <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    800015be:	1141                	addi	sp,sp,-16
    800015c0:	e406                	sd	ra,8(sp)
    800015c2:	e022                	sd	s0,0(sp)
    800015c4:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    800015c6:	4601                	li	a2,0
    800015c8:	9cfff0ef          	jal	80000f96 <walk>
  if (pte == 0) {
    800015cc:	c119                	beqz	a0,800015d2 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V){
    800015ce:	6108                	ld	a0,0(a0)
    800015d0:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    800015d2:	60a2                	ld	ra,8(sp)
    800015d4:	6402                	ld	s0,0(sp)
    800015d6:	0141                	addi	sp,sp,16
    800015d8:	8082                	ret

00000000800015da <vmfault>:
{
    800015da:	7179                	addi	sp,sp,-48
    800015dc:	f406                	sd	ra,40(sp)
    800015de:	f022                	sd	s0,32(sp)
    800015e0:	e84a                	sd	s2,16(sp)
    800015e2:	e44e                	sd	s3,8(sp)
    800015e4:	1800                	addi	s0,sp,48
    800015e6:	89aa                	mv	s3,a0
    800015e8:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800015ea:	34e000ef          	jal	80001938 <myproc>
  if (va >= p->sz)
    800015ee:	653c                	ld	a5,72(a0)
    800015f0:	00f96a63          	bltu	s2,a5,80001604 <vmfault+0x2a>
    return 0;
    800015f4:	4981                	li	s3,0
}
    800015f6:	854e                	mv	a0,s3
    800015f8:	70a2                	ld	ra,40(sp)
    800015fa:	7402                	ld	s0,32(sp)
    800015fc:	6942                	ld	s2,16(sp)
    800015fe:	69a2                	ld	s3,8(sp)
    80001600:	6145                	addi	sp,sp,48
    80001602:	8082                	ret
    80001604:	ec26                	sd	s1,24(sp)
    80001606:	e052                	sd	s4,0(sp)
    80001608:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    8000160a:	77fd                	lui	a5,0xfffff
    8000160c:	00f97a33          	and	s4,s2,a5
  if(ismapped(pagetable, va)) {
    80001610:	85d2                	mv	a1,s4
    80001612:	854e                	mv	a0,s3
    80001614:	fabff0ef          	jal	800015be <ismapped>
    return 0;
    80001618:	4981                	li	s3,0
  if(ismapped(pagetable, va)) {
    8000161a:	c501                	beqz	a0,80001622 <vmfault+0x48>
    8000161c:	64e2                	ld	s1,24(sp)
    8000161e:	6a02                	ld	s4,0(sp)
    80001620:	bfd9                	j	800015f6 <vmfault+0x1c>
  mem = (uint64) kalloc();
    80001622:	d28ff0ef          	jal	80000b4a <kalloc>
    80001626:	892a                	mv	s2,a0
  if(mem == 0)
    80001628:	c905                	beqz	a0,80001658 <vmfault+0x7e>
  mem = (uint64) kalloc();
    8000162a:	89aa                	mv	s3,a0
  memset((void *) mem, 0, PGSIZE);
    8000162c:	6605                	lui	a2,0x1
    8000162e:	4581                	li	a1,0
    80001630:	eceff0ef          	jal	80000cfe <memset>
  if (mappages(p->pagetable, va, PGSIZE, mem, PTE_W|PTE_U|PTE_R) != 0) {
    80001634:	4759                	li	a4,22
    80001636:	86ca                	mv	a3,s2
    80001638:	6605                	lui	a2,0x1
    8000163a:	85d2                	mv	a1,s4
    8000163c:	68a8                	ld	a0,80(s1)
    8000163e:	a2dff0ef          	jal	8000106a <mappages>
    80001642:	e501                	bnez	a0,8000164a <vmfault+0x70>
    80001644:	64e2                	ld	s1,24(sp)
    80001646:	6a02                	ld	s4,0(sp)
    80001648:	b77d                	j	800015f6 <vmfault+0x1c>
    kfree((void *)mem);
    8000164a:	854a                	mv	a0,s2
    8000164c:	c16ff0ef          	jal	80000a62 <kfree>
    return 0;
    80001650:	4981                	li	s3,0
    80001652:	64e2                	ld	s1,24(sp)
    80001654:	6a02                	ld	s4,0(sp)
    80001656:	b745                	j	800015f6 <vmfault+0x1c>
    80001658:	64e2                	ld	s1,24(sp)
    8000165a:	6a02                	ld	s4,0(sp)
    8000165c:	bf69                	j	800015f6 <vmfault+0x1c>

000000008000165e <copyout>:
  while(len > 0){
    8000165e:	cad1                	beqz	a3,800016f2 <copyout+0x94>
{
    80001660:	711d                	addi	sp,sp,-96
    80001662:	ec86                	sd	ra,88(sp)
    80001664:	e8a2                	sd	s0,80(sp)
    80001666:	e4a6                	sd	s1,72(sp)
    80001668:	e0ca                	sd	s2,64(sp)
    8000166a:	fc4e                	sd	s3,56(sp)
    8000166c:	f852                	sd	s4,48(sp)
    8000166e:	f456                	sd	s5,40(sp)
    80001670:	f05a                	sd	s6,32(sp)
    80001672:	ec5e                	sd	s7,24(sp)
    80001674:	e862                	sd	s8,16(sp)
    80001676:	e466                	sd	s9,8(sp)
    80001678:	e06a                	sd	s10,0(sp)
    8000167a:	1080                	addi	s0,sp,96
    8000167c:	8baa                	mv	s7,a0
    8000167e:	8a2e                	mv	s4,a1
    80001680:	8b32                	mv	s6,a2
    80001682:	8ab6                	mv	s5,a3
    va0 = PGROUNDDOWN(dstva);
    80001684:	7d7d                	lui	s10,0xfffff
    if(va0 >= MAXVA)
    80001686:	5cfd                	li	s9,-1
    80001688:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    8000168c:	6c05                	lui	s8,0x1
    8000168e:	a005                	j	800016ae <copyout+0x50>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001690:	409a0533          	sub	a0,s4,s1
    80001694:	0009061b          	sext.w	a2,s2
    80001698:	85da                	mv	a1,s6
    8000169a:	954e                	add	a0,a0,s3
    8000169c:	ec2ff0ef          	jal	80000d5e <memmove>
    len -= n;
    800016a0:	412a8ab3          	sub	s5,s5,s2
    src += n;
    800016a4:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    800016a6:	01848a33          	add	s4,s1,s8
  while(len > 0){
    800016aa:	040a8263          	beqz	s5,800016ee <copyout+0x90>
    va0 = PGROUNDDOWN(dstva);
    800016ae:	01aa74b3          	and	s1,s4,s10
    if(va0 >= MAXVA)
    800016b2:	049ce263          	bltu	s9,s1,800016f6 <copyout+0x98>
    pa0 = walkaddr(pagetable, va0);
    800016b6:	85a6                	mv	a1,s1
    800016b8:	855e                	mv	a0,s7
    800016ba:	977ff0ef          	jal	80001030 <walkaddr>
    800016be:	89aa                	mv	s3,a0
    if(pa0 == 0) {
    800016c0:	e901                	bnez	a0,800016d0 <copyout+0x72>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    800016c2:	4601                	li	a2,0
    800016c4:	85a6                	mv	a1,s1
    800016c6:	855e                	mv	a0,s7
    800016c8:	f13ff0ef          	jal	800015da <vmfault>
    800016cc:	89aa                	mv	s3,a0
    800016ce:	c139                	beqz	a0,80001714 <copyout+0xb6>
    pte = walk(pagetable, va0, 0);
    800016d0:	4601                	li	a2,0
    800016d2:	85a6                	mv	a1,s1
    800016d4:	855e                	mv	a0,s7
    800016d6:	8c1ff0ef          	jal	80000f96 <walk>
    if((*pte & PTE_W) == 0)
    800016da:	611c                	ld	a5,0(a0)
    800016dc:	8b91                	andi	a5,a5,4
    800016de:	cf8d                	beqz	a5,80001718 <copyout+0xba>
    n = PGSIZE - (dstva - va0);
    800016e0:	41448933          	sub	s2,s1,s4
    800016e4:	9962                	add	s2,s2,s8
    if(n > len)
    800016e6:	fb2af5e3          	bgeu	s5,s2,80001690 <copyout+0x32>
    800016ea:	8956                	mv	s2,s5
    800016ec:	b755                	j	80001690 <copyout+0x32>
  return 0;
    800016ee:	4501                	li	a0,0
    800016f0:	a021                	j	800016f8 <copyout+0x9a>
    800016f2:	4501                	li	a0,0
}
    800016f4:	8082                	ret
      return -1;
    800016f6:	557d                	li	a0,-1
}
    800016f8:	60e6                	ld	ra,88(sp)
    800016fa:	6446                	ld	s0,80(sp)
    800016fc:	64a6                	ld	s1,72(sp)
    800016fe:	6906                	ld	s2,64(sp)
    80001700:	79e2                	ld	s3,56(sp)
    80001702:	7a42                	ld	s4,48(sp)
    80001704:	7aa2                	ld	s5,40(sp)
    80001706:	7b02                	ld	s6,32(sp)
    80001708:	6be2                	ld	s7,24(sp)
    8000170a:	6c42                	ld	s8,16(sp)
    8000170c:	6ca2                	ld	s9,8(sp)
    8000170e:	6d02                	ld	s10,0(sp)
    80001710:	6125                	addi	sp,sp,96
    80001712:	8082                	ret
        return -1;
    80001714:	557d                	li	a0,-1
    80001716:	b7cd                	j	800016f8 <copyout+0x9a>
      return -1;
    80001718:	557d                	li	a0,-1
    8000171a:	bff9                	j	800016f8 <copyout+0x9a>

000000008000171c <copyin>:
  while(len > 0){
    8000171c:	c6c9                	beqz	a3,800017a6 <copyin+0x8a>
{
    8000171e:	715d                	addi	sp,sp,-80
    80001720:	e486                	sd	ra,72(sp)
    80001722:	e0a2                	sd	s0,64(sp)
    80001724:	fc26                	sd	s1,56(sp)
    80001726:	f84a                	sd	s2,48(sp)
    80001728:	f44e                	sd	s3,40(sp)
    8000172a:	f052                	sd	s4,32(sp)
    8000172c:	ec56                	sd	s5,24(sp)
    8000172e:	e85a                	sd	s6,16(sp)
    80001730:	e45e                	sd	s7,8(sp)
    80001732:	e062                	sd	s8,0(sp)
    80001734:	0880                	addi	s0,sp,80
    80001736:	8baa                	mv	s7,a0
    80001738:	8aae                	mv	s5,a1
    8000173a:	8932                	mv	s2,a2
    8000173c:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(srcva);
    8000173e:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    80001740:	6b05                	lui	s6,0x1
    80001742:	a035                	j	8000176e <copyin+0x52>
    80001744:	412984b3          	sub	s1,s3,s2
    80001748:	94da                	add	s1,s1,s6
    if(n > len)
    8000174a:	009a7363          	bgeu	s4,s1,80001750 <copyin+0x34>
    8000174e:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001750:	413905b3          	sub	a1,s2,s3
    80001754:	0004861b          	sext.w	a2,s1
    80001758:	95aa                	add	a1,a1,a0
    8000175a:	8556                	mv	a0,s5
    8000175c:	e02ff0ef          	jal	80000d5e <memmove>
    len -= n;
    80001760:	409a0a33          	sub	s4,s4,s1
    dst += n;
    80001764:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    80001766:	01698933          	add	s2,s3,s6
  while(len > 0){
    8000176a:	020a0163          	beqz	s4,8000178c <copyin+0x70>
    va0 = PGROUNDDOWN(srcva);
    8000176e:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    80001772:	85ce                	mv	a1,s3
    80001774:	855e                	mv	a0,s7
    80001776:	8bbff0ef          	jal	80001030 <walkaddr>
    if(pa0 == 0) {
    8000177a:	f569                	bnez	a0,80001744 <copyin+0x28>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    8000177c:	4601                	li	a2,0
    8000177e:	85ce                	mv	a1,s3
    80001780:	855e                	mv	a0,s7
    80001782:	e59ff0ef          	jal	800015da <vmfault>
    80001786:	fd5d                	bnez	a0,80001744 <copyin+0x28>
        return -1;
    80001788:	557d                	li	a0,-1
    8000178a:	a011                	j	8000178e <copyin+0x72>
  return 0;
    8000178c:	4501                	li	a0,0
}
    8000178e:	60a6                	ld	ra,72(sp)
    80001790:	6406                	ld	s0,64(sp)
    80001792:	74e2                	ld	s1,56(sp)
    80001794:	7942                	ld	s2,48(sp)
    80001796:	79a2                	ld	s3,40(sp)
    80001798:	7a02                	ld	s4,32(sp)
    8000179a:	6ae2                	ld	s5,24(sp)
    8000179c:	6b42                	ld	s6,16(sp)
    8000179e:	6ba2                	ld	s7,8(sp)
    800017a0:	6c02                	ld	s8,0(sp)
    800017a2:	6161                	addi	sp,sp,80
    800017a4:	8082                	ret
  return 0;
    800017a6:	4501                	li	a0,0
}
    800017a8:	8082                	ret

00000000800017aa <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800017aa:	715d                	addi	sp,sp,-80
    800017ac:	e486                	sd	ra,72(sp)
    800017ae:	e0a2                	sd	s0,64(sp)
    800017b0:	fc26                	sd	s1,56(sp)
    800017b2:	f84a                	sd	s2,48(sp)
    800017b4:	f44e                	sd	s3,40(sp)
    800017b6:	f052                	sd	s4,32(sp)
    800017b8:	ec56                	sd	s5,24(sp)
    800017ba:	e85a                	sd	s6,16(sp)
    800017bc:	e45e                	sd	s7,8(sp)
    800017be:	e062                	sd	s8,0(sp)
    800017c0:	0880                	addi	s0,sp,80
    800017c2:	8a2a                	mv	s4,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    800017c4:	0000e497          	auipc	s1,0xe
    800017c8:	6b448493          	addi	s1,s1,1716 # 8000fe78 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    800017cc:	8c26                	mv	s8,s1
    800017ce:	000a57b7          	lui	a5,0xa5
    800017d2:	fa578793          	addi	a5,a5,-91 # a4fa5 <_entry-0x7ff5b05b>
    800017d6:	07b2                	slli	a5,a5,0xc
    800017d8:	fa578793          	addi	a5,a5,-91
    800017dc:	4fa50937          	lui	s2,0x4fa50
    800017e0:	a4f90913          	addi	s2,s2,-1457 # 4fa4fa4f <_entry-0x305b05b1>
    800017e4:	1902                	slli	s2,s2,0x20
    800017e6:	993e                	add	s2,s2,a5
    800017e8:	040009b7          	lui	s3,0x4000
    800017ec:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800017ee:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800017f0:	4b99                	li	s7,6
    800017f2:	6b05                	lui	s6,0x1
  for(p = proc; p < &proc[NPROC]; p++) {
    800017f4:	00014a97          	auipc	s5,0x14
    800017f8:	084a8a93          	addi	s5,s5,132 # 80015878 <tickslock>
    char *pa = kalloc();
    800017fc:	b4eff0ef          	jal	80000b4a <kalloc>
    80001800:	862a                	mv	a2,a0
    if(pa == 0)
    80001802:	c121                	beqz	a0,80001842 <proc_mapstacks+0x98>
    uint64 va = KSTACK((int) (p - proc));
    80001804:	418485b3          	sub	a1,s1,s8
    80001808:	858d                	srai	a1,a1,0x3
    8000180a:	032585b3          	mul	a1,a1,s2
    8000180e:	05b6                	slli	a1,a1,0xd
    80001810:	6789                	lui	a5,0x2
    80001812:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001814:	875e                	mv	a4,s7
    80001816:	86da                	mv	a3,s6
    80001818:	40b985b3          	sub	a1,s3,a1
    8000181c:	8552                	mv	a0,s4
    8000181e:	903ff0ef          	jal	80001120 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001822:	16848493          	addi	s1,s1,360
    80001826:	fd549be3          	bne	s1,s5,800017fc <proc_mapstacks+0x52>
  }
}
    8000182a:	60a6                	ld	ra,72(sp)
    8000182c:	6406                	ld	s0,64(sp)
    8000182e:	74e2                	ld	s1,56(sp)
    80001830:	7942                	ld	s2,48(sp)
    80001832:	79a2                	ld	s3,40(sp)
    80001834:	7a02                	ld	s4,32(sp)
    80001836:	6ae2                	ld	s5,24(sp)
    80001838:	6b42                	ld	s6,16(sp)
    8000183a:	6ba2                	ld	s7,8(sp)
    8000183c:	6c02                	ld	s8,0(sp)
    8000183e:	6161                	addi	sp,sp,80
    80001840:	8082                	ret
      panic("kalloc");
    80001842:	00006517          	auipc	a0,0x6
    80001846:	91650513          	addi	a0,a0,-1770 # 80007158 <etext+0x158>
    8000184a:	fe1fe0ef          	jal	8000082a <panic>

000000008000184e <procinit>:

// initialize the proc table.
void
procinit(void)
{
    8000184e:	7139                	addi	sp,sp,-64
    80001850:	fc06                	sd	ra,56(sp)
    80001852:	f822                	sd	s0,48(sp)
    80001854:	f426                	sd	s1,40(sp)
    80001856:	f04a                	sd	s2,32(sp)
    80001858:	ec4e                	sd	s3,24(sp)
    8000185a:	e852                	sd	s4,16(sp)
    8000185c:	e456                	sd	s5,8(sp)
    8000185e:	e05a                	sd	s6,0(sp)
    80001860:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001862:	00006597          	auipc	a1,0x6
    80001866:	8fe58593          	addi	a1,a1,-1794 # 80007160 <etext+0x160>
    8000186a:	0000e517          	auipc	a0,0xe
    8000186e:	1de50513          	addi	a0,a0,478 # 8000fa48 <pid_lock>
    80001872:	b32ff0ef          	jal	80000ba4 <initlock>
  initlock(&wait_lock, "wait_lock");
    80001876:	00006597          	auipc	a1,0x6
    8000187a:	8f258593          	addi	a1,a1,-1806 # 80007168 <etext+0x168>
    8000187e:	0000e517          	auipc	a0,0xe
    80001882:	1e250513          	addi	a0,a0,482 # 8000fa60 <wait_lock>
    80001886:	b1eff0ef          	jal	80000ba4 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000188a:	0000e497          	auipc	s1,0xe
    8000188e:	5ee48493          	addi	s1,s1,1518 # 8000fe78 <proc>
      initlock(&p->lock, "proc");
    80001892:	00006b17          	auipc	s6,0x6
    80001896:	8e6b0b13          	addi	s6,s6,-1818 # 80007178 <etext+0x178>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    8000189a:	8aa6                	mv	s5,s1
    8000189c:	000a57b7          	lui	a5,0xa5
    800018a0:	fa578793          	addi	a5,a5,-91 # a4fa5 <_entry-0x7ff5b05b>
    800018a4:	07b2                	slli	a5,a5,0xc
    800018a6:	fa578793          	addi	a5,a5,-91
    800018aa:	4fa50937          	lui	s2,0x4fa50
    800018ae:	a4f90913          	addi	s2,s2,-1457 # 4fa4fa4f <_entry-0x305b05b1>
    800018b2:	1902                	slli	s2,s2,0x20
    800018b4:	993e                	add	s2,s2,a5
    800018b6:	040009b7          	lui	s3,0x4000
    800018ba:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800018bc:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    800018be:	00014a17          	auipc	s4,0x14
    800018c2:	fbaa0a13          	addi	s4,s4,-70 # 80015878 <tickslock>
      initlock(&p->lock, "proc");
    800018c6:	85da                	mv	a1,s6
    800018c8:	8526                	mv	a0,s1
    800018ca:	adaff0ef          	jal	80000ba4 <initlock>
      p->state = UNUSED;
    800018ce:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    800018d2:	415487b3          	sub	a5,s1,s5
    800018d6:	878d                	srai	a5,a5,0x3
    800018d8:	032787b3          	mul	a5,a5,s2
    800018dc:	07b6                	slli	a5,a5,0xd
    800018de:	6709                	lui	a4,0x2
    800018e0:	9fb9                	addw	a5,a5,a4
    800018e2:	40f987b3          	sub	a5,s3,a5
    800018e6:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    800018e8:	16848493          	addi	s1,s1,360
    800018ec:	fd449de3          	bne	s1,s4,800018c6 <procinit+0x78>
  }
}
    800018f0:	70e2                	ld	ra,56(sp)
    800018f2:	7442                	ld	s0,48(sp)
    800018f4:	74a2                	ld	s1,40(sp)
    800018f6:	7902                	ld	s2,32(sp)
    800018f8:	69e2                	ld	s3,24(sp)
    800018fa:	6a42                	ld	s4,16(sp)
    800018fc:	6aa2                	ld	s5,8(sp)
    800018fe:	6b02                	ld	s6,0(sp)
    80001900:	6121                	addi	sp,sp,64
    80001902:	8082                	ret

0000000080001904 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001904:	1141                	addi	sp,sp,-16
    80001906:	e406                	sd	ra,8(sp)
    80001908:	e022                	sd	s0,0(sp)
    8000190a:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    8000190c:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    8000190e:	2501                	sext.w	a0,a0
    80001910:	60a2                	ld	ra,8(sp)
    80001912:	6402                	ld	s0,0(sp)
    80001914:	0141                	addi	sp,sp,16
    80001916:	8082                	ret

0000000080001918 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80001918:	1141                	addi	sp,sp,-16
    8000191a:	e406                	sd	ra,8(sp)
    8000191c:	e022                	sd	s0,0(sp)
    8000191e:	0800                	addi	s0,sp,16
    80001920:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001922:	2781                	sext.w	a5,a5
    80001924:	079e                	slli	a5,a5,0x7
  return c;
}
    80001926:	0000e517          	auipc	a0,0xe
    8000192a:	15250513          	addi	a0,a0,338 # 8000fa78 <cpus>
    8000192e:	953e                	add	a0,a0,a5
    80001930:	60a2                	ld	ra,8(sp)
    80001932:	6402                	ld	s0,0(sp)
    80001934:	0141                	addi	sp,sp,16
    80001936:	8082                	ret

0000000080001938 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    80001938:	1101                	addi	sp,sp,-32
    8000193a:	ec06                	sd	ra,24(sp)
    8000193c:	e822                	sd	s0,16(sp)
    8000193e:	e426                	sd	s1,8(sp)
    80001940:	1000                	addi	s0,sp,32
  push_off();
    80001942:	aa8ff0ef          	jal	80000bea <push_off>
    80001946:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001948:	2781                	sext.w	a5,a5
    8000194a:	079e                	slli	a5,a5,0x7
    8000194c:	0000e717          	auipc	a4,0xe
    80001950:	0fc70713          	addi	a4,a4,252 # 8000fa48 <pid_lock>
    80001954:	97ba                	add	a5,a5,a4
    80001956:	7b9c                	ld	a5,48(a5)
    80001958:	84be                	mv	s1,a5
  pop_off();
    8000195a:	b18ff0ef          	jal	80000c72 <pop_off>
  return p;
}
    8000195e:	8526                	mv	a0,s1
    80001960:	60e2                	ld	ra,24(sp)
    80001962:	6442                	ld	s0,16(sp)
    80001964:	64a2                	ld	s1,8(sp)
    80001966:	6105                	addi	sp,sp,32
    80001968:	8082                	ret

000000008000196a <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    8000196a:	7179                	addi	sp,sp,-48
    8000196c:	f406                	sd	ra,40(sp)
    8000196e:	f022                	sd	s0,32(sp)
    80001970:	ec26                	sd	s1,24(sp)
    80001972:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001974:	fc5ff0ef          	jal	80001938 <myproc>
    80001978:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    8000197a:	b48ff0ef          	jal	80000cc2 <release>

  if (first) {
    8000197e:	00006797          	auipc	a5,0x6
    80001982:	f827a783          	lw	a5,-126(a5) # 80007900 <first.1>
    80001986:	cf95                	beqz	a5,800019c2 <forkret+0x58>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001988:	4505                	li	a0,1
    8000198a:	6c7010ef          	jal	80003850 <fsinit>

    first = 0;
    8000198e:	00006797          	auipc	a5,0x6
    80001992:	f607a923          	sw	zero,-142(a5) # 80007900 <first.1>
    // ensure other cores see first=0.
    __sync_synchronize();
    80001996:	0330000f          	fence	rw,rw

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    8000199a:	00005797          	auipc	a5,0x5
    8000199e:	7e678793          	addi	a5,a5,2022 # 80007180 <etext+0x180>
    800019a2:	fcf43823          	sd	a5,-48(s0)
    800019a6:	fc043c23          	sd	zero,-40(s0)
    800019aa:	fd040593          	addi	a1,s0,-48
    800019ae:	853e                	mv	a0,a5
    800019b0:	028030ef          	jal	800049d8 <kexec>
    800019b4:	6cbc                	ld	a5,88(s1)
    800019b6:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    800019b8:	6cbc                	ld	a5,88(s1)
    800019ba:	7bb8                	ld	a4,112(a5)
    800019bc:	57fd                	li	a5,-1
    800019be:	02f70d63          	beq	a4,a5,800019f8 <forkret+0x8e>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    800019c2:	2ed000ef          	jal	800024ae <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800019c6:	68a8                	ld	a0,80(s1)
    800019c8:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    800019ca:	04000737          	lui	a4,0x4000
    800019ce:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800019d0:	0732                	slli	a4,a4,0xc
    800019d2:	00004797          	auipc	a5,0x4
    800019d6:	6ca78793          	addi	a5,a5,1738 # 8000609c <userret>
    800019da:	00004697          	auipc	a3,0x4
    800019de:	62668693          	addi	a3,a3,1574 # 80006000 <_trampoline>
    800019e2:	8f95                	sub	a5,a5,a3
    800019e4:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    800019e6:	577d                	li	a4,-1
    800019e8:	177e                	slli	a4,a4,0x3f
    800019ea:	8d59                	or	a0,a0,a4
    800019ec:	9782                	jalr	a5
}
    800019ee:	70a2                	ld	ra,40(sp)
    800019f0:	7402                	ld	s0,32(sp)
    800019f2:	64e2                	ld	s1,24(sp)
    800019f4:	6145                	addi	sp,sp,48
    800019f6:	8082                	ret
      panic("exec");
    800019f8:	00005517          	auipc	a0,0x5
    800019fc:	79050513          	addi	a0,a0,1936 # 80007188 <etext+0x188>
    80001a00:	e2bfe0ef          	jal	8000082a <panic>

0000000080001a04 <allocpid>:
{
    80001a04:	1101                	addi	sp,sp,-32
    80001a06:	ec06                	sd	ra,24(sp)
    80001a08:	e822                	sd	s0,16(sp)
    80001a0a:	e426                	sd	s1,8(sp)
    80001a0c:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001a0e:	0000e517          	auipc	a0,0xe
    80001a12:	03a50513          	addi	a0,a0,58 # 8000fa48 <pid_lock>
    80001a16:	a18ff0ef          	jal	80000c2e <acquire>
  pid = nextpid;
    80001a1a:	00006797          	auipc	a5,0x6
    80001a1e:	eea78793          	addi	a5,a5,-278 # 80007904 <nextpid>
    80001a22:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001a24:	0014871b          	addiw	a4,s1,1
    80001a28:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001a2a:	0000e517          	auipc	a0,0xe
    80001a2e:	01e50513          	addi	a0,a0,30 # 8000fa48 <pid_lock>
    80001a32:	a90ff0ef          	jal	80000cc2 <release>
}
    80001a36:	8526                	mv	a0,s1
    80001a38:	60e2                	ld	ra,24(sp)
    80001a3a:	6442                	ld	s0,16(sp)
    80001a3c:	64a2                	ld	s1,8(sp)
    80001a3e:	6105                	addi	sp,sp,32
    80001a40:	8082                	ret

0000000080001a42 <proc_pagetable>:
{
    80001a42:	1101                	addi	sp,sp,-32
    80001a44:	ec06                	sd	ra,24(sp)
    80001a46:	e822                	sd	s0,16(sp)
    80001a48:	e426                	sd	s1,8(sp)
    80001a4a:	e04a                	sd	s2,0(sp)
    80001a4c:	1000                	addi	s0,sp,32
    80001a4e:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001a50:	fc2ff0ef          	jal	80001212 <uvmcreate>
    80001a54:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001a56:	cd05                	beqz	a0,80001a8e <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001a58:	4729                	li	a4,10
    80001a5a:	00004697          	auipc	a3,0x4
    80001a5e:	5a668693          	addi	a3,a3,1446 # 80006000 <_trampoline>
    80001a62:	6605                	lui	a2,0x1
    80001a64:	040005b7          	lui	a1,0x4000
    80001a68:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a6a:	05b2                	slli	a1,a1,0xc
    80001a6c:	dfeff0ef          	jal	8000106a <mappages>
    80001a70:	02054663          	bltz	a0,80001a9c <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001a74:	4719                	li	a4,6
    80001a76:	05893683          	ld	a3,88(s2)
    80001a7a:	6605                	lui	a2,0x1
    80001a7c:	020005b7          	lui	a1,0x2000
    80001a80:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a82:	05b6                	slli	a1,a1,0xd
    80001a84:	8526                	mv	a0,s1
    80001a86:	de4ff0ef          	jal	8000106a <mappages>
    80001a8a:	00054f63          	bltz	a0,80001aa8 <proc_pagetable+0x66>
}
    80001a8e:	8526                	mv	a0,s1
    80001a90:	60e2                	ld	ra,24(sp)
    80001a92:	6442                	ld	s0,16(sp)
    80001a94:	64a2                	ld	s1,8(sp)
    80001a96:	6902                	ld	s2,0(sp)
    80001a98:	6105                	addi	sp,sp,32
    80001a9a:	8082                	ret
    uvmfree(pagetable, 0);
    80001a9c:	4581                	li	a1,0
    80001a9e:	8526                	mv	a0,s1
    80001aa0:	96dff0ef          	jal	8000140c <uvmfree>
    return 0;
    80001aa4:	4481                	li	s1,0
    80001aa6:	b7e5                	j	80001a8e <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001aa8:	4681                	li	a3,0
    80001aaa:	4605                	li	a2,1
    80001aac:	040005b7          	lui	a1,0x4000
    80001ab0:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ab2:	05b2                	slli	a1,a1,0xc
    80001ab4:	8526                	mv	a0,s1
    80001ab6:	f82ff0ef          	jal	80001238 <uvmunmap>
    uvmfree(pagetable, 0);
    80001aba:	4581                	li	a1,0
    80001abc:	8526                	mv	a0,s1
    80001abe:	94fff0ef          	jal	8000140c <uvmfree>
    return 0;
    80001ac2:	4481                	li	s1,0
    80001ac4:	b7e9                	j	80001a8e <proc_pagetable+0x4c>

0000000080001ac6 <proc_freepagetable>:
{
    80001ac6:	1101                	addi	sp,sp,-32
    80001ac8:	ec06                	sd	ra,24(sp)
    80001aca:	e822                	sd	s0,16(sp)
    80001acc:	e426                	sd	s1,8(sp)
    80001ace:	e04a                	sd	s2,0(sp)
    80001ad0:	1000                	addi	s0,sp,32
    80001ad2:	84aa                	mv	s1,a0
    80001ad4:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001ad6:	4681                	li	a3,0
    80001ad8:	4605                	li	a2,1
    80001ada:	040005b7          	lui	a1,0x4000
    80001ade:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ae0:	05b2                	slli	a1,a1,0xc
    80001ae2:	f56ff0ef          	jal	80001238 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001ae6:	4681                	li	a3,0
    80001ae8:	4605                	li	a2,1
    80001aea:	020005b7          	lui	a1,0x2000
    80001aee:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001af0:	05b6                	slli	a1,a1,0xd
    80001af2:	8526                	mv	a0,s1
    80001af4:	f44ff0ef          	jal	80001238 <uvmunmap>
  uvmfree(pagetable, sz);
    80001af8:	85ca                	mv	a1,s2
    80001afa:	8526                	mv	a0,s1
    80001afc:	911ff0ef          	jal	8000140c <uvmfree>
}
    80001b00:	60e2                	ld	ra,24(sp)
    80001b02:	6442                	ld	s0,16(sp)
    80001b04:	64a2                	ld	s1,8(sp)
    80001b06:	6902                	ld	s2,0(sp)
    80001b08:	6105                	addi	sp,sp,32
    80001b0a:	8082                	ret

0000000080001b0c <freeproc>:
{
    80001b0c:	1101                	addi	sp,sp,-32
    80001b0e:	ec06                	sd	ra,24(sp)
    80001b10:	e822                	sd	s0,16(sp)
    80001b12:	e426                	sd	s1,8(sp)
    80001b14:	1000                	addi	s0,sp,32
    80001b16:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001b18:	6d28                	ld	a0,88(a0)
    80001b1a:	c119                	beqz	a0,80001b20 <freeproc+0x14>
    kfree((void*)p->trapframe);
    80001b1c:	f47fe0ef          	jal	80000a62 <kfree>
  p->trapframe = 0;
    80001b20:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001b24:	68a8                	ld	a0,80(s1)
    80001b26:	c501                	beqz	a0,80001b2e <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001b28:	64ac                	ld	a1,72(s1)
    80001b2a:	f9dff0ef          	jal	80001ac6 <proc_freepagetable>
  p->pagetable = 0;
    80001b2e:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001b32:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001b36:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001b3a:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001b3e:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001b42:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001b46:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001b4a:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001b4e:	0004ac23          	sw	zero,24(s1)
}
    80001b52:	60e2                	ld	ra,24(sp)
    80001b54:	6442                	ld	s0,16(sp)
    80001b56:	64a2                	ld	s1,8(sp)
    80001b58:	6105                	addi	sp,sp,32
    80001b5a:	8082                	ret

0000000080001b5c <allocproc>:
{
    80001b5c:	1101                	addi	sp,sp,-32
    80001b5e:	ec06                	sd	ra,24(sp)
    80001b60:	e822                	sd	s0,16(sp)
    80001b62:	e426                	sd	s1,8(sp)
    80001b64:	e04a                	sd	s2,0(sp)
    80001b66:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001b68:	0000e497          	auipc	s1,0xe
    80001b6c:	31048493          	addi	s1,s1,784 # 8000fe78 <proc>
    80001b70:	00014917          	auipc	s2,0x14
    80001b74:	d0890913          	addi	s2,s2,-760 # 80015878 <tickslock>
    acquire(&p->lock);
    80001b78:	8526                	mv	a0,s1
    80001b7a:	8b4ff0ef          	jal	80000c2e <acquire>
    if(p->state == UNUSED) {
    80001b7e:	4c9c                	lw	a5,24(s1)
    80001b80:	cb91                	beqz	a5,80001b94 <allocproc+0x38>
      release(&p->lock);
    80001b82:	8526                	mv	a0,s1
    80001b84:	93eff0ef          	jal	80000cc2 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001b88:	16848493          	addi	s1,s1,360
    80001b8c:	ff2496e3          	bne	s1,s2,80001b78 <allocproc+0x1c>
  return 0;
    80001b90:	4481                	li	s1,0
    80001b92:	a089                	j	80001bd4 <allocproc+0x78>
  p->pid = allocpid();
    80001b94:	e71ff0ef          	jal	80001a04 <allocpid>
    80001b98:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001b9a:	4785                	li	a5,1
    80001b9c:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001b9e:	fadfe0ef          	jal	80000b4a <kalloc>
    80001ba2:	892a                	mv	s2,a0
    80001ba4:	eca8                	sd	a0,88(s1)
    80001ba6:	cd15                	beqz	a0,80001be2 <allocproc+0x86>
  p->pagetable = proc_pagetable(p);
    80001ba8:	8526                	mv	a0,s1
    80001baa:	e99ff0ef          	jal	80001a42 <proc_pagetable>
    80001bae:	892a                	mv	s2,a0
    80001bb0:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001bb2:	c121                	beqz	a0,80001bf2 <allocproc+0x96>
  memset(&p->context, 0, sizeof(p->context));
    80001bb4:	07000613          	li	a2,112
    80001bb8:	4581                	li	a1,0
    80001bba:	06048513          	addi	a0,s1,96
    80001bbe:	940ff0ef          	jal	80000cfe <memset>
  p->context.ra = (uint64)forkret;
    80001bc2:	00000797          	auipc	a5,0x0
    80001bc6:	da878793          	addi	a5,a5,-600 # 8000196a <forkret>
    80001bca:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001bcc:	60bc                	ld	a5,64(s1)
    80001bce:	6705                	lui	a4,0x1
    80001bd0:	97ba                	add	a5,a5,a4
    80001bd2:	f4bc                	sd	a5,104(s1)
}
    80001bd4:	8526                	mv	a0,s1
    80001bd6:	60e2                	ld	ra,24(sp)
    80001bd8:	6442                	ld	s0,16(sp)
    80001bda:	64a2                	ld	s1,8(sp)
    80001bdc:	6902                	ld	s2,0(sp)
    80001bde:	6105                	addi	sp,sp,32
    80001be0:	8082                	ret
    freeproc(p);
    80001be2:	8526                	mv	a0,s1
    80001be4:	f29ff0ef          	jal	80001b0c <freeproc>
    release(&p->lock);
    80001be8:	8526                	mv	a0,s1
    80001bea:	8d8ff0ef          	jal	80000cc2 <release>
    return 0;
    80001bee:	84ca                	mv	s1,s2
    80001bf0:	b7d5                	j	80001bd4 <allocproc+0x78>
    freeproc(p);
    80001bf2:	8526                	mv	a0,s1
    80001bf4:	f19ff0ef          	jal	80001b0c <freeproc>
    release(&p->lock);
    80001bf8:	8526                	mv	a0,s1
    80001bfa:	8c8ff0ef          	jal	80000cc2 <release>
    return 0;
    80001bfe:	84ca                	mv	s1,s2
    80001c00:	bfd1                	j	80001bd4 <allocproc+0x78>

0000000080001c02 <userinit>:
{
    80001c02:	1101                	addi	sp,sp,-32
    80001c04:	ec06                	sd	ra,24(sp)
    80001c06:	e822                	sd	s0,16(sp)
    80001c08:	e426                	sd	s1,8(sp)
    80001c0a:	1000                	addi	s0,sp,32
  p = allocproc();
    80001c0c:	f51ff0ef          	jal	80001b5c <allocproc>
    80001c10:	84aa                	mv	s1,a0
  initproc = p;
    80001c12:	00006797          	auipc	a5,0x6
    80001c16:	d0a7bf23          	sd	a0,-738(a5) # 80007930 <initproc>
  p->cwd = namei("/");
    80001c1a:	00005517          	auipc	a0,0x5
    80001c1e:	57650513          	addi	a0,a0,1398 # 80007190 <etext+0x190>
    80001c22:	168020ef          	jal	80003d8a <namei>
    80001c26:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001c2a:	478d                	li	a5,3
    80001c2c:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001c2e:	8526                	mv	a0,s1
    80001c30:	892ff0ef          	jal	80000cc2 <release>
}
    80001c34:	60e2                	ld	ra,24(sp)
    80001c36:	6442                	ld	s0,16(sp)
    80001c38:	64a2                	ld	s1,8(sp)
    80001c3a:	6105                	addi	sp,sp,32
    80001c3c:	8082                	ret

0000000080001c3e <growproc>:
{
    80001c3e:	1101                	addi	sp,sp,-32
    80001c40:	ec06                	sd	ra,24(sp)
    80001c42:	e822                	sd	s0,16(sp)
    80001c44:	e426                	sd	s1,8(sp)
    80001c46:	e04a                	sd	s2,0(sp)
    80001c48:	1000                	addi	s0,sp,32
    80001c4a:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001c4c:	cedff0ef          	jal	80001938 <myproc>
    80001c50:	892a                	mv	s2,a0
  sz = p->sz;
    80001c52:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001c54:	02905963          	blez	s1,80001c86 <growproc+0x48>
    if(sz + n > TRAPFRAME) {
    80001c58:	00b48633          	add	a2,s1,a1
    80001c5c:	020007b7          	lui	a5,0x2000
    80001c60:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001c62:	07b6                	slli	a5,a5,0xd
    80001c64:	02c7ea63          	bltu	a5,a2,80001c98 <growproc+0x5a>
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001c68:	4691                	li	a3,4
    80001c6a:	6928                	ld	a0,80(a0)
    80001c6c:	e9aff0ef          	jal	80001306 <uvmalloc>
    80001c70:	85aa                	mv	a1,a0
    80001c72:	c50d                	beqz	a0,80001c9c <growproc+0x5e>
  p->sz = sz;
    80001c74:	04b93423          	sd	a1,72(s2)
  return 0;
    80001c78:	4501                	li	a0,0
}
    80001c7a:	60e2                	ld	ra,24(sp)
    80001c7c:	6442                	ld	s0,16(sp)
    80001c7e:	64a2                	ld	s1,8(sp)
    80001c80:	6902                	ld	s2,0(sp)
    80001c82:	6105                	addi	sp,sp,32
    80001c84:	8082                	ret
  } else if(n < 0){
    80001c86:	fe04d7e3          	bgez	s1,80001c74 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001c8a:	00b48633          	add	a2,s1,a1
    80001c8e:	6928                	ld	a0,80(a0)
    80001c90:	e32ff0ef          	jal	800012c2 <uvmdealloc>
    80001c94:	85aa                	mv	a1,a0
    80001c96:	bff9                	j	80001c74 <growproc+0x36>
      return -1;
    80001c98:	557d                	li	a0,-1
    80001c9a:	b7c5                	j	80001c7a <growproc+0x3c>
      return -1;
    80001c9c:	557d                	li	a0,-1
    80001c9e:	bff1                	j	80001c7a <growproc+0x3c>

0000000080001ca0 <kfork>:
{
    80001ca0:	7139                	addi	sp,sp,-64
    80001ca2:	fc06                	sd	ra,56(sp)
    80001ca4:	f822                	sd	s0,48(sp)
    80001ca6:	e852                	sd	s4,16(sp)
    80001ca8:	e456                	sd	s5,8(sp)
    80001caa:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001cac:	c8dff0ef          	jal	80001938 <myproc>
    80001cb0:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001cb2:	eabff0ef          	jal	80001b5c <allocproc>
    80001cb6:	10050663          	beqz	a0,80001dc2 <kfork+0x122>
    80001cba:	ec4e                	sd	s3,24(sp)
    80001cbc:	89aa                	mv	s3,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001cbe:	048ab603          	ld	a2,72(s5)
    80001cc2:	692c                	ld	a1,80(a0)
    80001cc4:	050ab503          	ld	a0,80(s5)
    80001cc8:	f76ff0ef          	jal	8000143e <uvmcopy>
    80001ccc:	04054863          	bltz	a0,80001d1c <kfork+0x7c>
    80001cd0:	f426                	sd	s1,40(sp)
    80001cd2:	f04a                	sd	s2,32(sp)
  np->sz = p->sz;
    80001cd4:	048ab783          	ld	a5,72(s5)
    80001cd8:	04f9b423          	sd	a5,72(s3)
  *(np->trapframe) = *(p->trapframe);
    80001cdc:	058ab683          	ld	a3,88(s5)
    80001ce0:	87b6                	mv	a5,a3
    80001ce2:	0589b703          	ld	a4,88(s3)
    80001ce6:	12068693          	addi	a3,a3,288
    80001cea:	6388                	ld	a0,0(a5)
    80001cec:	678c                	ld	a1,8(a5)
    80001cee:	6b90                	ld	a2,16(a5)
    80001cf0:	e308                	sd	a0,0(a4)
    80001cf2:	e70c                	sd	a1,8(a4)
    80001cf4:	eb10                	sd	a2,16(a4)
    80001cf6:	6f90                	ld	a2,24(a5)
    80001cf8:	ef10                	sd	a2,24(a4)
    80001cfa:	02078793          	addi	a5,a5,32
    80001cfe:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001d02:	fed794e3          	bne	a5,a3,80001cea <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001d06:	0589b783          	ld	a5,88(s3)
    80001d0a:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001d0e:	0d0a8493          	addi	s1,s5,208
    80001d12:	0d098913          	addi	s2,s3,208
    80001d16:	150a8a13          	addi	s4,s5,336
    80001d1a:	a831                	j	80001d36 <kfork+0x96>
    freeproc(np);
    80001d1c:	854e                	mv	a0,s3
    80001d1e:	defff0ef          	jal	80001b0c <freeproc>
    release(&np->lock);
    80001d22:	854e                	mv	a0,s3
    80001d24:	f9ffe0ef          	jal	80000cc2 <release>
    return -1;
    80001d28:	5a7d                	li	s4,-1
    80001d2a:	69e2                	ld	s3,24(sp)
    80001d2c:	a061                	j	80001db4 <kfork+0x114>
  for(i = 0; i < NOFILE; i++)
    80001d2e:	04a1                	addi	s1,s1,8
    80001d30:	0921                	addi	s2,s2,8
    80001d32:	01448963          	beq	s1,s4,80001d44 <kfork+0xa4>
    if(p->ofile[i])
    80001d36:	6088                	ld	a0,0(s1)
    80001d38:	d97d                	beqz	a0,80001d2e <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001d3a:	60c020ef          	jal	80004346 <filedup>
    80001d3e:	00a93023          	sd	a0,0(s2)
    80001d42:	b7f5                	j	80001d2e <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001d44:	150ab503          	ld	a0,336(s5)
    80001d48:	7de010ef          	jal	80003526 <idup>
    80001d4c:	14a9b823          	sd	a0,336(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001d50:	15898913          	addi	s2,s3,344
    80001d54:	158a8493          	addi	s1,s5,344
    80001d58:	4641                	li	a2,16
    80001d5a:	85a6                	mv	a1,s1
    80001d5c:	854a                	mv	a0,s2
    80001d5e:	8f4ff0ef          	jal	80000e52 <safestrcpy>
  pid = np->pid;
    80001d62:	0309aa03          	lw	s4,48(s3)
  release(&np->lock);
    80001d66:	854e                	mv	a0,s3
    80001d68:	f5bfe0ef          	jal	80000cc2 <release>
  acquire(&wait_lock);
    80001d6c:	0000e517          	auipc	a0,0xe
    80001d70:	cf450513          	addi	a0,a0,-780 # 8000fa60 <wait_lock>
    80001d74:	ebbfe0ef          	jal	80000c2e <acquire>
  np->parent = p;
    80001d78:	0359bc23          	sd	s5,56(s3)
  release(&wait_lock);
    80001d7c:	0000e517          	auipc	a0,0xe
    80001d80:	ce450513          	addi	a0,a0,-796 # 8000fa60 <wait_lock>
    80001d84:	f3ffe0ef          	jal	80000cc2 <release>
  acquire(&np->lock);
    80001d88:	854e                	mv	a0,s3
    80001d8a:	ea5fe0ef          	jal	80000c2e <acquire>
  np->state = RUNNABLE;
    80001d8e:	478d                	li	a5,3
    80001d90:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    80001d94:	854e                	mv	a0,s3
    80001d96:	f2dfe0ef          	jal	80000cc2 <release>
// Read cycle counter
static inline uint64
r_cycle(void)
{
  uint64 x;
  asm volatile("csrr %0, cycle" : "=r" (x));
    80001d9a:	c0002773          	rdcycle	a4
  log_fork(p->pid, p->name, np->pid, np->name, r_cycle()); // Modifications by Z. Liu and Y. Wang, 2025
    80001d9e:	86ca                	mv	a3,s2
    80001da0:	0309a603          	lw	a2,48(s3)
    80001da4:	85a6                	mv	a1,s1
    80001da6:	030aa503          	lw	a0,48(s5)
    80001daa:	038040ef          	jal	80005de2 <log_fork>
  return pid;
    80001dae:	74a2                	ld	s1,40(sp)
    80001db0:	7902                	ld	s2,32(sp)
    80001db2:	69e2                	ld	s3,24(sp)
}
    80001db4:	8552                	mv	a0,s4
    80001db6:	70e2                	ld	ra,56(sp)
    80001db8:	7442                	ld	s0,48(sp)
    80001dba:	6a42                	ld	s4,16(sp)
    80001dbc:	6aa2                	ld	s5,8(sp)
    80001dbe:	6121                	addi	sp,sp,64
    80001dc0:	8082                	ret
    return -1;
    80001dc2:	5a7d                	li	s4,-1
    80001dc4:	bfc5                	j	80001db4 <kfork+0x114>

0000000080001dc6 <scheduler>:
{
    80001dc6:	715d                	addi	sp,sp,-80
    80001dc8:	e486                	sd	ra,72(sp)
    80001dca:	e0a2                	sd	s0,64(sp)
    80001dcc:	fc26                	sd	s1,56(sp)
    80001dce:	f84a                	sd	s2,48(sp)
    80001dd0:	f44e                	sd	s3,40(sp)
    80001dd2:	f052                	sd	s4,32(sp)
    80001dd4:	ec56                	sd	s5,24(sp)
    80001dd6:	e85a                	sd	s6,16(sp)
    80001dd8:	e45e                	sd	s7,8(sp)
    80001dda:	e062                	sd	s8,0(sp)
    80001ddc:	0880                	addi	s0,sp,80
  asm volatile("mv %0, tp" : "=r" (x) );
    80001dde:	8792                	mv	a5,tp
  int id = r_tp();
    80001de0:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001de2:	00779b13          	slli	s6,a5,0x7
    80001de6:	0000e717          	auipc	a4,0xe
    80001dea:	c6270713          	addi	a4,a4,-926 # 8000fa48 <pid_lock>
    80001dee:	975a                	add	a4,a4,s6
    80001df0:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001df4:	0000e717          	auipc	a4,0xe
    80001df8:	c8c70713          	addi	a4,a4,-884 # 8000fa80 <cpus+0x8>
    80001dfc:	9b3a                	add	s6,s6,a4
        p->state = RUNNING;
    80001dfe:	4c11                	li	s8,4
        c->proc = p;
    80001e00:	079e                	slli	a5,a5,0x7
    80001e02:	0000ea17          	auipc	s4,0xe
    80001e06:	c46a0a13          	addi	s4,s4,-954 # 8000fa48 <pid_lock>
    80001e0a:	9a3e                	add	s4,s4,a5
        found = 1;
    80001e0c:	4b85                	li	s7,1
    80001e0e:	a881                	j	80001e5e <scheduler+0x98>
      release(&p->lock);
    80001e10:	8526                	mv	a0,s1
    80001e12:	eb1fe0ef          	jal	80000cc2 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001e16:	16848493          	addi	s1,s1,360
    80001e1a:	03248e63          	beq	s1,s2,80001e56 <scheduler+0x90>
      acquire(&p->lock);
    80001e1e:	8526                	mv	a0,s1
    80001e20:	e0ffe0ef          	jal	80000c2e <acquire>
      if(p->state == RUNNABLE) {
    80001e24:	4c9c                	lw	a5,24(s1)
    80001e26:	ff3795e3          	bne	a5,s3,80001e10 <scheduler+0x4a>
        p->state = RUNNING;
    80001e2a:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001e2e:	029a3823          	sd	s1,48(s4)
    80001e32:	8512                	mv	a0,tp
  asm volatile("csrr %0, cycle" : "=r" (x));
    80001e34:	c00026f3          	rdcycle	a3
        log_ctx(cpuid(), p->pid, p->name, r_cycle()); // Modifications by Z. Liu and Y. Wang, 2025
    80001e38:	15848613          	addi	a2,s1,344
    80001e3c:	588c                	lw	a1,48(s1)
    80001e3e:	2501                	sext.w	a0,a0
    80001e40:	062040ef          	jal	80005ea2 <log_ctx>
        swtch(&c->context, &p->context);
    80001e44:	06048593          	addi	a1,s1,96
    80001e48:	855a                	mv	a0,s6
    80001e4a:	5ba000ef          	jal	80002404 <swtch>
        c->proc = 0;
    80001e4e:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001e52:	8ade                	mv	s5,s7
    80001e54:	bf75                	j	80001e10 <scheduler+0x4a>
    if(found == 0) {
    80001e56:	000a9463          	bnez	s5,80001e5e <scheduler+0x98>
      asm volatile("wfi");
    80001e5a:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001e5e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001e62:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001e66:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001e6a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001e6e:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001e70:	10079073          	csrw	sstatus,a5
    int found = 0;
    80001e74:	4a81                	li	s5,0
    for(p = proc; p < &proc[NPROC]; p++) {
    80001e76:	0000e497          	auipc	s1,0xe
    80001e7a:	00248493          	addi	s1,s1,2 # 8000fe78 <proc>
      if(p->state == RUNNABLE) {
    80001e7e:	498d                	li	s3,3
    for(p = proc; p < &proc[NPROC]; p++) {
    80001e80:	00014917          	auipc	s2,0x14
    80001e84:	9f890913          	addi	s2,s2,-1544 # 80015878 <tickslock>
    80001e88:	bf59                	j	80001e1e <scheduler+0x58>

0000000080001e8a <sched>:
{
    80001e8a:	7179                	addi	sp,sp,-48
    80001e8c:	f406                	sd	ra,40(sp)
    80001e8e:	f022                	sd	s0,32(sp)
    80001e90:	ec26                	sd	s1,24(sp)
    80001e92:	e84a                	sd	s2,16(sp)
    80001e94:	e44e                	sd	s3,8(sp)
    80001e96:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001e98:	aa1ff0ef          	jal	80001938 <myproc>
    80001e9c:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001e9e:	d21fe0ef          	jal	80000bbe <holding>
    80001ea2:	c935                	beqz	a0,80001f16 <sched+0x8c>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001ea4:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80001ea6:	2781                	sext.w	a5,a5
    80001ea8:	079e                	slli	a5,a5,0x7
    80001eaa:	0000e717          	auipc	a4,0xe
    80001eae:	b9e70713          	addi	a4,a4,-1122 # 8000fa48 <pid_lock>
    80001eb2:	97ba                	add	a5,a5,a4
    80001eb4:	0a87a703          	lw	a4,168(a5)
    80001eb8:	4785                	li	a5,1
    80001eba:	06f71463          	bne	a4,a5,80001f22 <sched+0x98>
  if(p->state == RUNNING)
    80001ebe:	4c98                	lw	a4,24(s1)
    80001ec0:	4791                	li	a5,4
    80001ec2:	06f70663          	beq	a4,a5,80001f2e <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001ec6:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001eca:	8b89                	andi	a5,a5,2
  if(intr_get())
    80001ecc:	e7bd                	bnez	a5,80001f3a <sched+0xb0>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001ece:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001ed0:	0000e917          	auipc	s2,0xe
    80001ed4:	b7890913          	addi	s2,s2,-1160 # 8000fa48 <pid_lock>
    80001ed8:	2781                	sext.w	a5,a5
    80001eda:	079e                	slli	a5,a5,0x7
    80001edc:	97ca                	add	a5,a5,s2
    80001ede:	0ac7a983          	lw	s3,172(a5)
    80001ee2:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001ee4:	2781                	sext.w	a5,a5
    80001ee6:	079e                	slli	a5,a5,0x7
    80001ee8:	07a1                	addi	a5,a5,8
    80001eea:	0000e597          	auipc	a1,0xe
    80001eee:	b8e58593          	addi	a1,a1,-1138 # 8000fa78 <cpus>
    80001ef2:	95be                	add	a1,a1,a5
    80001ef4:	06048513          	addi	a0,s1,96
    80001ef8:	50c000ef          	jal	80002404 <swtch>
    80001efc:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001efe:	2781                	sext.w	a5,a5
    80001f00:	079e                	slli	a5,a5,0x7
    80001f02:	993e                	add	s2,s2,a5
    80001f04:	0b392623          	sw	s3,172(s2)
}
    80001f08:	70a2                	ld	ra,40(sp)
    80001f0a:	7402                	ld	s0,32(sp)
    80001f0c:	64e2                	ld	s1,24(sp)
    80001f0e:	6942                	ld	s2,16(sp)
    80001f10:	69a2                	ld	s3,8(sp)
    80001f12:	6145                	addi	sp,sp,48
    80001f14:	8082                	ret
    panic("sched p->lock");
    80001f16:	00005517          	auipc	a0,0x5
    80001f1a:	28250513          	addi	a0,a0,642 # 80007198 <etext+0x198>
    80001f1e:	90dfe0ef          	jal	8000082a <panic>
    panic("sched locks");
    80001f22:	00005517          	auipc	a0,0x5
    80001f26:	28650513          	addi	a0,a0,646 # 800071a8 <etext+0x1a8>
    80001f2a:	901fe0ef          	jal	8000082a <panic>
    panic("sched RUNNING");
    80001f2e:	00005517          	auipc	a0,0x5
    80001f32:	28a50513          	addi	a0,a0,650 # 800071b8 <etext+0x1b8>
    80001f36:	8f5fe0ef          	jal	8000082a <panic>
    panic("sched interruptible");
    80001f3a:	00005517          	auipc	a0,0x5
    80001f3e:	28e50513          	addi	a0,a0,654 # 800071c8 <etext+0x1c8>
    80001f42:	8e9fe0ef          	jal	8000082a <panic>

0000000080001f46 <yield>:
{
    80001f46:	1101                	addi	sp,sp,-32
    80001f48:	ec06                	sd	ra,24(sp)
    80001f4a:	e822                	sd	s0,16(sp)
    80001f4c:	e426                	sd	s1,8(sp)
    80001f4e:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f50:	9e9ff0ef          	jal	80001938 <myproc>
    80001f54:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001f56:	cd9fe0ef          	jal	80000c2e <acquire>
  p->state = RUNNABLE;
    80001f5a:	478d                	li	a5,3
    80001f5c:	cc9c                	sw	a5,24(s1)
  sched();
    80001f5e:	f2dff0ef          	jal	80001e8a <sched>
  release(&p->lock);
    80001f62:	8526                	mv	a0,s1
    80001f64:	d5ffe0ef          	jal	80000cc2 <release>
}
    80001f68:	60e2                	ld	ra,24(sp)
    80001f6a:	6442                	ld	s0,16(sp)
    80001f6c:	64a2                	ld	s1,8(sp)
    80001f6e:	6105                	addi	sp,sp,32
    80001f70:	8082                	ret

0000000080001f72 <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80001f72:	7179                	addi	sp,sp,-48
    80001f74:	f406                	sd	ra,40(sp)
    80001f76:	f022                	sd	s0,32(sp)
    80001f78:	ec26                	sd	s1,24(sp)
    80001f7a:	e84a                	sd	s2,16(sp)
    80001f7c:	e44e                	sd	s3,8(sp)
    80001f7e:	1800                	addi	s0,sp,48
    80001f80:	89aa                	mv	s3,a0
    80001f82:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80001f84:	9b5ff0ef          	jal	80001938 <myproc>
    80001f88:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80001f8a:	ca5fe0ef          	jal	80000c2e <acquire>
  release(lk);
    80001f8e:	854a                	mv	a0,s2
    80001f90:	d33fe0ef          	jal	80000cc2 <release>

  // Go to sleep.
  p->chan = chan;
    80001f94:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80001f98:	4789                	li	a5,2
    80001f9a:	cc9c                	sw	a5,24(s1)

  sched();
    80001f9c:	eefff0ef          	jal	80001e8a <sched>

  // Tidy up.
  p->chan = 0;
    80001fa0:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80001fa4:	8526                	mv	a0,s1
    80001fa6:	d1dfe0ef          	jal	80000cc2 <release>
  acquire(lk);
    80001faa:	854a                	mv	a0,s2
    80001fac:	c83fe0ef          	jal	80000c2e <acquire>
}
    80001fb0:	70a2                	ld	ra,40(sp)
    80001fb2:	7402                	ld	s0,32(sp)
    80001fb4:	64e2                	ld	s1,24(sp)
    80001fb6:	6942                	ld	s2,16(sp)
    80001fb8:	69a2                	ld	s3,8(sp)
    80001fba:	6145                	addi	sp,sp,48
    80001fbc:	8082                	ret

0000000080001fbe <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    80001fbe:	7139                	addi	sp,sp,-64
    80001fc0:	fc06                	sd	ra,56(sp)
    80001fc2:	f822                	sd	s0,48(sp)
    80001fc4:	f426                	sd	s1,40(sp)
    80001fc6:	f04a                	sd	s2,32(sp)
    80001fc8:	ec4e                	sd	s3,24(sp)
    80001fca:	e852                	sd	s4,16(sp)
    80001fcc:	e456                	sd	s5,8(sp)
    80001fce:	0080                	addi	s0,sp,64
    80001fd0:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    80001fd2:	0000e497          	auipc	s1,0xe
    80001fd6:	ea648493          	addi	s1,s1,-346 # 8000fe78 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80001fda:	4989                	li	s3,2
        p->state = RUNNABLE;
    80001fdc:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80001fde:	00014917          	auipc	s2,0x14
    80001fe2:	89a90913          	addi	s2,s2,-1894 # 80015878 <tickslock>
    80001fe6:	a801                	j	80001ff6 <wakeup+0x38>
      }
      release(&p->lock);
    80001fe8:	8526                	mv	a0,s1
    80001fea:	cd9fe0ef          	jal	80000cc2 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001fee:	16848493          	addi	s1,s1,360
    80001ff2:	03248263          	beq	s1,s2,80002016 <wakeup+0x58>
    if(p != myproc()){
    80001ff6:	943ff0ef          	jal	80001938 <myproc>
    80001ffa:	fe950ae3          	beq	a0,s1,80001fee <wakeup+0x30>
      acquire(&p->lock);
    80001ffe:	8526                	mv	a0,s1
    80002000:	c2ffe0ef          	jal	80000c2e <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80002004:	4c9c                	lw	a5,24(s1)
    80002006:	ff3791e3          	bne	a5,s3,80001fe8 <wakeup+0x2a>
    8000200a:	709c                	ld	a5,32(s1)
    8000200c:	fd479ee3          	bne	a5,s4,80001fe8 <wakeup+0x2a>
        p->state = RUNNABLE;
    80002010:	0154ac23          	sw	s5,24(s1)
    80002014:	bfd1                	j	80001fe8 <wakeup+0x2a>
    }
  }
}
    80002016:	70e2                	ld	ra,56(sp)
    80002018:	7442                	ld	s0,48(sp)
    8000201a:	74a2                	ld	s1,40(sp)
    8000201c:	7902                	ld	s2,32(sp)
    8000201e:	69e2                	ld	s3,24(sp)
    80002020:	6a42                	ld	s4,16(sp)
    80002022:	6aa2                	ld	s5,8(sp)
    80002024:	6121                	addi	sp,sp,64
    80002026:	8082                	ret

0000000080002028 <reparent>:
{
    80002028:	7179                	addi	sp,sp,-48
    8000202a:	f406                	sd	ra,40(sp)
    8000202c:	f022                	sd	s0,32(sp)
    8000202e:	ec26                	sd	s1,24(sp)
    80002030:	e84a                	sd	s2,16(sp)
    80002032:	e44e                	sd	s3,8(sp)
    80002034:	e052                	sd	s4,0(sp)
    80002036:	1800                	addi	s0,sp,48
    80002038:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    8000203a:	0000e497          	auipc	s1,0xe
    8000203e:	e3e48493          	addi	s1,s1,-450 # 8000fe78 <proc>
      pp->parent = initproc;
    80002042:	00006a17          	auipc	s4,0x6
    80002046:	8eea0a13          	addi	s4,s4,-1810 # 80007930 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    8000204a:	00014997          	auipc	s3,0x14
    8000204e:	82e98993          	addi	s3,s3,-2002 # 80015878 <tickslock>
    80002052:	a029                	j	8000205c <reparent+0x34>
    80002054:	16848493          	addi	s1,s1,360
    80002058:	01348b63          	beq	s1,s3,8000206e <reparent+0x46>
    if(pp->parent == p){
    8000205c:	7c9c                	ld	a5,56(s1)
    8000205e:	ff279be3          	bne	a5,s2,80002054 <reparent+0x2c>
      pp->parent = initproc;
    80002062:	000a3503          	ld	a0,0(s4)
    80002066:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80002068:	f57ff0ef          	jal	80001fbe <wakeup>
    8000206c:	b7e5                	j	80002054 <reparent+0x2c>
}
    8000206e:	70a2                	ld	ra,40(sp)
    80002070:	7402                	ld	s0,32(sp)
    80002072:	64e2                	ld	s1,24(sp)
    80002074:	6942                	ld	s2,16(sp)
    80002076:	69a2                	ld	s3,8(sp)
    80002078:	6a02                	ld	s4,0(sp)
    8000207a:	6145                	addi	sp,sp,48
    8000207c:	8082                	ret

000000008000207e <kexit>:
{
    8000207e:	7179                	addi	sp,sp,-48
    80002080:	f406                	sd	ra,40(sp)
    80002082:	f022                	sd	s0,32(sp)
    80002084:	ec26                	sd	s1,24(sp)
    80002086:	e84a                	sd	s2,16(sp)
    80002088:	e44e                	sd	s3,8(sp)
    8000208a:	e052                	sd	s4,0(sp)
    8000208c:	1800                	addi	s0,sp,48
    8000208e:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002090:	8a9ff0ef          	jal	80001938 <myproc>
    80002094:	89aa                	mv	s3,a0
  if(p == initproc)
    80002096:	00006797          	auipc	a5,0x6
    8000209a:	89a7b783          	ld	a5,-1894(a5) # 80007930 <initproc>
    8000209e:	0d050493          	addi	s1,a0,208
    800020a2:	15050913          	addi	s2,a0,336
    800020a6:	00a79b63          	bne	a5,a0,800020bc <kexit+0x3e>
    panic("init exiting");
    800020aa:	00005517          	auipc	a0,0x5
    800020ae:	13650513          	addi	a0,a0,310 # 800071e0 <etext+0x1e0>
    800020b2:	f78fe0ef          	jal	8000082a <panic>
  for(int fd = 0; fd < NOFILE; fd++){
    800020b6:	04a1                	addi	s1,s1,8
    800020b8:	01248963          	beq	s1,s2,800020ca <kexit+0x4c>
    if(p->ofile[fd]){
    800020bc:	6088                	ld	a0,0(s1)
    800020be:	dd65                	beqz	a0,800020b6 <kexit+0x38>
      fileclose(f);
    800020c0:	2cc020ef          	jal	8000438c <fileclose>
      p->ofile[fd] = 0;
    800020c4:	0004b023          	sd	zero,0(s1)
    800020c8:	b7fd                	j	800020b6 <kexit+0x38>
  begin_op();
    800020ca:	69f010ef          	jal	80003f68 <begin_op>
  iput(p->cwd);
    800020ce:	1509b503          	ld	a0,336(s3)
    800020d2:	60c010ef          	jal	800036de <iput>
  end_op();
    800020d6:	703010ef          	jal	80003fd8 <end_op>
  p->cwd = 0;
    800020da:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    800020de:	0000e517          	auipc	a0,0xe
    800020e2:	98250513          	addi	a0,a0,-1662 # 8000fa60 <wait_lock>
    800020e6:	b49fe0ef          	jal	80000c2e <acquire>
  reparent(p);
    800020ea:	854e                	mv	a0,s3
    800020ec:	f3dff0ef          	jal	80002028 <reparent>
  wakeup(p->parent);
    800020f0:	0389b503          	ld	a0,56(s3)
    800020f4:	ecbff0ef          	jal	80001fbe <wakeup>
  acquire(&p->lock);
    800020f8:	854e                	mv	a0,s3
    800020fa:	b35fe0ef          	jal	80000c2e <acquire>
  p->xstate = status;
    800020fe:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    80002102:	4795                	li	a5,5
    80002104:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80002108:	0000e517          	auipc	a0,0xe
    8000210c:	95850513          	addi	a0,a0,-1704 # 8000fa60 <wait_lock>
    80002110:	bb3fe0ef          	jal	80000cc2 <release>
  sched();
    80002114:	d77ff0ef          	jal	80001e8a <sched>
  panic("zombie exit");
    80002118:	00005517          	auipc	a0,0x5
    8000211c:	0d850513          	addi	a0,a0,216 # 800071f0 <etext+0x1f0>
    80002120:	f0afe0ef          	jal	8000082a <panic>

0000000080002124 <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    80002124:	7179                	addi	sp,sp,-48
    80002126:	f406                	sd	ra,40(sp)
    80002128:	f022                	sd	s0,32(sp)
    8000212a:	ec26                	sd	s1,24(sp)
    8000212c:	e84a                	sd	s2,16(sp)
    8000212e:	e44e                	sd	s3,8(sp)
    80002130:	1800                	addi	s0,sp,48
    80002132:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    80002134:	0000e497          	auipc	s1,0xe
    80002138:	d4448493          	addi	s1,s1,-700 # 8000fe78 <proc>
    8000213c:	00013997          	auipc	s3,0x13
    80002140:	73c98993          	addi	s3,s3,1852 # 80015878 <tickslock>
    acquire(&p->lock);
    80002144:	8526                	mv	a0,s1
    80002146:	ae9fe0ef          	jal	80000c2e <acquire>
    if(p->pid == pid){
    8000214a:	589c                	lw	a5,48(s1)
    8000214c:	01278b63          	beq	a5,s2,80002162 <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002150:	8526                	mv	a0,s1
    80002152:	b71fe0ef          	jal	80000cc2 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80002156:	16848493          	addi	s1,s1,360
    8000215a:	ff3495e3          	bne	s1,s3,80002144 <kkill+0x20>
  }
  return -1;
    8000215e:	557d                	li	a0,-1
    80002160:	a819                	j	80002176 <kkill+0x52>
      p->killed = 1;
    80002162:	4785                	li	a5,1
    80002164:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    80002166:	4c98                	lw	a4,24(s1)
    80002168:	4789                	li	a5,2
    8000216a:	00f70d63          	beq	a4,a5,80002184 <kkill+0x60>
      release(&p->lock);
    8000216e:	8526                	mv	a0,s1
    80002170:	b53fe0ef          	jal	80000cc2 <release>
      return 0;
    80002174:	4501                	li	a0,0
}
    80002176:	70a2                	ld	ra,40(sp)
    80002178:	7402                	ld	s0,32(sp)
    8000217a:	64e2                	ld	s1,24(sp)
    8000217c:	6942                	ld	s2,16(sp)
    8000217e:	69a2                	ld	s3,8(sp)
    80002180:	6145                	addi	sp,sp,48
    80002182:	8082                	ret
        p->state = RUNNABLE;
    80002184:	478d                	li	a5,3
    80002186:	cc9c                	sw	a5,24(s1)
    80002188:	b7dd                	j	8000216e <kkill+0x4a>

000000008000218a <setkilled>:

void
setkilled(struct proc *p)
{
    8000218a:	1101                	addi	sp,sp,-32
    8000218c:	ec06                	sd	ra,24(sp)
    8000218e:	e822                	sd	s0,16(sp)
    80002190:	e426                	sd	s1,8(sp)
    80002192:	1000                	addi	s0,sp,32
    80002194:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002196:	a99fe0ef          	jal	80000c2e <acquire>
  p->killed = 1;
    8000219a:	4785                	li	a5,1
    8000219c:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    8000219e:	8526                	mv	a0,s1
    800021a0:	b23fe0ef          	jal	80000cc2 <release>
}
    800021a4:	60e2                	ld	ra,24(sp)
    800021a6:	6442                	ld	s0,16(sp)
    800021a8:	64a2                	ld	s1,8(sp)
    800021aa:	6105                	addi	sp,sp,32
    800021ac:	8082                	ret

00000000800021ae <killed>:

int
killed(struct proc *p)
{
    800021ae:	1101                	addi	sp,sp,-32
    800021b0:	ec06                	sd	ra,24(sp)
    800021b2:	e822                	sd	s0,16(sp)
    800021b4:	e426                	sd	s1,8(sp)
    800021b6:	e04a                	sd	s2,0(sp)
    800021b8:	1000                	addi	s0,sp,32
    800021ba:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    800021bc:	a73fe0ef          	jal	80000c2e <acquire>
  k = p->killed;
    800021c0:	549c                	lw	a5,40(s1)
    800021c2:	893e                	mv	s2,a5
  release(&p->lock);
    800021c4:	8526                	mv	a0,s1
    800021c6:	afdfe0ef          	jal	80000cc2 <release>
  return k;
}
    800021ca:	854a                	mv	a0,s2
    800021cc:	60e2                	ld	ra,24(sp)
    800021ce:	6442                	ld	s0,16(sp)
    800021d0:	64a2                	ld	s1,8(sp)
    800021d2:	6902                	ld	s2,0(sp)
    800021d4:	6105                	addi	sp,sp,32
    800021d6:	8082                	ret

00000000800021d8 <kwait>:
{
    800021d8:	715d                	addi	sp,sp,-80
    800021da:	e486                	sd	ra,72(sp)
    800021dc:	e0a2                	sd	s0,64(sp)
    800021de:	fc26                	sd	s1,56(sp)
    800021e0:	f84a                	sd	s2,48(sp)
    800021e2:	f44e                	sd	s3,40(sp)
    800021e4:	f052                	sd	s4,32(sp)
    800021e6:	ec56                	sd	s5,24(sp)
    800021e8:	e85a                	sd	s6,16(sp)
    800021ea:	e45e                	sd	s7,8(sp)
    800021ec:	0880                	addi	s0,sp,80
    800021ee:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    800021f0:	f48ff0ef          	jal	80001938 <myproc>
    800021f4:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800021f6:	0000e517          	auipc	a0,0xe
    800021fa:	86a50513          	addi	a0,a0,-1942 # 8000fa60 <wait_lock>
    800021fe:	a31fe0ef          	jal	80000c2e <acquire>
        if(pp->state == ZOMBIE){
    80002202:	4a15                	li	s4,5
        havekids = 1;
    80002204:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002206:	00013997          	auipc	s3,0x13
    8000220a:	67298993          	addi	s3,s3,1650 # 80015878 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    8000220e:	0000eb17          	auipc	s6,0xe
    80002212:	852b0b13          	addi	s6,s6,-1966 # 8000fa60 <wait_lock>
    80002216:	a869                	j	800022b0 <kwait+0xd8>
          pid = pp->pid;
    80002218:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    8000221c:	000b8c63          	beqz	s7,80002234 <kwait+0x5c>
    80002220:	4691                	li	a3,4
    80002222:	02c48613          	addi	a2,s1,44
    80002226:	85de                	mv	a1,s7
    80002228:	05093503          	ld	a0,80(s2)
    8000222c:	c32ff0ef          	jal	8000165e <copyout>
    80002230:	02054a63          	bltz	a0,80002264 <kwait+0x8c>
          freeproc(pp);
    80002234:	8526                	mv	a0,s1
    80002236:	8d7ff0ef          	jal	80001b0c <freeproc>
          release(&pp->lock);
    8000223a:	8526                	mv	a0,s1
    8000223c:	a87fe0ef          	jal	80000cc2 <release>
          release(&wait_lock);
    80002240:	0000e517          	auipc	a0,0xe
    80002244:	82050513          	addi	a0,a0,-2016 # 8000fa60 <wait_lock>
    80002248:	a7bfe0ef          	jal	80000cc2 <release>
}
    8000224c:	854e                	mv	a0,s3
    8000224e:	60a6                	ld	ra,72(sp)
    80002250:	6406                	ld	s0,64(sp)
    80002252:	74e2                	ld	s1,56(sp)
    80002254:	7942                	ld	s2,48(sp)
    80002256:	79a2                	ld	s3,40(sp)
    80002258:	7a02                	ld	s4,32(sp)
    8000225a:	6ae2                	ld	s5,24(sp)
    8000225c:	6b42                	ld	s6,16(sp)
    8000225e:	6ba2                	ld	s7,8(sp)
    80002260:	6161                	addi	sp,sp,80
    80002262:	8082                	ret
            release(&pp->lock);
    80002264:	8526                	mv	a0,s1
    80002266:	a5dfe0ef          	jal	80000cc2 <release>
            release(&wait_lock);
    8000226a:	0000d517          	auipc	a0,0xd
    8000226e:	7f650513          	addi	a0,a0,2038 # 8000fa60 <wait_lock>
    80002272:	a51fe0ef          	jal	80000cc2 <release>
            return -1;
    80002276:	59fd                	li	s3,-1
    80002278:	bfd1                	j	8000224c <kwait+0x74>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000227a:	16848493          	addi	s1,s1,360
    8000227e:	03348063          	beq	s1,s3,8000229e <kwait+0xc6>
      if(pp->parent == p){
    80002282:	7c9c                	ld	a5,56(s1)
    80002284:	ff279be3          	bne	a5,s2,8000227a <kwait+0xa2>
        acquire(&pp->lock);
    80002288:	8526                	mv	a0,s1
    8000228a:	9a5fe0ef          	jal	80000c2e <acquire>
        if(pp->state == ZOMBIE){
    8000228e:	4c9c                	lw	a5,24(s1)
    80002290:	f94784e3          	beq	a5,s4,80002218 <kwait+0x40>
        release(&pp->lock);
    80002294:	8526                	mv	a0,s1
    80002296:	a2dfe0ef          	jal	80000cc2 <release>
        havekids = 1;
    8000229a:	8756                	mv	a4,s5
    8000229c:	bff9                	j	8000227a <kwait+0xa2>
    if(!havekids || killed(p)){
    8000229e:	cf19                	beqz	a4,800022bc <kwait+0xe4>
    800022a0:	854a                	mv	a0,s2
    800022a2:	f0dff0ef          	jal	800021ae <killed>
    800022a6:	e919                	bnez	a0,800022bc <kwait+0xe4>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800022a8:	85da                	mv	a1,s6
    800022aa:	854a                	mv	a0,s2
    800022ac:	cc7ff0ef          	jal	80001f72 <sleep>
    havekids = 0;
    800022b0:	4701                	li	a4,0
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800022b2:	0000e497          	auipc	s1,0xe
    800022b6:	bc648493          	addi	s1,s1,-1082 # 8000fe78 <proc>
    800022ba:	b7e1                	j	80002282 <kwait+0xaa>
      release(&wait_lock);
    800022bc:	0000d517          	auipc	a0,0xd
    800022c0:	7a450513          	addi	a0,a0,1956 # 8000fa60 <wait_lock>
    800022c4:	9fffe0ef          	jal	80000cc2 <release>
      return -1;
    800022c8:	59fd                	li	s3,-1
    800022ca:	b749                	j	8000224c <kwait+0x74>

00000000800022cc <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800022cc:	7179                	addi	sp,sp,-48
    800022ce:	f406                	sd	ra,40(sp)
    800022d0:	f022                	sd	s0,32(sp)
    800022d2:	ec26                	sd	s1,24(sp)
    800022d4:	e84a                	sd	s2,16(sp)
    800022d6:	e44e                	sd	s3,8(sp)
    800022d8:	e052                	sd	s4,0(sp)
    800022da:	1800                	addi	s0,sp,48
    800022dc:	84aa                	mv	s1,a0
    800022de:	8a2e                	mv	s4,a1
    800022e0:	89b2                	mv	s3,a2
    800022e2:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800022e4:	e54ff0ef          	jal	80001938 <myproc>
  if(user_dst){
    800022e8:	cc99                	beqz	s1,80002306 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    800022ea:	86ca                	mv	a3,s2
    800022ec:	864e                	mv	a2,s3
    800022ee:	85d2                	mv	a1,s4
    800022f0:	6928                	ld	a0,80(a0)
    800022f2:	b6cff0ef          	jal	8000165e <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800022f6:	70a2                	ld	ra,40(sp)
    800022f8:	7402                	ld	s0,32(sp)
    800022fa:	64e2                	ld	s1,24(sp)
    800022fc:	6942                	ld	s2,16(sp)
    800022fe:	69a2                	ld	s3,8(sp)
    80002300:	6a02                	ld	s4,0(sp)
    80002302:	6145                	addi	sp,sp,48
    80002304:	8082                	ret
    memmove((char *)dst, src, len);
    80002306:	0009061b          	sext.w	a2,s2
    8000230a:	85ce                	mv	a1,s3
    8000230c:	8552                	mv	a0,s4
    8000230e:	a51fe0ef          	jal	80000d5e <memmove>
    return 0;
    80002312:	8526                	mv	a0,s1
    80002314:	b7cd                	j	800022f6 <either_copyout+0x2a>

0000000080002316 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002316:	7179                	addi	sp,sp,-48
    80002318:	f406                	sd	ra,40(sp)
    8000231a:	f022                	sd	s0,32(sp)
    8000231c:	ec26                	sd	s1,24(sp)
    8000231e:	e84a                	sd	s2,16(sp)
    80002320:	e44e                	sd	s3,8(sp)
    80002322:	e052                	sd	s4,0(sp)
    80002324:	1800                	addi	s0,sp,48
    80002326:	8a2a                	mv	s4,a0
    80002328:	84ae                	mv	s1,a1
    8000232a:	89b2                	mv	s3,a2
    8000232c:	8936                	mv	s2,a3
  struct proc *p = myproc();
    8000232e:	e0aff0ef          	jal	80001938 <myproc>
  if(user_src){
    80002332:	cc99                	beqz	s1,80002350 <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    80002334:	86ca                	mv	a3,s2
    80002336:	864e                	mv	a2,s3
    80002338:	85d2                	mv	a1,s4
    8000233a:	6928                	ld	a0,80(a0)
    8000233c:	be0ff0ef          	jal	8000171c <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    80002340:	70a2                	ld	ra,40(sp)
    80002342:	7402                	ld	s0,32(sp)
    80002344:	64e2                	ld	s1,24(sp)
    80002346:	6942                	ld	s2,16(sp)
    80002348:	69a2                	ld	s3,8(sp)
    8000234a:	6a02                	ld	s4,0(sp)
    8000234c:	6145                	addi	sp,sp,48
    8000234e:	8082                	ret
    memmove(dst, (char*)src, len);
    80002350:	0009061b          	sext.w	a2,s2
    80002354:	85ce                	mv	a1,s3
    80002356:	8552                	mv	a0,s4
    80002358:	a07fe0ef          	jal	80000d5e <memmove>
    return 0;
    8000235c:	8526                	mv	a0,s1
    8000235e:	b7cd                	j	80002340 <either_copyin+0x2a>

0000000080002360 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002360:	715d                	addi	sp,sp,-80
    80002362:	e486                	sd	ra,72(sp)
    80002364:	e0a2                	sd	s0,64(sp)
    80002366:	fc26                	sd	s1,56(sp)
    80002368:	f84a                	sd	s2,48(sp)
    8000236a:	f44e                	sd	s3,40(sp)
    8000236c:	f052                	sd	s4,32(sp)
    8000236e:	ec56                	sd	s5,24(sp)
    80002370:	e85a                	sd	s6,16(sp)
    80002372:	e45e                	sd	s7,8(sp)
    80002374:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002376:	00005517          	auipc	a0,0x5
    8000237a:	d0250513          	addi	a0,a0,-766 # 80007078 <etext+0x78>
    8000237e:	982fe0ef          	jal	80000500 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002382:	0000e497          	auipc	s1,0xe
    80002386:	c4e48493          	addi	s1,s1,-946 # 8000ffd0 <proc+0x158>
    8000238a:	00013917          	auipc	s2,0x13
    8000238e:	64690913          	addi	s2,s2,1606 # 800159d0 <bcache+0x110>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002392:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002394:	00005997          	auipc	s3,0x5
    80002398:	e6c98993          	addi	s3,s3,-404 # 80007200 <etext+0x200>
    printf("%d %s %s", p->pid, state, p->name);
    8000239c:	00005a97          	auipc	s5,0x5
    800023a0:	e6ca8a93          	addi	s5,s5,-404 # 80007208 <etext+0x208>
    printf("\n");
    800023a4:	00005a17          	auipc	s4,0x5
    800023a8:	cd4a0a13          	addi	s4,s4,-812 # 80007078 <etext+0x78>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800023ac:	00005b97          	auipc	s7,0x5
    800023b0:	424b8b93          	addi	s7,s7,1060 # 800077d0 <states.0>
    800023b4:	a829                	j	800023ce <procdump+0x6e>
    printf("%d %s %s", p->pid, state, p->name);
    800023b6:	ed86a583          	lw	a1,-296(a3)
    800023ba:	8556                	mv	a0,s5
    800023bc:	944fe0ef          	jal	80000500 <printf>
    printf("\n");
    800023c0:	8552                	mv	a0,s4
    800023c2:	93efe0ef          	jal	80000500 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800023c6:	16848493          	addi	s1,s1,360
    800023ca:	03248263          	beq	s1,s2,800023ee <procdump+0x8e>
    if(p->state == UNUSED)
    800023ce:	86a6                	mv	a3,s1
    800023d0:	ec04a783          	lw	a5,-320(s1)
    800023d4:	dbed                	beqz	a5,800023c6 <procdump+0x66>
      state = "???";
    800023d6:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800023d8:	fcfb6fe3          	bltu	s6,a5,800023b6 <procdump+0x56>
    800023dc:	02079713          	slli	a4,a5,0x20
    800023e0:	01d75793          	srli	a5,a4,0x1d
    800023e4:	97de                	add	a5,a5,s7
    800023e6:	6390                	ld	a2,0(a5)
    800023e8:	f679                	bnez	a2,800023b6 <procdump+0x56>
      state = "???";
    800023ea:	864e                	mv	a2,s3
    800023ec:	b7e9                	j	800023b6 <procdump+0x56>
  }
}
    800023ee:	60a6                	ld	ra,72(sp)
    800023f0:	6406                	ld	s0,64(sp)
    800023f2:	74e2                	ld	s1,56(sp)
    800023f4:	7942                	ld	s2,48(sp)
    800023f6:	79a2                	ld	s3,40(sp)
    800023f8:	7a02                	ld	s4,32(sp)
    800023fa:	6ae2                	ld	s5,24(sp)
    800023fc:	6b42                	ld	s6,16(sp)
    800023fe:	6ba2                	ld	s7,8(sp)
    80002400:	6161                	addi	sp,sp,80
    80002402:	8082                	ret

0000000080002404 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002404:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002408:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    8000240c:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    8000240e:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80002410:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002414:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002418:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    8000241c:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80002420:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80002424:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002428:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    8000242c:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80002430:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80002434:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002438:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    8000243c:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80002440:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80002442:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80002444:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002448:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    8000244c:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    80002450:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80002454:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002458:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    8000245c:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    80002460:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80002464:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002468:	0685bd83          	ld	s11,104(a1)
        
        ret
    8000246c:	8082                	ret

000000008000246e <trapinit>:

extern int devintr();

void
trapinit(void)
{
    8000246e:	1141                	addi	sp,sp,-16
    80002470:	e406                	sd	ra,8(sp)
    80002472:	e022                	sd	s0,0(sp)
    80002474:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002476:	00005597          	auipc	a1,0x5
    8000247a:	dd258593          	addi	a1,a1,-558 # 80007248 <etext+0x248>
    8000247e:	00013517          	auipc	a0,0x13
    80002482:	3fa50513          	addi	a0,a0,1018 # 80015878 <tickslock>
    80002486:	f1efe0ef          	jal	80000ba4 <initlock>
}
    8000248a:	60a2                	ld	ra,8(sp)
    8000248c:	6402                	ld	s0,0(sp)
    8000248e:	0141                	addi	sp,sp,16
    80002490:	8082                	ret

0000000080002492 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002492:	1141                	addi	sp,sp,-16
    80002494:	e406                	sd	ra,8(sp)
    80002496:	e022                	sd	s0,0(sp)
    80002498:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000249a:	00003797          	auipc	a5,0x3
    8000249e:	2e678793          	addi	a5,a5,742 # 80005780 <kernelvec>
    800024a2:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800024a6:	60a2                	ld	ra,8(sp)
    800024a8:	6402                	ld	s0,0(sp)
    800024aa:	0141                	addi	sp,sp,16
    800024ac:	8082                	ret

00000000800024ae <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    800024ae:	1141                	addi	sp,sp,-16
    800024b0:	e406                	sd	ra,8(sp)
    800024b2:	e022                	sd	s0,0(sp)
    800024b4:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    800024b6:	c82ff0ef          	jal	80001938 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800024ba:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800024be:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800024c0:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    800024c4:	04000737          	lui	a4,0x4000
    800024c8:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800024ca:	0732                	slli	a4,a4,0xc
    800024cc:	00004797          	auipc	a5,0x4
    800024d0:	b3478793          	addi	a5,a5,-1228 # 80006000 <_trampoline>
    800024d4:	00004697          	auipc	a3,0x4
    800024d8:	b2c68693          	addi	a3,a3,-1236 # 80006000 <_trampoline>
    800024dc:	8f95                	sub	a5,a5,a3
    800024de:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    800024e0:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800024e4:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800024e6:	18002773          	csrr	a4,satp
    800024ea:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800024ec:	6d38                	ld	a4,88(a0)
    800024ee:	613c                	ld	a5,64(a0)
    800024f0:	6685                	lui	a3,0x1
    800024f2:	97b6                	add	a5,a5,a3
    800024f4:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800024f6:	6d3c                	ld	a5,88(a0)
    800024f8:	00000717          	auipc	a4,0x0
    800024fc:	0fc70713          	addi	a4,a4,252 # 800025f4 <usertrap>
    80002500:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80002502:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80002504:	8712                	mv	a4,tp
    80002506:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002508:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    8000250c:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002510:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002514:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002518:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000251a:	6f9c                	ld	a5,24(a5)
    8000251c:	14179073          	csrw	sepc,a5
}
    80002520:	60a2                	ld	ra,8(sp)
    80002522:	6402                	ld	s0,0(sp)
    80002524:	0141                	addi	sp,sp,16
    80002526:	8082                	ret

0000000080002528 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002528:	1141                	addi	sp,sp,-16
    8000252a:	e406                	sd	ra,8(sp)
    8000252c:	e022                	sd	s0,0(sp)
    8000252e:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80002530:	bd4ff0ef          	jal	80001904 <cpuid>
    80002534:	cd11                	beqz	a0,80002550 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    80002536:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    8000253a:	000f4737          	lui	a4,0xf4
    8000253e:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80002542:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80002544:	14d79073          	csrw	stimecmp,a5
}
    80002548:	60a2                	ld	ra,8(sp)
    8000254a:	6402                	ld	s0,0(sp)
    8000254c:	0141                	addi	sp,sp,16
    8000254e:	8082                	ret
    acquire(&tickslock);
    80002550:	00013517          	auipc	a0,0x13
    80002554:	32850513          	addi	a0,a0,808 # 80015878 <tickslock>
    80002558:	ed6fe0ef          	jal	80000c2e <acquire>
    ticks++;
    8000255c:	00005717          	auipc	a4,0x5
    80002560:	3dc70713          	addi	a4,a4,988 # 80007938 <ticks>
    80002564:	431c                	lw	a5,0(a4)
    80002566:	2785                	addiw	a5,a5,1
    80002568:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    8000256a:	853a                	mv	a0,a4
    8000256c:	a53ff0ef          	jal	80001fbe <wakeup>
    release(&tickslock);
    80002570:	00013517          	auipc	a0,0x13
    80002574:	30850513          	addi	a0,a0,776 # 80015878 <tickslock>
    80002578:	f4afe0ef          	jal	80000cc2 <release>
    8000257c:	bf6d                	j	80002536 <clockintr+0xe>

000000008000257e <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000257e:	1101                	addi	sp,sp,-32
    80002580:	ec06                	sd	ra,24(sp)
    80002582:	e822                	sd	s0,16(sp)
    80002584:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002586:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    8000258a:	57fd                	li	a5,-1
    8000258c:	17fe                	slli	a5,a5,0x3f
    8000258e:	07a5                	addi	a5,a5,9
    80002590:	00f70c63          	beq	a4,a5,800025a8 <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    80002594:	57fd                	li	a5,-1
    80002596:	17fe                	slli	a5,a5,0x3f
    80002598:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    8000259a:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    8000259c:	04f70863          	beq	a4,a5,800025ec <devintr+0x6e>
  }
}
    800025a0:	60e2                	ld	ra,24(sp)
    800025a2:	6442                	ld	s0,16(sp)
    800025a4:	6105                	addi	sp,sp,32
    800025a6:	8082                	ret
    800025a8:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    800025aa:	282030ef          	jal	8000582c <plic_claim>
    800025ae:	872a                	mv	a4,a0
    800025b0:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    800025b2:	47a9                	li	a5,10
    800025b4:	00f50963          	beq	a0,a5,800025c6 <devintr+0x48>
    } else if(irq == VIRTIO0_IRQ){
    800025b8:	4785                	li	a5,1
    800025ba:	00f50963          	beq	a0,a5,800025cc <devintr+0x4e>
    return 1;
    800025be:	4505                	li	a0,1
    } else if(irq){
    800025c0:	eb09                	bnez	a4,800025d2 <devintr+0x54>
    800025c2:	64a2                	ld	s1,8(sp)
    800025c4:	bff1                	j	800025a0 <devintr+0x22>
      uartintr();
    800025c6:	c34fe0ef          	jal	800009fa <uartintr>
    if(irq)
    800025ca:	a819                	j	800025e0 <devintr+0x62>
      virtio_disk_intr();
    800025cc:	6f6030ef          	jal	80005cc2 <virtio_disk_intr>
    if(irq)
    800025d0:	a801                	j	800025e0 <devintr+0x62>
      printf("unexpected interrupt irq=%d\n", irq);
    800025d2:	85ba                	mv	a1,a4
    800025d4:	00005517          	auipc	a0,0x5
    800025d8:	c7c50513          	addi	a0,a0,-900 # 80007250 <etext+0x250>
    800025dc:	f25fd0ef          	jal	80000500 <printf>
      plic_complete(irq);
    800025e0:	8526                	mv	a0,s1
    800025e2:	26a030ef          	jal	8000584c <plic_complete>
    return 1;
    800025e6:	4505                	li	a0,1
    800025e8:	64a2                	ld	s1,8(sp)
    800025ea:	bf5d                	j	800025a0 <devintr+0x22>
    clockintr();
    800025ec:	f3dff0ef          	jal	80002528 <clockintr>
    return 2;
    800025f0:	4509                	li	a0,2
    800025f2:	b77d                	j	800025a0 <devintr+0x22>

00000000800025f4 <usertrap>:
{
    800025f4:	1101                	addi	sp,sp,-32
    800025f6:	ec06                	sd	ra,24(sp)
    800025f8:	e822                	sd	s0,16(sp)
    800025fa:	e426                	sd	s1,8(sp)
    800025fc:	e04a                	sd	s2,0(sp)
    800025fe:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002600:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80002604:	1007f793          	andi	a5,a5,256
    80002608:	eba5                	bnez	a5,80002678 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000260a:	00003797          	auipc	a5,0x3
    8000260e:	17678793          	addi	a5,a5,374 # 80005780 <kernelvec>
    80002612:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002616:	b22ff0ef          	jal	80001938 <myproc>
    8000261a:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    8000261c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000261e:	14102773          	csrr	a4,sepc
    80002622:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002624:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80002628:	47a1                	li	a5,8
    8000262a:	04f70d63          	beq	a4,a5,80002684 <usertrap+0x90>
  } else if((which_dev = devintr()) != 0){
    8000262e:	f51ff0ef          	jal	8000257e <devintr>
    80002632:	892a                	mv	s2,a0
    80002634:	e945                	bnez	a0,800026e4 <usertrap+0xf0>
    80002636:	14202773          	csrr	a4,scause
  } else if((r_scause() == 15 || r_scause() == 13) &&
    8000263a:	47bd                	li	a5,15
    8000263c:	08f70863          	beq	a4,a5,800026cc <usertrap+0xd8>
    80002640:	14202773          	csrr	a4,scause
    80002644:	47b5                	li	a5,13
    80002646:	08f70363          	beq	a4,a5,800026cc <usertrap+0xd8>
    8000264a:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    8000264e:	5890                	lw	a2,48(s1)
    80002650:	00005517          	auipc	a0,0x5
    80002654:	c4050513          	addi	a0,a0,-960 # 80007290 <etext+0x290>
    80002658:	ea9fd0ef          	jal	80000500 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000265c:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002660:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80002664:	00005517          	auipc	a0,0x5
    80002668:	c5c50513          	addi	a0,a0,-932 # 800072c0 <etext+0x2c0>
    8000266c:	e95fd0ef          	jal	80000500 <printf>
    setkilled(p);
    80002670:	8526                	mv	a0,s1
    80002672:	b19ff0ef          	jal	8000218a <setkilled>
    80002676:	a035                	j	800026a2 <usertrap+0xae>
    panic("usertrap: not from user mode");
    80002678:	00005517          	auipc	a0,0x5
    8000267c:	bf850513          	addi	a0,a0,-1032 # 80007270 <etext+0x270>
    80002680:	9aafe0ef          	jal	8000082a <panic>
    if(killed(p))
    80002684:	b2bff0ef          	jal	800021ae <killed>
    80002688:	ed15                	bnez	a0,800026c4 <usertrap+0xd0>
    p->trapframe->epc += 4;
    8000268a:	6cb8                	ld	a4,88(s1)
    8000268c:	6f1c                	ld	a5,24(a4)
    8000268e:	0791                	addi	a5,a5,4
    80002690:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002692:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002696:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000269a:	10079073          	csrw	sstatus,a5
    syscall();
    8000269e:	240000ef          	jal	800028de <syscall>
  if(killed(p))
    800026a2:	8526                	mv	a0,s1
    800026a4:	b0bff0ef          	jal	800021ae <killed>
    800026a8:	e139                	bnez	a0,800026ee <usertrap+0xfa>
  prepare_return();
    800026aa:	e05ff0ef          	jal	800024ae <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800026ae:	68a8                	ld	a0,80(s1)
    800026b0:	8131                	srli	a0,a0,0xc
    800026b2:	57fd                	li	a5,-1
    800026b4:	17fe                	slli	a5,a5,0x3f
    800026b6:	8d5d                	or	a0,a0,a5
}
    800026b8:	60e2                	ld	ra,24(sp)
    800026ba:	6442                	ld	s0,16(sp)
    800026bc:	64a2                	ld	s1,8(sp)
    800026be:	6902                	ld	s2,0(sp)
    800026c0:	6105                	addi	sp,sp,32
    800026c2:	8082                	ret
      kexit(-1);
    800026c4:	557d                	li	a0,-1
    800026c6:	9b9ff0ef          	jal	8000207e <kexit>
    800026ca:	b7c1                	j	8000268a <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r" (x) );
    800026cc:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    800026d0:	14202673          	csrr	a2,scause
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0) {
    800026d4:	164d                	addi	a2,a2,-13 # ff3 <_entry-0x7ffff00d>
    800026d6:	00163613          	seqz	a2,a2
    800026da:	68a8                	ld	a0,80(s1)
    800026dc:	efffe0ef          	jal	800015da <vmfault>
  } else if((r_scause() == 15 || r_scause() == 13) &&
    800026e0:	f169                	bnez	a0,800026a2 <usertrap+0xae>
    800026e2:	b7a5                	j	8000264a <usertrap+0x56>
  if(killed(p))
    800026e4:	8526                	mv	a0,s1
    800026e6:	ac9ff0ef          	jal	800021ae <killed>
    800026ea:	c511                	beqz	a0,800026f6 <usertrap+0x102>
    800026ec:	a011                	j	800026f0 <usertrap+0xfc>
    800026ee:	4901                	li	s2,0
    kexit(-1);
    800026f0:	557d                	li	a0,-1
    800026f2:	98dff0ef          	jal	8000207e <kexit>
  if(which_dev == 2)
    800026f6:	4789                	li	a5,2
    800026f8:	faf919e3          	bne	s2,a5,800026aa <usertrap+0xb6>
    yield();
    800026fc:	84bff0ef          	jal	80001f46 <yield>
    80002700:	b76d                	j	800026aa <usertrap+0xb6>

0000000080002702 <kerneltrap>:
{
    80002702:	7179                	addi	sp,sp,-48
    80002704:	f406                	sd	ra,40(sp)
    80002706:	f022                	sd	s0,32(sp)
    80002708:	ec26                	sd	s1,24(sp)
    8000270a:	e84a                	sd	s2,16(sp)
    8000270c:	e44e                	sd	s3,8(sp)
    8000270e:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002710:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002714:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002718:	142027f3          	csrr	a5,scause
    8000271c:	89be                	mv	s3,a5
  if((sstatus & SSTATUS_SPP) == 0)
    8000271e:	1004f793          	andi	a5,s1,256
    80002722:	c795                	beqz	a5,8000274e <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002724:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002728:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    8000272a:	eb85                	bnez	a5,8000275a <kerneltrap+0x58>
  if((which_dev = devintr()) == 0){
    8000272c:	e53ff0ef          	jal	8000257e <devintr>
    80002730:	c91d                	beqz	a0,80002766 <kerneltrap+0x64>
  if(which_dev == 2 && myproc() != 0)
    80002732:	4789                	li	a5,2
    80002734:	04f50a63          	beq	a0,a5,80002788 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002738:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000273c:	10049073          	csrw	sstatus,s1
}
    80002740:	70a2                	ld	ra,40(sp)
    80002742:	7402                	ld	s0,32(sp)
    80002744:	64e2                	ld	s1,24(sp)
    80002746:	6942                	ld	s2,16(sp)
    80002748:	69a2                	ld	s3,8(sp)
    8000274a:	6145                	addi	sp,sp,48
    8000274c:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    8000274e:	00005517          	auipc	a0,0x5
    80002752:	b9a50513          	addi	a0,a0,-1126 # 800072e8 <etext+0x2e8>
    80002756:	8d4fe0ef          	jal	8000082a <panic>
    panic("kerneltrap: interrupts enabled");
    8000275a:	00005517          	auipc	a0,0x5
    8000275e:	bb650513          	addi	a0,a0,-1098 # 80007310 <etext+0x310>
    80002762:	8c8fe0ef          	jal	8000082a <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002766:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000276a:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    8000276e:	85ce                	mv	a1,s3
    80002770:	00005517          	auipc	a0,0x5
    80002774:	bc050513          	addi	a0,a0,-1088 # 80007330 <etext+0x330>
    80002778:	d89fd0ef          	jal	80000500 <printf>
    panic("kerneltrap");
    8000277c:	00005517          	auipc	a0,0x5
    80002780:	bdc50513          	addi	a0,a0,-1060 # 80007358 <etext+0x358>
    80002784:	8a6fe0ef          	jal	8000082a <panic>
  if(which_dev == 2 && myproc() != 0)
    80002788:	9b0ff0ef          	jal	80001938 <myproc>
    8000278c:	d555                	beqz	a0,80002738 <kerneltrap+0x36>
    yield();
    8000278e:	fb8ff0ef          	jal	80001f46 <yield>
    80002792:	b75d                	j	80002738 <kerneltrap+0x36>

0000000080002794 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002794:	1101                	addi	sp,sp,-32
    80002796:	ec06                	sd	ra,24(sp)
    80002798:	e822                	sd	s0,16(sp)
    8000279a:	e426                	sd	s1,8(sp)
    8000279c:	1000                	addi	s0,sp,32
    8000279e:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800027a0:	998ff0ef          	jal	80001938 <myproc>
  switch (n) {
    800027a4:	4795                	li	a5,5
    800027a6:	0497e163          	bltu	a5,s1,800027e8 <argraw+0x54>
    800027aa:	048a                	slli	s1,s1,0x2
    800027ac:	00005717          	auipc	a4,0x5
    800027b0:	05470713          	addi	a4,a4,84 # 80007800 <states.0+0x30>
    800027b4:	94ba                	add	s1,s1,a4
    800027b6:	409c                	lw	a5,0(s1)
    800027b8:	97ba                	add	a5,a5,a4
    800027ba:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    800027bc:	6d3c                	ld	a5,88(a0)
    800027be:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    800027c0:	60e2                	ld	ra,24(sp)
    800027c2:	6442                	ld	s0,16(sp)
    800027c4:	64a2                	ld	s1,8(sp)
    800027c6:	6105                	addi	sp,sp,32
    800027c8:	8082                	ret
    return p->trapframe->a1;
    800027ca:	6d3c                	ld	a5,88(a0)
    800027cc:	7fa8                	ld	a0,120(a5)
    800027ce:	bfcd                	j	800027c0 <argraw+0x2c>
    return p->trapframe->a2;
    800027d0:	6d3c                	ld	a5,88(a0)
    800027d2:	63c8                	ld	a0,128(a5)
    800027d4:	b7f5                	j	800027c0 <argraw+0x2c>
    return p->trapframe->a3;
    800027d6:	6d3c                	ld	a5,88(a0)
    800027d8:	67c8                	ld	a0,136(a5)
    800027da:	b7dd                	j	800027c0 <argraw+0x2c>
    return p->trapframe->a4;
    800027dc:	6d3c                	ld	a5,88(a0)
    800027de:	6bc8                	ld	a0,144(a5)
    800027e0:	b7c5                	j	800027c0 <argraw+0x2c>
    return p->trapframe->a5;
    800027e2:	6d3c                	ld	a5,88(a0)
    800027e4:	6fc8                	ld	a0,152(a5)
    800027e6:	bfe9                	j	800027c0 <argraw+0x2c>
  panic("argraw");
    800027e8:	00005517          	auipc	a0,0x5
    800027ec:	b8050513          	addi	a0,a0,-1152 # 80007368 <etext+0x368>
    800027f0:	83afe0ef          	jal	8000082a <panic>

00000000800027f4 <fetchaddr>:
{
    800027f4:	1101                	addi	sp,sp,-32
    800027f6:	ec06                	sd	ra,24(sp)
    800027f8:	e822                	sd	s0,16(sp)
    800027fa:	e426                	sd	s1,8(sp)
    800027fc:	e04a                	sd	s2,0(sp)
    800027fe:	1000                	addi	s0,sp,32
    80002800:	84aa                	mv	s1,a0
    80002802:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002804:	934ff0ef          	jal	80001938 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002808:	653c                	ld	a5,72(a0)
    8000280a:	02f4f663          	bgeu	s1,a5,80002836 <fetchaddr+0x42>
    8000280e:	00848713          	addi	a4,s1,8
    80002812:	02e7e463          	bltu	a5,a4,8000283a <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002816:	46a1                	li	a3,8
    80002818:	8626                	mv	a2,s1
    8000281a:	85ca                	mv	a1,s2
    8000281c:	6928                	ld	a0,80(a0)
    8000281e:	efffe0ef          	jal	8000171c <copyin>
    80002822:	00a03533          	snez	a0,a0
    80002826:	40a0053b          	negw	a0,a0
}
    8000282a:	60e2                	ld	ra,24(sp)
    8000282c:	6442                	ld	s0,16(sp)
    8000282e:	64a2                	ld	s1,8(sp)
    80002830:	6902                	ld	s2,0(sp)
    80002832:	6105                	addi	sp,sp,32
    80002834:	8082                	ret
    return -1;
    80002836:	557d                	li	a0,-1
    80002838:	bfcd                	j	8000282a <fetchaddr+0x36>
    8000283a:	557d                	li	a0,-1
    8000283c:	b7fd                	j	8000282a <fetchaddr+0x36>

000000008000283e <fetchstr>:
{
    8000283e:	7179                	addi	sp,sp,-48
    80002840:	f406                	sd	ra,40(sp)
    80002842:	f022                	sd	s0,32(sp)
    80002844:	ec26                	sd	s1,24(sp)
    80002846:	e84a                	sd	s2,16(sp)
    80002848:	e44e                	sd	s3,8(sp)
    8000284a:	1800                	addi	s0,sp,48
    8000284c:	89aa                	mv	s3,a0
    8000284e:	84ae                	mv	s1,a1
    80002850:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002852:	8e6ff0ef          	jal	80001938 <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80002856:	86ca                	mv	a3,s2
    80002858:	864e                	mv	a2,s3
    8000285a:	85a6                	mv	a1,s1
    8000285c:	6928                	ld	a0,80(a0)
    8000285e:	ca5fe0ef          	jal	80001502 <copyinstr>
    80002862:	00054c63          	bltz	a0,8000287a <fetchstr+0x3c>
  return strlen(buf);
    80002866:	8526                	mv	a0,s1
    80002868:	e20fe0ef          	jal	80000e88 <strlen>
}
    8000286c:	70a2                	ld	ra,40(sp)
    8000286e:	7402                	ld	s0,32(sp)
    80002870:	64e2                	ld	s1,24(sp)
    80002872:	6942                	ld	s2,16(sp)
    80002874:	69a2                	ld	s3,8(sp)
    80002876:	6145                	addi	sp,sp,48
    80002878:	8082                	ret
    return -1;
    8000287a:	557d                	li	a0,-1
    8000287c:	bfc5                	j	8000286c <fetchstr+0x2e>

000000008000287e <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    8000287e:	1101                	addi	sp,sp,-32
    80002880:	ec06                	sd	ra,24(sp)
    80002882:	e822                	sd	s0,16(sp)
    80002884:	e426                	sd	s1,8(sp)
    80002886:	1000                	addi	s0,sp,32
    80002888:	84ae                	mv	s1,a1
  *ip = argraw(n);
    8000288a:	f0bff0ef          	jal	80002794 <argraw>
    8000288e:	c088                	sw	a0,0(s1)
}
    80002890:	60e2                	ld	ra,24(sp)
    80002892:	6442                	ld	s0,16(sp)
    80002894:	64a2                	ld	s1,8(sp)
    80002896:	6105                	addi	sp,sp,32
    80002898:	8082                	ret

000000008000289a <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    8000289a:	1101                	addi	sp,sp,-32
    8000289c:	ec06                	sd	ra,24(sp)
    8000289e:	e822                	sd	s0,16(sp)
    800028a0:	e426                	sd	s1,8(sp)
    800028a2:	1000                	addi	s0,sp,32
    800028a4:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800028a6:	eefff0ef          	jal	80002794 <argraw>
    800028aa:	e088                	sd	a0,0(s1)
}
    800028ac:	60e2                	ld	ra,24(sp)
    800028ae:	6442                	ld	s0,16(sp)
    800028b0:	64a2                	ld	s1,8(sp)
    800028b2:	6105                	addi	sp,sp,32
    800028b4:	8082                	ret

00000000800028b6 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    800028b6:	1101                	addi	sp,sp,-32
    800028b8:	ec06                	sd	ra,24(sp)
    800028ba:	e822                	sd	s0,16(sp)
    800028bc:	e426                	sd	s1,8(sp)
    800028be:	e04a                	sd	s2,0(sp)
    800028c0:	1000                	addi	s0,sp,32
    800028c2:	892e                	mv	s2,a1
    800028c4:	84b2                	mv	s1,a2
  *ip = argraw(n);
    800028c6:	ecfff0ef          	jal	80002794 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    800028ca:	8626                	mv	a2,s1
    800028cc:	85ca                	mv	a1,s2
    800028ce:	f71ff0ef          	jal	8000283e <fetchstr>
}
    800028d2:	60e2                	ld	ra,24(sp)
    800028d4:	6442                	ld	s0,16(sp)
    800028d6:	64a2                	ld	s1,8(sp)
    800028d8:	6902                	ld	s2,0(sp)
    800028da:	6105                	addi	sp,sp,32
    800028dc:	8082                	ret

00000000800028de <syscall>:
[SYS_lock_release] sys_lock_release,
};

void
syscall(void)
{
    800028de:	1101                	addi	sp,sp,-32
    800028e0:	ec06                	sd	ra,24(sp)
    800028e2:	e822                	sd	s0,16(sp)
    800028e4:	e426                	sd	s1,8(sp)
    800028e6:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    800028e8:	850ff0ef          	jal	80001938 <myproc>
    800028ec:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    800028ee:	6d3c                	ld	a5,88(a0)
    800028f0:	77dc                	ld	a5,168(a5)
    800028f2:	0007861b          	sext.w	a2,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    800028f6:	37fd                	addiw	a5,a5,-1
    800028f8:	476d                	li	a4,27
    800028fa:	02f76b63          	bltu	a4,a5,80002930 <syscall+0x52>
    800028fe:	e04a                	sd	s2,0(sp)
    80002900:	00361713          	slli	a4,a2,0x3
    80002904:	00005797          	auipc	a5,0x5
    80002908:	f1478793          	addi	a5,a5,-236 # 80007818 <syscalls>
    8000290c:	97ba                	add	a5,a5,a4
    8000290e:	0007b903          	ld	s2,0(a5)
    80002912:	00090e63          	beqz	s2,8000292e <syscall+0x50>
  asm volatile("csrr %0, cycle" : "=r" (x));
    80002916:	c00026f3          	rdcycle	a3
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    log_syscall(p->pid, p->name, num, r_cycle()); // Modifications by Z. Liu and Y. Wang, 2025
    8000291a:	15850593          	addi	a1,a0,344
    8000291e:	5908                	lw	a0,48(a0)
    80002920:	62a030ef          	jal	80005f4a <log_syscall>
    p->trapframe->a0 = syscalls[num]();
    80002924:	6ca4                	ld	s1,88(s1)
    80002926:	9902                	jalr	s2
    80002928:	f8a8                	sd	a0,112(s1)
    8000292a:	6902                	ld	s2,0(sp)
    8000292c:	a839                	j	8000294a <syscall+0x6c>
    8000292e:	6902                	ld	s2,0(sp)
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002930:	86b2                	mv	a3,a2
    80002932:	15848613          	addi	a2,s1,344
    80002936:	588c                	lw	a1,48(s1)
    80002938:	00005517          	auipc	a0,0x5
    8000293c:	a3850513          	addi	a0,a0,-1480 # 80007370 <etext+0x370>
    80002940:	bc1fd0ef          	jal	80000500 <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002944:	6cbc                	ld	a5,88(s1)
    80002946:	577d                	li	a4,-1
    80002948:	fbb8                	sd	a4,112(a5)
  }
}
    8000294a:	60e2                	ld	ra,24(sp)
    8000294c:	6442                	ld	s0,16(sp)
    8000294e:	64a2                	ld	s1,8(sp)
    80002950:	6105                	addi	sp,sp,32
    80002952:	8082                	ret

0000000080002954 <sys_exit>:
#include "vm.h"
#include "event_table.h"

uint64
sys_exit(void)
{
    80002954:	1101                	addi	sp,sp,-32
    80002956:	ec06                	sd	ra,24(sp)
    80002958:	e822                	sd	s0,16(sp)
    8000295a:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    8000295c:	fec40593          	addi	a1,s0,-20
    80002960:	4501                	li	a0,0
    80002962:	f1dff0ef          	jal	8000287e <argint>
  kexit(n);
    80002966:	fec42503          	lw	a0,-20(s0)
    8000296a:	f14ff0ef          	jal	8000207e <kexit>
  return 0;  // not reached
}
    8000296e:	4501                	li	a0,0
    80002970:	60e2                	ld	ra,24(sp)
    80002972:	6442                	ld	s0,16(sp)
    80002974:	6105                	addi	sp,sp,32
    80002976:	8082                	ret

0000000080002978 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002978:	1141                	addi	sp,sp,-16
    8000297a:	e406                	sd	ra,8(sp)
    8000297c:	e022                	sd	s0,0(sp)
    8000297e:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002980:	fb9fe0ef          	jal	80001938 <myproc>
}
    80002984:	5908                	lw	a0,48(a0)
    80002986:	60a2                	ld	ra,8(sp)
    80002988:	6402                	ld	s0,0(sp)
    8000298a:	0141                	addi	sp,sp,16
    8000298c:	8082                	ret

000000008000298e <sys_fork>:

uint64
sys_fork(void)
{
    8000298e:	1141                	addi	sp,sp,-16
    80002990:	e406                	sd	ra,8(sp)
    80002992:	e022                	sd	s0,0(sp)
    80002994:	0800                	addi	s0,sp,16
  return kfork();
    80002996:	b0aff0ef          	jal	80001ca0 <kfork>
}
    8000299a:	60a2                	ld	ra,8(sp)
    8000299c:	6402                	ld	s0,0(sp)
    8000299e:	0141                	addi	sp,sp,16
    800029a0:	8082                	ret

00000000800029a2 <sys_wait>:

uint64
sys_wait(void)
{
    800029a2:	1101                	addi	sp,sp,-32
    800029a4:	ec06                	sd	ra,24(sp)
    800029a6:	e822                	sd	s0,16(sp)
    800029a8:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    800029aa:	fe840593          	addi	a1,s0,-24
    800029ae:	4501                	li	a0,0
    800029b0:	eebff0ef          	jal	8000289a <argaddr>
  return kwait(p);
    800029b4:	fe843503          	ld	a0,-24(s0)
    800029b8:	821ff0ef          	jal	800021d8 <kwait>
}
    800029bc:	60e2                	ld	ra,24(sp)
    800029be:	6442                	ld	s0,16(sp)
    800029c0:	6105                	addi	sp,sp,32
    800029c2:	8082                	ret

00000000800029c4 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    800029c4:	7179                	addi	sp,sp,-48
    800029c6:	f406                	sd	ra,40(sp)
    800029c8:	f022                	sd	s0,32(sp)
    800029ca:	ec26                	sd	s1,24(sp)
    800029cc:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    800029ce:	fd840593          	addi	a1,s0,-40
    800029d2:	4501                	li	a0,0
    800029d4:	eabff0ef          	jal	8000287e <argint>
  argint(1, &t);
    800029d8:	fdc40593          	addi	a1,s0,-36
    800029dc:	4505                	li	a0,1
    800029de:	ea1ff0ef          	jal	8000287e <argint>
  addr = myproc()->sz;
    800029e2:	f57fe0ef          	jal	80001938 <myproc>
    800029e6:	6524                	ld	s1,72(a0)

  if(t == SBRK_EAGER || n < 0) {
    800029e8:	fdc42703          	lw	a4,-36(s0)
    800029ec:	4785                	li	a5,1
    800029ee:	02f70763          	beq	a4,a5,80002a1c <sys_sbrk+0x58>
    800029f2:	fd842783          	lw	a5,-40(s0)
    800029f6:	0207c363          	bltz	a5,80002a1c <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    800029fa:	97a6                	add	a5,a5,s1
      return -1;
    if(addr + n > TRAPFRAME)
    800029fc:	02000737          	lui	a4,0x2000
    80002a00:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002a02:	0736                	slli	a4,a4,0xd
    80002a04:	02f76a63          	bltu	a4,a5,80002a38 <sys_sbrk+0x74>
    80002a08:	0297e863          	bltu	a5,s1,80002a38 <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002a0c:	f2dfe0ef          	jal	80001938 <myproc>
    80002a10:	fd842703          	lw	a4,-40(s0)
    80002a14:	653c                	ld	a5,72(a0)
    80002a16:	97ba                	add	a5,a5,a4
    80002a18:	e53c                	sd	a5,72(a0)
    80002a1a:	a039                	j	80002a28 <sys_sbrk+0x64>
    if(growproc(n) < 0) {
    80002a1c:	fd842503          	lw	a0,-40(s0)
    80002a20:	a1eff0ef          	jal	80001c3e <growproc>
    80002a24:	00054863          	bltz	a0,80002a34 <sys_sbrk+0x70>
  }
  return addr;
}
    80002a28:	8526                	mv	a0,s1
    80002a2a:	70a2                	ld	ra,40(sp)
    80002a2c:	7402                	ld	s0,32(sp)
    80002a2e:	64e2                	ld	s1,24(sp)
    80002a30:	6145                	addi	sp,sp,48
    80002a32:	8082                	ret
      return -1;
    80002a34:	54fd                	li	s1,-1
    80002a36:	bfcd                	j	80002a28 <sys_sbrk+0x64>
      return -1;
    80002a38:	54fd                	li	s1,-1
    80002a3a:	b7fd                	j	80002a28 <sys_sbrk+0x64>

0000000080002a3c <sys_pause>:

uint64
sys_pause(void)
{
    80002a3c:	7139                	addi	sp,sp,-64
    80002a3e:	fc06                	sd	ra,56(sp)
    80002a40:	f822                	sd	s0,48(sp)
    80002a42:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002a44:	fcc40593          	addi	a1,s0,-52
    80002a48:	4501                	li	a0,0
    80002a4a:	e35ff0ef          	jal	8000287e <argint>
  if(n < 0)
    80002a4e:	fcc42783          	lw	a5,-52(s0)
    80002a52:	0607c863          	bltz	a5,80002ac2 <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    80002a56:	00013517          	auipc	a0,0x13
    80002a5a:	e2250513          	addi	a0,a0,-478 # 80015878 <tickslock>
    80002a5e:	9d0fe0ef          	jal	80000c2e <acquire>
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    80002a62:	fcc42783          	lw	a5,-52(s0)
    80002a66:	c3b9                	beqz	a5,80002aac <sys_pause+0x70>
    80002a68:	f426                	sd	s1,40(sp)
    80002a6a:	f04a                	sd	s2,32(sp)
    80002a6c:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002a6e:	00005997          	auipc	s3,0x5
    80002a72:	eca9a983          	lw	s3,-310(s3) # 80007938 <ticks>
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002a76:	00013917          	auipc	s2,0x13
    80002a7a:	e0290913          	addi	s2,s2,-510 # 80015878 <tickslock>
    80002a7e:	00005497          	auipc	s1,0x5
    80002a82:	eba48493          	addi	s1,s1,-326 # 80007938 <ticks>
    if(killed(myproc())){
    80002a86:	eb3fe0ef          	jal	80001938 <myproc>
    80002a8a:	f24ff0ef          	jal	800021ae <killed>
    80002a8e:	ed0d                	bnez	a0,80002ac8 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    80002a90:	85ca                	mv	a1,s2
    80002a92:	8526                	mv	a0,s1
    80002a94:	cdeff0ef          	jal	80001f72 <sleep>
  while(ticks - ticks0 < n){
    80002a98:	409c                	lw	a5,0(s1)
    80002a9a:	413787bb          	subw	a5,a5,s3
    80002a9e:	fcc42703          	lw	a4,-52(s0)
    80002aa2:	fee7e2e3          	bltu	a5,a4,80002a86 <sys_pause+0x4a>
    80002aa6:	74a2                	ld	s1,40(sp)
    80002aa8:	7902                	ld	s2,32(sp)
    80002aaa:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002aac:	00013517          	auipc	a0,0x13
    80002ab0:	dcc50513          	addi	a0,a0,-564 # 80015878 <tickslock>
    80002ab4:	a0efe0ef          	jal	80000cc2 <release>
  return 0;
    80002ab8:	4501                	li	a0,0
}
    80002aba:	70e2                	ld	ra,56(sp)
    80002abc:	7442                	ld	s0,48(sp)
    80002abe:	6121                	addi	sp,sp,64
    80002ac0:	8082                	ret
    n = 0;
    80002ac2:	fc042623          	sw	zero,-52(s0)
    80002ac6:	bf41                	j	80002a56 <sys_pause+0x1a>
      release(&tickslock);
    80002ac8:	00013517          	auipc	a0,0x13
    80002acc:	db050513          	addi	a0,a0,-592 # 80015878 <tickslock>
    80002ad0:	9f2fe0ef          	jal	80000cc2 <release>
      return -1;
    80002ad4:	557d                	li	a0,-1
    80002ad6:	74a2                	ld	s1,40(sp)
    80002ad8:	7902                	ld	s2,32(sp)
    80002ada:	69e2                	ld	s3,24(sp)
    80002adc:	bff9                	j	80002aba <sys_pause+0x7e>

0000000080002ade <sys_kill>:

uint64
sys_kill(void)
{
    80002ade:	1101                	addi	sp,sp,-32
    80002ae0:	ec06                	sd	ra,24(sp)
    80002ae2:	e822                	sd	s0,16(sp)
    80002ae4:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002ae6:	fec40593          	addi	a1,s0,-20
    80002aea:	4501                	li	a0,0
    80002aec:	d93ff0ef          	jal	8000287e <argint>
  return kkill(pid);
    80002af0:	fec42503          	lw	a0,-20(s0)
    80002af4:	e30ff0ef          	jal	80002124 <kkill>
}
    80002af8:	60e2                	ld	ra,24(sp)
    80002afa:	6442                	ld	s0,16(sp)
    80002afc:	6105                	addi	sp,sp,32
    80002afe:	8082                	ret

0000000080002b00 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002b00:	1101                	addi	sp,sp,-32
    80002b02:	ec06                	sd	ra,24(sp)
    80002b04:	e822                	sd	s0,16(sp)
    80002b06:	e426                	sd	s1,8(sp)
    80002b08:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002b0a:	00013517          	auipc	a0,0x13
    80002b0e:	d6e50513          	addi	a0,a0,-658 # 80015878 <tickslock>
    80002b12:	91cfe0ef          	jal	80000c2e <acquire>
  xticks = ticks;
    80002b16:	00005797          	auipc	a5,0x5
    80002b1a:	e227a783          	lw	a5,-478(a5) # 80007938 <ticks>
    80002b1e:	84be                	mv	s1,a5
  release(&tickslock);
    80002b20:	00013517          	auipc	a0,0x13
    80002b24:	d5850513          	addi	a0,a0,-680 # 80015878 <tickslock>
    80002b28:	99afe0ef          	jal	80000cc2 <release>
  return xticks;
}
    80002b2c:	02049513          	slli	a0,s1,0x20
    80002b30:	9101                	srli	a0,a0,0x20
    80002b32:	60e2                	ld	ra,24(sp)
    80002b34:	6442                	ld	s0,16(sp)
    80002b36:	64a2                	ld	s1,8(sp)
    80002b38:	6105                	addi	sp,sp,32
    80002b3a:	8082                	ret

0000000080002b3c <sys_pmuread>:
//   2 -> time counter (real-time clock from CPU)
// Returns the counter value as a 64-bit integer.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_pmuread(void)
{
    80002b3c:	1101                	addi	sp,sp,-32
    80002b3e:	ec06                	sd	ra,24(sp)
    80002b40:	e822                	sd	s0,16(sp)
    80002b42:	1000                	addi	s0,sp,32
    int counter_type;

    // Retrieve the first integer argument from user space
    argint(0, &counter_type);
    80002b44:	fec40593          	addi	a1,s0,-20
    80002b48:	4501                	li	a0,0
    80002b4a:	d35ff0ef          	jal	8000287e <argint>

    switch(counter_type) {
    80002b4e:	fec42783          	lw	a5,-20(s0)
    80002b52:	4705                	li	a4,1
    80002b54:	00e78d63          	beq	a5,a4,80002b6e <sys_pmuread+0x32>
    80002b58:	4709                	li	a4,2
    80002b5a:	00e78d63          	beq	a5,a4,80002b74 <sys_pmuread+0x38>
    80002b5e:	557d                	li	a0,-1
    80002b60:	e399                	bnez	a5,80002b66 <sys_pmuread+0x2a>
    80002b62:	c0002573          	rdcycle	a0
        case 0: return r_cycle();
        case 1: return r_instret();
        case 2: return r_time();
        default: return -1;
    }
}
    80002b66:	60e2                	ld	ra,24(sp)
    80002b68:	6442                	ld	s0,16(sp)
    80002b6a:	6105                	addi	sp,sp,32
    80002b6c:	8082                	ret
// Read instret counter
static inline uint64
r_instret(void)
{
  uint64 x;
  asm volatile("csrr %0, instret" : "=r" (x));
    80002b6e:	c0202573          	rdinstret	a0
        case 1: return r_instret();
    80002b72:	bfd5                	j	80002b66 <sys_pmuread+0x2a>
  asm volatile("csrr %0, time" : "=r" (x) );
    80002b74:	c0102573          	rdtime	a0
        case 2: return r_time();
    80002b78:	b7fd                	j	80002b66 <sys_pmuread+0x2a>

0000000080002b7a <sys_logset>:
//   1 -> enable logging (and clear previous logs)
// Returns 0 on success.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_logset(void)
{
    80002b7a:	1101                	addi	sp,sp,-32
    80002b7c:	ec06                	sd	ra,24(sp)
    80002b7e:	e822                	sd	s0,16(sp)
    80002b80:	1000                	addi	s0,sp,32
    int flag;
    argint(0, &flag);   // 0 = off, 1 = on
    80002b82:	fec40593          	addi	a1,s0,-20
    80002b86:	4501                	li	a0,0
    80002b88:	cf7ff0ef          	jal	8000287e <argint>

    if (flag) {
    80002b8c:	fec42783          	lw	a5,-20(s0)
    80002b90:	eb91                	bnez	a5,80002ba4 <sys_logset+0x2a>
        // Enable logging and clear the table
        event_table_enabled = 1;
        event_table_clear();
    } else {
        // Disable logging
        event_table_enabled = 0;
    80002b92:	00005797          	auipc	a5,0x5
    80002b96:	da07a723          	sw	zero,-594(a5) # 80007940 <event_table_enabled>
    }

    return 0;
}
    80002b9a:	4501                	li	a0,0
    80002b9c:	60e2                	ld	ra,24(sp)
    80002b9e:	6442                	ld	s0,16(sp)
    80002ba0:	6105                	addi	sp,sp,32
    80002ba2:	8082                	ret
        event_table_enabled = 1;
    80002ba4:	4785                	li	a5,1
    80002ba6:	00005717          	auipc	a4,0x5
    80002baa:	d8f72d23          	sw	a5,-614(a4) # 80007940 <event_table_enabled>
        event_table_clear();
    80002bae:	1f8030ef          	jal	80005da6 <event_table_clear>
    80002bb2:	b7e5                	j	80002b9a <sys_logset+0x20>

0000000080002bb4 <sys_logr>:
// along with pointers to integers to receive the counts.
// Returns 0 on success, -1 on failure.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_logr(void)
{
    80002bb4:	7159                	addi	sp,sp,-112
    80002bb6:	f486                	sd	ra,104(sp)
    80002bb8:	f0a2                	sd	s0,96(sp)
    80002bba:	eca6                	sd	s1,88(sp)
    80002bbc:	e8ca                	sd	s2,80(sp)
    80002bbe:	e4ce                	sd	s3,72(sp)
    80002bc0:	1880                	addi	s0,sp,112
    struct syscall_event *usys;

    int *nf_ptr, *nc_ptr, *ns_ptr;

    // User-space pointers for arrays and counts
    argaddr(0, (uint64*)&ufork);   // fork array
    80002bc2:	fc840593          	addi	a1,s0,-56
    80002bc6:	4501                	li	a0,0
    80002bc8:	cd3ff0ef          	jal	8000289a <argaddr>
    argaddr(1, (uint64*)&nf_ptr);  // pointer to fork count
    80002bcc:	fb040593          	addi	a1,s0,-80
    80002bd0:	4505                	li	a0,1
    80002bd2:	cc9ff0ef          	jal	8000289a <argaddr>

    argaddr(2, (uint64*)&uctx);    // context switch array
    80002bd6:	fc040593          	addi	a1,s0,-64
    80002bda:	4509                	li	a0,2
    80002bdc:	cbfff0ef          	jal	8000289a <argaddr>
    argaddr(3, (uint64*)&nc_ptr);  // pointer to context count
    80002be0:	fa840593          	addi	a1,s0,-88
    80002be4:	450d                	li	a0,3
    80002be6:	cb5ff0ef          	jal	8000289a <argaddr>

    argaddr(4, (uint64*)&usys);    // syscall array
    80002bea:	fb840593          	addi	a1,s0,-72
    80002bee:	4511                	li	a0,4
    80002bf0:	cabff0ef          	jal	8000289a <argaddr>
    argaddr(5, (uint64*)&ns_ptr);  // pointer to syscall count
    80002bf4:	fa040593          	addi	a1,s0,-96
    80002bf8:	4515                	li	a0,5
    80002bfa:	ca1ff0ef          	jal	8000289a <argaddr>

    int nf=0, nc=0, ns=0;
    80002bfe:	f8042e23          	sw	zero,-100(s0)
    80002c02:	f8042c23          	sw	zero,-104(s0)
    80002c06:	f8042a23          	sw	zero,-108(s0)

    acquire(&event_table.lock);
    80002c0a:	0001e517          	auipc	a0,0x1e
    80002c0e:	07e50513          	addi	a0,a0,126 # 80020c88 <event_table>
    80002c12:	81cfe0ef          	jal	80000c2e <acquire>

    nf = event_table.fork_count;
    80002c16:	01969797          	auipc	a5,0x1969
    80002c1a:	07278793          	addi	a5,a5,114 # 8196bc88 <event_table+0x194b000>
    80002c1e:	4f98                	lw	a4,24(a5)
    80002c20:	f8e42e23          	sw	a4,-100(s0)
    nc = event_table.ctx_count;
    80002c24:	4fd4                	lw	a3,28(a5)
    80002c26:	f8d42c23          	sw	a3,-104(s0)
    ns = event_table.syscall_count;
    80002c2a:	539c                	lw	a5,32(a5)
    80002c2c:	f8f42a23          	sw	a5,-108(s0)


    // Copy fork events
    for(int i=0; i<nf; i++){
    80002c30:	04e05063          	blez	a4,80002c70 <sys_logr+0xbc>
    80002c34:	e0d2                	sd	s4,64(sp)
    80002c36:	4481                	li	s1,0
    80002c38:	4901                	li	s2,0
        if(copyout(myproc()->pagetable, (uint64)&ufork[i],
                   (char*)&event_table.fork_entries[i],
    80002c3a:	0001ea17          	auipc	s4,0x1e
    80002c3e:	066a0a13          	addi	s4,s4,102 # 80020ca0 <event_table+0x18>
        if(copyout(myproc()->pagetable, (uint64)&ufork[i],
    80002c42:	03000993          	li	s3,48
    80002c46:	cf3fe0ef          	jal	80001938 <myproc>
    80002c4a:	86ce                	mv	a3,s3
    80002c4c:	009a0633          	add	a2,s4,s1
    80002c50:	fc843583          	ld	a1,-56(s0)
    80002c54:	95a6                	add	a1,a1,s1
    80002c56:	6928                	ld	a0,80(a0)
    80002c58:	a07fe0ef          	jal	8000165e <copyout>
    80002c5c:	0e054c63          	bltz	a0,80002d54 <sys_logr+0x1a0>
    for(int i=0; i<nf; i++){
    80002c60:	2905                	addiw	s2,s2,1
    80002c62:	03048493          	addi	s1,s1,48
    80002c66:	f9c42783          	lw	a5,-100(s0)
    80002c6a:	fcf94ee3          	blt	s2,a5,80002c46 <sys_logr+0x92>
    80002c6e:	6a06                	ld	s4,64(sp)
            return -1;
        }
    }

    // Copy context switch events
    for(int i=0; i<nc; i++){
    80002c70:	f9842783          	lw	a5,-104(s0)
    80002c74:	04f05063          	blez	a5,80002cb4 <sys_logr+0x100>
    80002c78:	00069917          	auipc	s2,0x69
    80002c7c:	02890913          	addi	s2,s2,40 # 8006bca0 <event_table+0x4b018>
    80002c80:	4481                	li	s1,0
        if(copyout(myproc()->pagetable, (uint64)&uctx[i],
    80002c82:	02000993          	li	s3,32
    80002c86:	cb3fe0ef          	jal	80001938 <myproc>
    80002c8a:	00549593          	slli	a1,s1,0x5
    80002c8e:	86ce                	mv	a3,s3
    80002c90:	864a                	mv	a2,s2
    80002c92:	fc043783          	ld	a5,-64(s0)
    80002c96:	95be                	add	a1,a1,a5
    80002c98:	6928                	ld	a0,80(a0)
    80002c9a:	9c5fe0ef          	jal	8000165e <copyout>
    80002c9e:	0c054a63          	bltz	a0,80002d72 <sys_logr+0x1be>
    for(int i=0; i<nc; i++){
    80002ca2:	0485                	addi	s1,s1,1
    80002ca4:	02090913          	addi	s2,s2,32
    80002ca8:	f9842703          	lw	a4,-104(s0)
    80002cac:	0004879b          	sext.w	a5,s1
    80002cb0:	fce7cbe3          	blt	a5,a4,80002c86 <sys_logr+0xd2>
        }
    }


    // Copy syscall events
    for(int i=0; i<ns; i++){
    80002cb4:	f9442783          	lw	a5,-108(s0)
    80002cb8:	04f05063          	blez	a5,80002cf8 <sys_logr+0x144>
    80002cbc:	00ce9917          	auipc	s2,0xce9
    80002cc0:	fe490913          	addi	s2,s2,-28 # 80cebca0 <event_table+0xccb018>
    80002cc4:	4481                	li	s1,0
        if(copyout(myproc()->pagetable, (uint64)&usys[i],
    80002cc6:	02000993          	li	s3,32
    80002cca:	c6ffe0ef          	jal	80001938 <myproc>
    80002cce:	00549593          	slli	a1,s1,0x5
    80002cd2:	86ce                	mv	a3,s3
    80002cd4:	864a                	mv	a2,s2
    80002cd6:	fb843783          	ld	a5,-72(s0)
    80002cda:	95be                	add	a1,a1,a5
    80002cdc:	6928                	ld	a0,80(a0)
    80002cde:	981fe0ef          	jal	8000165e <copyout>
    80002ce2:	0a054063          	bltz	a0,80002d82 <sys_logr+0x1ce>
    for(int i=0; i<ns; i++){
    80002ce6:	0485                	addi	s1,s1,1
    80002ce8:	02090913          	addi	s2,s2,32
    80002cec:	f9442703          	lw	a4,-108(s0)
    80002cf0:	0004879b          	sext.w	a5,s1
    80002cf4:	fce7cbe3          	blt	a5,a4,80002cca <sys_logr+0x116>
            release(&event_table.lock);
            return -1;
        }
    }

    release(&event_table.lock);
    80002cf8:	0001e517          	auipc	a0,0x1e
    80002cfc:	f9050513          	addi	a0,a0,-112 # 80020c88 <event_table>
    80002d00:	fc3fd0ef          	jal	80000cc2 <release>

    // Update user-space counters
    if(copyout(myproc()->pagetable, (uint64)nf_ptr, (char*)&nf, sizeof(int)) < 0) return -1;
    80002d04:	c35fe0ef          	jal	80001938 <myproc>
    80002d08:	4691                	li	a3,4
    80002d0a:	f9c40613          	addi	a2,s0,-100
    80002d0e:	fb043583          	ld	a1,-80(s0)
    80002d12:	6928                	ld	a0,80(a0)
    80002d14:	94bfe0ef          	jal	8000165e <copyout>
    80002d18:	87aa                	mv	a5,a0
    80002d1a:	557d                	li	a0,-1
    80002d1c:	0407c463          	bltz	a5,80002d64 <sys_logr+0x1b0>
    if(copyout(myproc()->pagetable, (uint64)nc_ptr, (char*)&nc, sizeof(int)) < 0) return -1;
    80002d20:	c19fe0ef          	jal	80001938 <myproc>
    80002d24:	4691                	li	a3,4
    80002d26:	f9840613          	addi	a2,s0,-104
    80002d2a:	fa843583          	ld	a1,-88(s0)
    80002d2e:	6928                	ld	a0,80(a0)
    80002d30:	92ffe0ef          	jal	8000165e <copyout>
    80002d34:	87aa                	mv	a5,a0
    80002d36:	557d                	li	a0,-1
    80002d38:	0207c663          	bltz	a5,80002d64 <sys_logr+0x1b0>
    if(copyout(myproc()->pagetable, (uint64)ns_ptr, (char*)&ns, sizeof(int)) < 0) return -1;
    80002d3c:	bfdfe0ef          	jal	80001938 <myproc>
    80002d40:	4691                	li	a3,4
    80002d42:	f9440613          	addi	a2,s0,-108
    80002d46:	fa043583          	ld	a1,-96(s0)
    80002d4a:	6928                	ld	a0,80(a0)
    80002d4c:	913fe0ef          	jal	8000165e <copyout>
    80002d50:	957d                	srai	a0,a0,0x3f
    80002d52:	a809                	j	80002d64 <sys_logr+0x1b0>
            release(&event_table.lock);
    80002d54:	0001e517          	auipc	a0,0x1e
    80002d58:	f3450513          	addi	a0,a0,-204 # 80020c88 <event_table>
    80002d5c:	f67fd0ef          	jal	80000cc2 <release>
            return -1;
    80002d60:	557d                	li	a0,-1
    80002d62:	6a06                	ld	s4,64(sp)

    return 0;
}
    80002d64:	70a6                	ld	ra,104(sp)
    80002d66:	7406                	ld	s0,96(sp)
    80002d68:	64e6                	ld	s1,88(sp)
    80002d6a:	6946                	ld	s2,80(sp)
    80002d6c:	69a6                	ld	s3,72(sp)
    80002d6e:	6165                	addi	sp,sp,112
    80002d70:	8082                	ret
            release(&event_table.lock);
    80002d72:	0001e517          	auipc	a0,0x1e
    80002d76:	f1650513          	addi	a0,a0,-234 # 80020c88 <event_table>
    80002d7a:	f49fd0ef          	jal	80000cc2 <release>
            return -1;
    80002d7e:	557d                	li	a0,-1
    80002d80:	b7d5                	j	80002d64 <sys_logr+0x1b0>
            release(&event_table.lock);
    80002d82:	0001e517          	auipc	a0,0x1e
    80002d86:	f0650513          	addi	a0,a0,-250 # 80020c88 <event_table>
    80002d8a:	f39fd0ef          	jal	80000cc2 <release>
            return -1;
    80002d8e:	557d                	li	a0,-1
    80002d90:	bfd1                	j	80002d64 <sys_logr+0x1b0>

0000000080002d92 <sys_yield>:

// Yield the CPU to another process.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_yield(void)
{
    80002d92:	1141                	addi	sp,sp,-16
    80002d94:	e406                	sd	ra,8(sp)
    80002d96:	e022                	sd	s0,0(sp)
    80002d98:	0800                	addi	s0,sp,16
    yield();  // kernel yield() already exists
    80002d9a:	9acff0ef          	jal	80001f46 <yield>
    return 0;
}
    80002d9e:	4501                	li	a0,0
    80002da0:	60a2                	ld	ra,8(sp)
    80002da2:	6402                	ld	s0,0(sp)
    80002da4:	0141                	addi	sp,sp,16
    80002da6:	8082                	ret

0000000080002da8 <sys_lock_init>:
// Initialize the user-level lock.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_lock_init(void)
{
  if(user_lock_initialized)
    80002da8:	00005797          	auipc	a5,0x5
    80002dac:	b947a783          	lw	a5,-1132(a5) # 8000793c <user_lock_initialized>
    80002db0:	c399                	beqz	a5,80002db6 <sys_lock_init+0xe>
    return 0;
  
  initsleeplock(&user_lock, "userlock");
  user_lock_initialized = 1;
  return 0;
}
    80002db2:	4501                	li	a0,0
    80002db4:	8082                	ret
{
    80002db6:	1141                	addi	sp,sp,-16
    80002db8:	e406                	sd	ra,8(sp)
    80002dba:	e022                	sd	s0,0(sp)
    80002dbc:	0800                	addi	s0,sp,16
  initsleeplock(&user_lock, "userlock");
    80002dbe:	00004597          	auipc	a1,0x4
    80002dc2:	5d258593          	addi	a1,a1,1490 # 80007390 <etext+0x390>
    80002dc6:	00013517          	auipc	a0,0x13
    80002dca:	aca50513          	addi	a0,a0,-1334 # 80015890 <user_lock>
    80002dce:	3f8010ef          	jal	800041c6 <initsleeplock>
  user_lock_initialized = 1;
    80002dd2:	4785                	li	a5,1
    80002dd4:	00005717          	auipc	a4,0x5
    80002dd8:	b6f72423          	sw	a5,-1176(a4) # 8000793c <user_lock_initialized>
}
    80002ddc:	4501                	li	a0,0
    80002dde:	60a2                	ld	ra,8(sp)
    80002de0:	6402                	ld	s0,0(sp)
    80002de2:	0141                	addi	sp,sp,16
    80002de4:	8082                	ret

0000000080002de6 <sys_lock_acquire>:
// Acquire the user-level lock.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_lock_acquire(void)
{
  if(!user_lock_initialized)
    80002de6:	00005797          	auipc	a5,0x5
    80002dea:	b567a783          	lw	a5,-1194(a5) # 8000793c <user_lock_initialized>
    return -1;
    80002dee:	557d                	li	a0,-1
  if(!user_lock_initialized)
    80002df0:	c385                	beqz	a5,80002e10 <sys_lock_acquire+0x2a>
{
    80002df2:	1141                	addi	sp,sp,-16
    80002df4:	e406                	sd	ra,8(sp)
    80002df6:	e022                	sd	s0,0(sp)
    80002df8:	0800                	addi	s0,sp,16
  
  acquiresleep(&user_lock);
    80002dfa:	00013517          	auipc	a0,0x13
    80002dfe:	a9650513          	addi	a0,a0,-1386 # 80015890 <user_lock>
    80002e02:	3fa010ef          	jal	800041fc <acquiresleep>
  return 0;
    80002e06:	4501                	li	a0,0
}
    80002e08:	60a2                	ld	ra,8(sp)
    80002e0a:	6402                	ld	s0,0(sp)
    80002e0c:	0141                	addi	sp,sp,16
    80002e0e:	8082                	ret
    80002e10:	8082                	ret

0000000080002e12 <sys_lock_release>:
// Release the user-level lock.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_lock_release(void)
{
  if(!user_lock_initialized)
    80002e12:	00005797          	auipc	a5,0x5
    80002e16:	b2a7a783          	lw	a5,-1238(a5) # 8000793c <user_lock_initialized>
    return -1;
    80002e1a:	557d                	li	a0,-1
  if(!user_lock_initialized)
    80002e1c:	c385                	beqz	a5,80002e3c <sys_lock_release+0x2a>
{
    80002e1e:	1141                	addi	sp,sp,-16
    80002e20:	e406                	sd	ra,8(sp)
    80002e22:	e022                	sd	s0,0(sp)
    80002e24:	0800                	addi	s0,sp,16
  
  releasesleep(&user_lock);
    80002e26:	00013517          	auipc	a0,0x13
    80002e2a:	a6a50513          	addi	a0,a0,-1430 # 80015890 <user_lock>
    80002e2e:	414010ef          	jal	80004242 <releasesleep>
  return 0;
    80002e32:	4501                	li	a0,0
}
    80002e34:	60a2                	ld	ra,8(sp)
    80002e36:	6402                	ld	s0,0(sp)
    80002e38:	0141                	addi	sp,sp,16
    80002e3a:	8082                	ret
    80002e3c:	8082                	ret

0000000080002e3e <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002e3e:	7179                	addi	sp,sp,-48
    80002e40:	f406                	sd	ra,40(sp)
    80002e42:	f022                	sd	s0,32(sp)
    80002e44:	ec26                	sd	s1,24(sp)
    80002e46:	e84a                	sd	s2,16(sp)
    80002e48:	e44e                	sd	s3,8(sp)
    80002e4a:	e052                	sd	s4,0(sp)
    80002e4c:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002e4e:	00004597          	auipc	a1,0x4
    80002e52:	55258593          	addi	a1,a1,1362 # 800073a0 <etext+0x3a0>
    80002e56:	00013517          	auipc	a0,0x13
    80002e5a:	a6a50513          	addi	a0,a0,-1430 # 800158c0 <bcache>
    80002e5e:	d47fd0ef          	jal	80000ba4 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002e62:	0001b797          	auipc	a5,0x1b
    80002e66:	a5e78793          	addi	a5,a5,-1442 # 8001d8c0 <bcache+0x8000>
    80002e6a:	0001b717          	auipc	a4,0x1b
    80002e6e:	cbe70713          	addi	a4,a4,-834 # 8001db28 <bcache+0x8268>
    80002e72:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002e76:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002e7a:	00013497          	auipc	s1,0x13
    80002e7e:	a5e48493          	addi	s1,s1,-1442 # 800158d8 <bcache+0x18>
    b->next = bcache.head.next;
    80002e82:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002e84:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002e86:	00004a17          	auipc	s4,0x4
    80002e8a:	522a0a13          	addi	s4,s4,1314 # 800073a8 <etext+0x3a8>
    b->next = bcache.head.next;
    80002e8e:	2b893783          	ld	a5,696(s2)
    80002e92:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002e94:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002e98:	85d2                	mv	a1,s4
    80002e9a:	01048513          	addi	a0,s1,16
    80002e9e:	328010ef          	jal	800041c6 <initsleeplock>
    bcache.head.next->prev = b;
    80002ea2:	2b893783          	ld	a5,696(s2)
    80002ea6:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002ea8:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002eac:	45848493          	addi	s1,s1,1112
    80002eb0:	fd349fe3          	bne	s1,s3,80002e8e <binit+0x50>
  }
}
    80002eb4:	70a2                	ld	ra,40(sp)
    80002eb6:	7402                	ld	s0,32(sp)
    80002eb8:	64e2                	ld	s1,24(sp)
    80002eba:	6942                	ld	s2,16(sp)
    80002ebc:	69a2                	ld	s3,8(sp)
    80002ebe:	6a02                	ld	s4,0(sp)
    80002ec0:	6145                	addi	sp,sp,48
    80002ec2:	8082                	ret

0000000080002ec4 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002ec4:	7179                	addi	sp,sp,-48
    80002ec6:	f406                	sd	ra,40(sp)
    80002ec8:	f022                	sd	s0,32(sp)
    80002eca:	ec26                	sd	s1,24(sp)
    80002ecc:	e84a                	sd	s2,16(sp)
    80002ece:	e44e                	sd	s3,8(sp)
    80002ed0:	1800                	addi	s0,sp,48
    80002ed2:	892a                	mv	s2,a0
    80002ed4:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002ed6:	00013517          	auipc	a0,0x13
    80002eda:	9ea50513          	addi	a0,a0,-1558 # 800158c0 <bcache>
    80002ede:	d51fd0ef          	jal	80000c2e <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002ee2:	0001b497          	auipc	s1,0x1b
    80002ee6:	c964b483          	ld	s1,-874(s1) # 8001db78 <bcache+0x82b8>
    80002eea:	0001b797          	auipc	a5,0x1b
    80002eee:	c3e78793          	addi	a5,a5,-962 # 8001db28 <bcache+0x8268>
    80002ef2:	02f48b63          	beq	s1,a5,80002f28 <bread+0x64>
    80002ef6:	873e                	mv	a4,a5
    80002ef8:	a021                	j	80002f00 <bread+0x3c>
    80002efa:	68a4                	ld	s1,80(s1)
    80002efc:	02e48663          	beq	s1,a4,80002f28 <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002f00:	449c                	lw	a5,8(s1)
    80002f02:	ff279ce3          	bne	a5,s2,80002efa <bread+0x36>
    80002f06:	44dc                	lw	a5,12(s1)
    80002f08:	ff3799e3          	bne	a5,s3,80002efa <bread+0x36>
      b->refcnt++;
    80002f0c:	40bc                	lw	a5,64(s1)
    80002f0e:	2785                	addiw	a5,a5,1
    80002f10:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002f12:	00013517          	auipc	a0,0x13
    80002f16:	9ae50513          	addi	a0,a0,-1618 # 800158c0 <bcache>
    80002f1a:	da9fd0ef          	jal	80000cc2 <release>
      acquiresleep(&b->lock);
    80002f1e:	01048513          	addi	a0,s1,16
    80002f22:	2da010ef          	jal	800041fc <acquiresleep>
      return b;
    80002f26:	a889                	j	80002f78 <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002f28:	0001b497          	auipc	s1,0x1b
    80002f2c:	c484b483          	ld	s1,-952(s1) # 8001db70 <bcache+0x82b0>
    80002f30:	0001b797          	auipc	a5,0x1b
    80002f34:	bf878793          	addi	a5,a5,-1032 # 8001db28 <bcache+0x8268>
    80002f38:	00f48863          	beq	s1,a5,80002f48 <bread+0x84>
    80002f3c:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002f3e:	40bc                	lw	a5,64(s1)
    80002f40:	cb91                	beqz	a5,80002f54 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002f42:	64a4                	ld	s1,72(s1)
    80002f44:	fee49de3          	bne	s1,a4,80002f3e <bread+0x7a>
  panic("bget: no buffers");
    80002f48:	00004517          	auipc	a0,0x4
    80002f4c:	46850513          	addi	a0,a0,1128 # 800073b0 <etext+0x3b0>
    80002f50:	8dbfd0ef          	jal	8000082a <panic>
      b->dev = dev;
    80002f54:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002f58:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002f5c:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002f60:	4785                	li	a5,1
    80002f62:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002f64:	00013517          	auipc	a0,0x13
    80002f68:	95c50513          	addi	a0,a0,-1700 # 800158c0 <bcache>
    80002f6c:	d57fd0ef          	jal	80000cc2 <release>
      acquiresleep(&b->lock);
    80002f70:	01048513          	addi	a0,s1,16
    80002f74:	288010ef          	jal	800041fc <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002f78:	409c                	lw	a5,0(s1)
    80002f7a:	cb89                	beqz	a5,80002f8c <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002f7c:	8526                	mv	a0,s1
    80002f7e:	70a2                	ld	ra,40(sp)
    80002f80:	7402                	ld	s0,32(sp)
    80002f82:	64e2                	ld	s1,24(sp)
    80002f84:	6942                	ld	s2,16(sp)
    80002f86:	69a2                	ld	s3,8(sp)
    80002f88:	6145                	addi	sp,sp,48
    80002f8a:	8082                	ret
    virtio_disk_rw(b, 0);
    80002f8c:	4581                	li	a1,0
    80002f8e:	8526                	mv	a0,s1
    80002f90:	321020ef          	jal	80005ab0 <virtio_disk_rw>
    b->valid = 1;
    80002f94:	4785                	li	a5,1
    80002f96:	c09c                	sw	a5,0(s1)
  return b;
    80002f98:	b7d5                	j	80002f7c <bread+0xb8>

0000000080002f9a <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002f9a:	1101                	addi	sp,sp,-32
    80002f9c:	ec06                	sd	ra,24(sp)
    80002f9e:	e822                	sd	s0,16(sp)
    80002fa0:	e426                	sd	s1,8(sp)
    80002fa2:	1000                	addi	s0,sp,32
    80002fa4:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002fa6:	0541                	addi	a0,a0,16
    80002fa8:	2d2010ef          	jal	8000427a <holdingsleep>
    80002fac:	c911                	beqz	a0,80002fc0 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002fae:	4585                	li	a1,1
    80002fb0:	8526                	mv	a0,s1
    80002fb2:	2ff020ef          	jal	80005ab0 <virtio_disk_rw>
}
    80002fb6:	60e2                	ld	ra,24(sp)
    80002fb8:	6442                	ld	s0,16(sp)
    80002fba:	64a2                	ld	s1,8(sp)
    80002fbc:	6105                	addi	sp,sp,32
    80002fbe:	8082                	ret
    panic("bwrite");
    80002fc0:	00004517          	auipc	a0,0x4
    80002fc4:	40850513          	addi	a0,a0,1032 # 800073c8 <etext+0x3c8>
    80002fc8:	863fd0ef          	jal	8000082a <panic>

0000000080002fcc <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002fcc:	1101                	addi	sp,sp,-32
    80002fce:	ec06                	sd	ra,24(sp)
    80002fd0:	e822                	sd	s0,16(sp)
    80002fd2:	e426                	sd	s1,8(sp)
    80002fd4:	e04a                	sd	s2,0(sp)
    80002fd6:	1000                	addi	s0,sp,32
    80002fd8:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002fda:	01050913          	addi	s2,a0,16
    80002fde:	854a                	mv	a0,s2
    80002fe0:	29a010ef          	jal	8000427a <holdingsleep>
    80002fe4:	c125                	beqz	a0,80003044 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80002fe6:	854a                	mv	a0,s2
    80002fe8:	25a010ef          	jal	80004242 <releasesleep>

  acquire(&bcache.lock);
    80002fec:	00013517          	auipc	a0,0x13
    80002ff0:	8d450513          	addi	a0,a0,-1836 # 800158c0 <bcache>
    80002ff4:	c3bfd0ef          	jal	80000c2e <acquire>
  b->refcnt--;
    80002ff8:	40bc                	lw	a5,64(s1)
    80002ffa:	37fd                	addiw	a5,a5,-1
    80002ffc:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002ffe:	e79d                	bnez	a5,8000302c <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80003000:	68b8                	ld	a4,80(s1)
    80003002:	64bc                	ld	a5,72(s1)
    80003004:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80003006:	68b8                	ld	a4,80(s1)
    80003008:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    8000300a:	0001b797          	auipc	a5,0x1b
    8000300e:	8b678793          	addi	a5,a5,-1866 # 8001d8c0 <bcache+0x8000>
    80003012:	2b87b703          	ld	a4,696(a5)
    80003016:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80003018:	0001b717          	auipc	a4,0x1b
    8000301c:	b1070713          	addi	a4,a4,-1264 # 8001db28 <bcache+0x8268>
    80003020:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003022:	2b87b703          	ld	a4,696(a5)
    80003026:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80003028:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    8000302c:	00013517          	auipc	a0,0x13
    80003030:	89450513          	addi	a0,a0,-1900 # 800158c0 <bcache>
    80003034:	c8ffd0ef          	jal	80000cc2 <release>
}
    80003038:	60e2                	ld	ra,24(sp)
    8000303a:	6442                	ld	s0,16(sp)
    8000303c:	64a2                	ld	s1,8(sp)
    8000303e:	6902                	ld	s2,0(sp)
    80003040:	6105                	addi	sp,sp,32
    80003042:	8082                	ret
    panic("brelse");
    80003044:	00004517          	auipc	a0,0x4
    80003048:	38c50513          	addi	a0,a0,908 # 800073d0 <etext+0x3d0>
    8000304c:	fdefd0ef          	jal	8000082a <panic>

0000000080003050 <bpin>:

void
bpin(struct buf *b) {
    80003050:	1101                	addi	sp,sp,-32
    80003052:	ec06                	sd	ra,24(sp)
    80003054:	e822                	sd	s0,16(sp)
    80003056:	e426                	sd	s1,8(sp)
    80003058:	1000                	addi	s0,sp,32
    8000305a:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000305c:	00013517          	auipc	a0,0x13
    80003060:	86450513          	addi	a0,a0,-1948 # 800158c0 <bcache>
    80003064:	bcbfd0ef          	jal	80000c2e <acquire>
  b->refcnt++;
    80003068:	40bc                	lw	a5,64(s1)
    8000306a:	2785                	addiw	a5,a5,1
    8000306c:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    8000306e:	00013517          	auipc	a0,0x13
    80003072:	85250513          	addi	a0,a0,-1966 # 800158c0 <bcache>
    80003076:	c4dfd0ef          	jal	80000cc2 <release>
}
    8000307a:	60e2                	ld	ra,24(sp)
    8000307c:	6442                	ld	s0,16(sp)
    8000307e:	64a2                	ld	s1,8(sp)
    80003080:	6105                	addi	sp,sp,32
    80003082:	8082                	ret

0000000080003084 <bunpin>:

void
bunpin(struct buf *b) {
    80003084:	1101                	addi	sp,sp,-32
    80003086:	ec06                	sd	ra,24(sp)
    80003088:	e822                	sd	s0,16(sp)
    8000308a:	e426                	sd	s1,8(sp)
    8000308c:	1000                	addi	s0,sp,32
    8000308e:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003090:	00013517          	auipc	a0,0x13
    80003094:	83050513          	addi	a0,a0,-2000 # 800158c0 <bcache>
    80003098:	b97fd0ef          	jal	80000c2e <acquire>
  b->refcnt--;
    8000309c:	40bc                	lw	a5,64(s1)
    8000309e:	37fd                	addiw	a5,a5,-1
    800030a0:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800030a2:	00013517          	auipc	a0,0x13
    800030a6:	81e50513          	addi	a0,a0,-2018 # 800158c0 <bcache>
    800030aa:	c19fd0ef          	jal	80000cc2 <release>
}
    800030ae:	60e2                	ld	ra,24(sp)
    800030b0:	6442                	ld	s0,16(sp)
    800030b2:	64a2                	ld	s1,8(sp)
    800030b4:	6105                	addi	sp,sp,32
    800030b6:	8082                	ret

00000000800030b8 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    800030b8:	1101                	addi	sp,sp,-32
    800030ba:	ec06                	sd	ra,24(sp)
    800030bc:	e822                	sd	s0,16(sp)
    800030be:	e426                	sd	s1,8(sp)
    800030c0:	e04a                	sd	s2,0(sp)
    800030c2:	1000                	addi	s0,sp,32
    800030c4:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    800030c6:	00d5d79b          	srliw	a5,a1,0xd
    800030ca:	0001b597          	auipc	a1,0x1b
    800030ce:	ed25a583          	lw	a1,-302(a1) # 8001df9c <sb+0x1c>
    800030d2:	9dbd                	addw	a1,a1,a5
    800030d4:	df1ff0ef          	jal	80002ec4 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800030d8:	0074f713          	andi	a4,s1,7
    800030dc:	4785                	li	a5,1
    800030de:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    800030e2:	14ce                	slli	s1,s1,0x33
  if((bp->data[bi/8] & m) == 0)
    800030e4:	90d9                	srli	s1,s1,0x36
    800030e6:	00950733          	add	a4,a0,s1
    800030ea:	05874703          	lbu	a4,88(a4)
    800030ee:	00e7f6b3          	and	a3,a5,a4
    800030f2:	c29d                	beqz	a3,80003118 <bfree+0x60>
    800030f4:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    800030f6:	94aa                	add	s1,s1,a0
    800030f8:	fff7c793          	not	a5,a5
    800030fc:	8f7d                	and	a4,a4,a5
    800030fe:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003102:	000010ef          	jal	80004102 <log_write>
  brelse(bp);
    80003106:	854a                	mv	a0,s2
    80003108:	ec5ff0ef          	jal	80002fcc <brelse>
}
    8000310c:	60e2                	ld	ra,24(sp)
    8000310e:	6442                	ld	s0,16(sp)
    80003110:	64a2                	ld	s1,8(sp)
    80003112:	6902                	ld	s2,0(sp)
    80003114:	6105                	addi	sp,sp,32
    80003116:	8082                	ret
    panic("freeing free block");
    80003118:	00004517          	auipc	a0,0x4
    8000311c:	2c050513          	addi	a0,a0,704 # 800073d8 <etext+0x3d8>
    80003120:	f0afd0ef          	jal	8000082a <panic>

0000000080003124 <balloc>:
{
    80003124:	715d                	addi	sp,sp,-80
    80003126:	e486                	sd	ra,72(sp)
    80003128:	e0a2                	sd	s0,64(sp)
    8000312a:	fc26                	sd	s1,56(sp)
    8000312c:	0880                	addi	s0,sp,80
  for(b = 0; b < sb.size; b += BPB){
    8000312e:	0001b797          	auipc	a5,0x1b
    80003132:	e567a783          	lw	a5,-426(a5) # 8001df84 <sb+0x4>
    80003136:	0e078263          	beqz	a5,8000321a <balloc+0xf6>
    8000313a:	f84a                	sd	s2,48(sp)
    8000313c:	f44e                	sd	s3,40(sp)
    8000313e:	f052                	sd	s4,32(sp)
    80003140:	ec56                	sd	s5,24(sp)
    80003142:	e85a                	sd	s6,16(sp)
    80003144:	e45e                	sd	s7,8(sp)
    80003146:	e062                	sd	s8,0(sp)
    80003148:	8baa                	mv	s7,a0
    8000314a:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    8000314c:	0001bb17          	auipc	s6,0x1b
    80003150:	e34b0b13          	addi	s6,s6,-460 # 8001df80 <sb>
      m = 1 << (bi % 8);
    80003154:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003156:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80003158:	6c09                	lui	s8,0x2
    8000315a:	a09d                	j	800031c0 <balloc+0x9c>
        bp->data[bi/8] |= m;  // Mark block in use.
    8000315c:	97ca                	add	a5,a5,s2
    8000315e:	8e55                	or	a2,a2,a3
    80003160:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80003164:	854a                	mv	a0,s2
    80003166:	79d000ef          	jal	80004102 <log_write>
        brelse(bp);
    8000316a:	854a                	mv	a0,s2
    8000316c:	e61ff0ef          	jal	80002fcc <brelse>
  bp = bread(dev, bno);
    80003170:	85a6                	mv	a1,s1
    80003172:	855e                	mv	a0,s7
    80003174:	d51ff0ef          	jal	80002ec4 <bread>
    80003178:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000317a:	40000613          	li	a2,1024
    8000317e:	4581                	li	a1,0
    80003180:	05850513          	addi	a0,a0,88
    80003184:	b7bfd0ef          	jal	80000cfe <memset>
  log_write(bp);
    80003188:	854a                	mv	a0,s2
    8000318a:	779000ef          	jal	80004102 <log_write>
  brelse(bp);
    8000318e:	854a                	mv	a0,s2
    80003190:	e3dff0ef          	jal	80002fcc <brelse>
}
    80003194:	7942                	ld	s2,48(sp)
    80003196:	79a2                	ld	s3,40(sp)
    80003198:	7a02                	ld	s4,32(sp)
    8000319a:	6ae2                	ld	s5,24(sp)
    8000319c:	6b42                	ld	s6,16(sp)
    8000319e:	6ba2                	ld	s7,8(sp)
    800031a0:	6c02                	ld	s8,0(sp)
}
    800031a2:	8526                	mv	a0,s1
    800031a4:	60a6                	ld	ra,72(sp)
    800031a6:	6406                	ld	s0,64(sp)
    800031a8:	74e2                	ld	s1,56(sp)
    800031aa:	6161                	addi	sp,sp,80
    800031ac:	8082                	ret
    brelse(bp);
    800031ae:	854a                	mv	a0,s2
    800031b0:	e1dff0ef          	jal	80002fcc <brelse>
  for(b = 0; b < sb.size; b += BPB){
    800031b4:	015c0abb          	addw	s5,s8,s5
    800031b8:	004b2783          	lw	a5,4(s6)
    800031bc:	04faf863          	bgeu	s5,a5,8000320c <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    800031c0:	40dad59b          	sraiw	a1,s5,0xd
    800031c4:	01cb2783          	lw	a5,28(s6)
    800031c8:	9dbd                	addw	a1,a1,a5
    800031ca:	855e                	mv	a0,s7
    800031cc:	cf9ff0ef          	jal	80002ec4 <bread>
    800031d0:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800031d2:	004b2503          	lw	a0,4(s6)
    800031d6:	84d6                	mv	s1,s5
    800031d8:	4701                	li	a4,0
    800031da:	fca4fae3          	bgeu	s1,a0,800031ae <balloc+0x8a>
      m = 1 << (bi % 8);
    800031de:	00777693          	andi	a3,a4,7
    800031e2:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    800031e6:	41f7579b          	sraiw	a5,a4,0x1f
    800031ea:	01d7d79b          	srliw	a5,a5,0x1d
    800031ee:	9fb9                	addw	a5,a5,a4
    800031f0:	4037d79b          	sraiw	a5,a5,0x3
    800031f4:	00f90633          	add	a2,s2,a5
    800031f8:	05864603          	lbu	a2,88(a2)
    800031fc:	00c6f5b3          	and	a1,a3,a2
    80003200:	ddb1                	beqz	a1,8000315c <balloc+0x38>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003202:	2705                	addiw	a4,a4,1
    80003204:	2485                	addiw	s1,s1,1
    80003206:	fd471ae3          	bne	a4,s4,800031da <balloc+0xb6>
    8000320a:	b755                	j	800031ae <balloc+0x8a>
    8000320c:	7942                	ld	s2,48(sp)
    8000320e:	79a2                	ld	s3,40(sp)
    80003210:	7a02                	ld	s4,32(sp)
    80003212:	6ae2                	ld	s5,24(sp)
    80003214:	6b42                	ld	s6,16(sp)
    80003216:	6ba2                	ld	s7,8(sp)
    80003218:	6c02                	ld	s8,0(sp)
  printf("balloc: out of blocks\n");
    8000321a:	00004517          	auipc	a0,0x4
    8000321e:	1d650513          	addi	a0,a0,470 # 800073f0 <etext+0x3f0>
    80003222:	adefd0ef          	jal	80000500 <printf>
  return 0;
    80003226:	4481                	li	s1,0
    80003228:	bfad                	j	800031a2 <balloc+0x7e>

000000008000322a <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    8000322a:	7179                	addi	sp,sp,-48
    8000322c:	f406                	sd	ra,40(sp)
    8000322e:	f022                	sd	s0,32(sp)
    80003230:	ec26                	sd	s1,24(sp)
    80003232:	e84a                	sd	s2,16(sp)
    80003234:	e44e                	sd	s3,8(sp)
    80003236:	1800                	addi	s0,sp,48
    80003238:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    8000323a:	47ad                	li	a5,11
    8000323c:	02b7e363          	bltu	a5,a1,80003262 <bmap+0x38>
    if((addr = ip->addrs[bn]) == 0){
    80003240:	02059793          	slli	a5,a1,0x20
    80003244:	01e7d593          	srli	a1,a5,0x1e
    80003248:	00b509b3          	add	s3,a0,a1
    8000324c:	0509a483          	lw	s1,80(s3)
    80003250:	e0b5                	bnez	s1,800032b4 <bmap+0x8a>
      addr = balloc(ip->dev);
    80003252:	4108                	lw	a0,0(a0)
    80003254:	ed1ff0ef          	jal	80003124 <balloc>
    80003258:	84aa                	mv	s1,a0
      if(addr == 0)
    8000325a:	cd29                	beqz	a0,800032b4 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    8000325c:	04a9a823          	sw	a0,80(s3)
    80003260:	a891                	j	800032b4 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003262:	ff45879b          	addiw	a5,a1,-12
    80003266:	873e                	mv	a4,a5
    80003268:	89be                	mv	s3,a5

  if(bn < NINDIRECT){
    8000326a:	0ff00793          	li	a5,255
    8000326e:	06e7e763          	bltu	a5,a4,800032dc <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80003272:	08052483          	lw	s1,128(a0)
    80003276:	e891                	bnez	s1,8000328a <bmap+0x60>
      addr = balloc(ip->dev);
    80003278:	4108                	lw	a0,0(a0)
    8000327a:	eabff0ef          	jal	80003124 <balloc>
    8000327e:	84aa                	mv	s1,a0
      if(addr == 0)
    80003280:	c915                	beqz	a0,800032b4 <bmap+0x8a>
    80003282:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003284:	08a92023          	sw	a0,128(s2)
    80003288:	a011                	j	8000328c <bmap+0x62>
    8000328a:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    8000328c:	85a6                	mv	a1,s1
    8000328e:	00092503          	lw	a0,0(s2)
    80003292:	c33ff0ef          	jal	80002ec4 <bread>
    80003296:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80003298:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    8000329c:	02099713          	slli	a4,s3,0x20
    800032a0:	01e75593          	srli	a1,a4,0x1e
    800032a4:	97ae                	add	a5,a5,a1
    800032a6:	89be                	mv	s3,a5
    800032a8:	4384                	lw	s1,0(a5)
    800032aa:	cc89                	beqz	s1,800032c4 <bmap+0x9a>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    800032ac:	8552                	mv	a0,s4
    800032ae:	d1fff0ef          	jal	80002fcc <brelse>
    return addr;
    800032b2:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    800032b4:	8526                	mv	a0,s1
    800032b6:	70a2                	ld	ra,40(sp)
    800032b8:	7402                	ld	s0,32(sp)
    800032ba:	64e2                	ld	s1,24(sp)
    800032bc:	6942                	ld	s2,16(sp)
    800032be:	69a2                	ld	s3,8(sp)
    800032c0:	6145                	addi	sp,sp,48
    800032c2:	8082                	ret
      addr = balloc(ip->dev);
    800032c4:	00092503          	lw	a0,0(s2)
    800032c8:	e5dff0ef          	jal	80003124 <balloc>
    800032cc:	84aa                	mv	s1,a0
      if(addr){
    800032ce:	dd79                	beqz	a0,800032ac <bmap+0x82>
        a[bn] = addr;
    800032d0:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    800032d4:	8552                	mv	a0,s4
    800032d6:	62d000ef          	jal	80004102 <log_write>
    800032da:	bfc9                	j	800032ac <bmap+0x82>
    800032dc:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    800032de:	00004517          	auipc	a0,0x4
    800032e2:	12a50513          	addi	a0,a0,298 # 80007408 <etext+0x408>
    800032e6:	d44fd0ef          	jal	8000082a <panic>

00000000800032ea <iget>:
{
    800032ea:	7179                	addi	sp,sp,-48
    800032ec:	f406                	sd	ra,40(sp)
    800032ee:	f022                	sd	s0,32(sp)
    800032f0:	ec26                	sd	s1,24(sp)
    800032f2:	e84a                	sd	s2,16(sp)
    800032f4:	e44e                	sd	s3,8(sp)
    800032f6:	e052                	sd	s4,0(sp)
    800032f8:	1800                	addi	s0,sp,48
    800032fa:	892a                	mv	s2,a0
    800032fc:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800032fe:	0001b517          	auipc	a0,0x1b
    80003302:	ca250513          	addi	a0,a0,-862 # 8001dfa0 <itable>
    80003306:	929fd0ef          	jal	80000c2e <acquire>
  empty = 0;
    8000330a:	4981                	li	s3,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    8000330c:	0001b497          	auipc	s1,0x1b
    80003310:	cac48493          	addi	s1,s1,-852 # 8001dfb8 <itable+0x18>
    80003314:	0001c697          	auipc	a3,0x1c
    80003318:	73468693          	addi	a3,a3,1844 # 8001fa48 <log>
    8000331c:	a809                	j	8000332e <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    8000331e:	e781                	bnez	a5,80003326 <iget+0x3c>
    80003320:	00099363          	bnez	s3,80003326 <iget+0x3c>
      empty = ip;
    80003324:	89a6                	mv	s3,s1
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003326:	08848493          	addi	s1,s1,136
    8000332a:	02d48563          	beq	s1,a3,80003354 <iget+0x6a>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    8000332e:	449c                	lw	a5,8(s1)
    80003330:	fef057e3          	blez	a5,8000331e <iget+0x34>
    80003334:	4098                	lw	a4,0(s1)
    80003336:	ff2718e3          	bne	a4,s2,80003326 <iget+0x3c>
    8000333a:	40d8                	lw	a4,4(s1)
    8000333c:	ff4715e3          	bne	a4,s4,80003326 <iget+0x3c>
      ip->ref++;
    80003340:	2785                	addiw	a5,a5,1
    80003342:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003344:	0001b517          	auipc	a0,0x1b
    80003348:	c5c50513          	addi	a0,a0,-932 # 8001dfa0 <itable>
    8000334c:	977fd0ef          	jal	80000cc2 <release>
      return ip;
    80003350:	89a6                	mv	s3,s1
    80003352:	a015                	j	80003376 <iget+0x8c>
  if(empty == 0)
    80003354:	02098a63          	beqz	s3,80003388 <iget+0x9e>
  ip->dev = dev;
    80003358:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    8000335c:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    80003360:	4785                	li	a5,1
    80003362:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    80003366:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    8000336a:	0001b517          	auipc	a0,0x1b
    8000336e:	c3650513          	addi	a0,a0,-970 # 8001dfa0 <itable>
    80003372:	951fd0ef          	jal	80000cc2 <release>
}
    80003376:	854e                	mv	a0,s3
    80003378:	70a2                	ld	ra,40(sp)
    8000337a:	7402                	ld	s0,32(sp)
    8000337c:	64e2                	ld	s1,24(sp)
    8000337e:	6942                	ld	s2,16(sp)
    80003380:	69a2                	ld	s3,8(sp)
    80003382:	6a02                	ld	s4,0(sp)
    80003384:	6145                	addi	sp,sp,48
    80003386:	8082                	ret
    panic("iget: no inodes");
    80003388:	00004517          	auipc	a0,0x4
    8000338c:	09850513          	addi	a0,a0,152 # 80007420 <etext+0x420>
    80003390:	c9afd0ef          	jal	8000082a <panic>

0000000080003394 <iinit>:
{
    80003394:	7179                	addi	sp,sp,-48
    80003396:	f406                	sd	ra,40(sp)
    80003398:	f022                	sd	s0,32(sp)
    8000339a:	ec26                	sd	s1,24(sp)
    8000339c:	e84a                	sd	s2,16(sp)
    8000339e:	e44e                	sd	s3,8(sp)
    800033a0:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800033a2:	00004597          	auipc	a1,0x4
    800033a6:	08e58593          	addi	a1,a1,142 # 80007430 <etext+0x430>
    800033aa:	0001b517          	auipc	a0,0x1b
    800033ae:	bf650513          	addi	a0,a0,-1034 # 8001dfa0 <itable>
    800033b2:	ff2fd0ef          	jal	80000ba4 <initlock>
  for(i = 0; i < NINODE; i++) {
    800033b6:	0001b497          	auipc	s1,0x1b
    800033ba:	c1248493          	addi	s1,s1,-1006 # 8001dfc8 <itable+0x28>
    800033be:	0001c997          	auipc	s3,0x1c
    800033c2:	69a98993          	addi	s3,s3,1690 # 8001fa58 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800033c6:	00004917          	auipc	s2,0x4
    800033ca:	07290913          	addi	s2,s2,114 # 80007438 <etext+0x438>
    800033ce:	85ca                	mv	a1,s2
    800033d0:	8526                	mv	a0,s1
    800033d2:	5f5000ef          	jal	800041c6 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    800033d6:	08848493          	addi	s1,s1,136
    800033da:	ff349ae3          	bne	s1,s3,800033ce <iinit+0x3a>
}
    800033de:	70a2                	ld	ra,40(sp)
    800033e0:	7402                	ld	s0,32(sp)
    800033e2:	64e2                	ld	s1,24(sp)
    800033e4:	6942                	ld	s2,16(sp)
    800033e6:	69a2                	ld	s3,8(sp)
    800033e8:	6145                	addi	sp,sp,48
    800033ea:	8082                	ret

00000000800033ec <ialloc>:
{
    800033ec:	7139                	addi	sp,sp,-64
    800033ee:	fc06                	sd	ra,56(sp)
    800033f0:	f822                	sd	s0,48(sp)
    800033f2:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    800033f4:	0001b717          	auipc	a4,0x1b
    800033f8:	b9872703          	lw	a4,-1128(a4) # 8001df8c <sb+0xc>
    800033fc:	4785                	li	a5,1
    800033fe:	06e7f063          	bgeu	a5,a4,8000345e <ialloc+0x72>
    80003402:	f426                	sd	s1,40(sp)
    80003404:	f04a                	sd	s2,32(sp)
    80003406:	ec4e                	sd	s3,24(sp)
    80003408:	e852                	sd	s4,16(sp)
    8000340a:	e456                	sd	s5,8(sp)
    8000340c:	e05a                	sd	s6,0(sp)
    8000340e:	8aaa                	mv	s5,a0
    80003410:	8b2e                	mv	s6,a1
    80003412:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    80003414:	0001ba17          	auipc	s4,0x1b
    80003418:	b6ca0a13          	addi	s4,s4,-1172 # 8001df80 <sb>
    8000341c:	00495593          	srli	a1,s2,0x4
    80003420:	018a2783          	lw	a5,24(s4)
    80003424:	9dbd                	addw	a1,a1,a5
    80003426:	8556                	mv	a0,s5
    80003428:	a9dff0ef          	jal	80002ec4 <bread>
    8000342c:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    8000342e:	05850993          	addi	s3,a0,88
    80003432:	00f97793          	andi	a5,s2,15
    80003436:	079a                	slli	a5,a5,0x6
    80003438:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    8000343a:	00099783          	lh	a5,0(s3)
    8000343e:	cb9d                	beqz	a5,80003474 <ialloc+0x88>
    brelse(bp);
    80003440:	b8dff0ef          	jal	80002fcc <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    80003444:	0905                	addi	s2,s2,1
    80003446:	00ca2703          	lw	a4,12(s4)
    8000344a:	0009079b          	sext.w	a5,s2
    8000344e:	fce7e7e3          	bltu	a5,a4,8000341c <ialloc+0x30>
    80003452:	74a2                	ld	s1,40(sp)
    80003454:	7902                	ld	s2,32(sp)
    80003456:	69e2                	ld	s3,24(sp)
    80003458:	6a42                	ld	s4,16(sp)
    8000345a:	6aa2                	ld	s5,8(sp)
    8000345c:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    8000345e:	00004517          	auipc	a0,0x4
    80003462:	fe250513          	addi	a0,a0,-30 # 80007440 <etext+0x440>
    80003466:	89afd0ef          	jal	80000500 <printf>
  return 0;
    8000346a:	4501                	li	a0,0
}
    8000346c:	70e2                	ld	ra,56(sp)
    8000346e:	7442                	ld	s0,48(sp)
    80003470:	6121                	addi	sp,sp,64
    80003472:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003474:	04000613          	li	a2,64
    80003478:	4581                	li	a1,0
    8000347a:	854e                	mv	a0,s3
    8000347c:	883fd0ef          	jal	80000cfe <memset>
      dip->type = type;
    80003480:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    80003484:	8526                	mv	a0,s1
    80003486:	47d000ef          	jal	80004102 <log_write>
      brelse(bp);
    8000348a:	8526                	mv	a0,s1
    8000348c:	b41ff0ef          	jal	80002fcc <brelse>
      return iget(dev, inum);
    80003490:	0009059b          	sext.w	a1,s2
    80003494:	8556                	mv	a0,s5
    80003496:	e55ff0ef          	jal	800032ea <iget>
    8000349a:	74a2                	ld	s1,40(sp)
    8000349c:	7902                	ld	s2,32(sp)
    8000349e:	69e2                	ld	s3,24(sp)
    800034a0:	6a42                	ld	s4,16(sp)
    800034a2:	6aa2                	ld	s5,8(sp)
    800034a4:	6b02                	ld	s6,0(sp)
    800034a6:	b7d9                	j	8000346c <ialloc+0x80>

00000000800034a8 <iupdate>:
{
    800034a8:	1101                	addi	sp,sp,-32
    800034aa:	ec06                	sd	ra,24(sp)
    800034ac:	e822                	sd	s0,16(sp)
    800034ae:	e426                	sd	s1,8(sp)
    800034b0:	e04a                	sd	s2,0(sp)
    800034b2:	1000                	addi	s0,sp,32
    800034b4:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800034b6:	415c                	lw	a5,4(a0)
    800034b8:	0047d79b          	srliw	a5,a5,0x4
    800034bc:	0001b597          	auipc	a1,0x1b
    800034c0:	adc5a583          	lw	a1,-1316(a1) # 8001df98 <sb+0x18>
    800034c4:	9dbd                	addw	a1,a1,a5
    800034c6:	4108                	lw	a0,0(a0)
    800034c8:	9fdff0ef          	jal	80002ec4 <bread>
    800034cc:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    800034ce:	05850793          	addi	a5,a0,88
    800034d2:	40d8                	lw	a4,4(s1)
    800034d4:	8b3d                	andi	a4,a4,15
    800034d6:	071a                	slli	a4,a4,0x6
    800034d8:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800034da:	04449703          	lh	a4,68(s1)
    800034de:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800034e2:	04649703          	lh	a4,70(s1)
    800034e6:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800034ea:	04849703          	lh	a4,72(s1)
    800034ee:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800034f2:	04a49703          	lh	a4,74(s1)
    800034f6:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800034fa:	44f8                	lw	a4,76(s1)
    800034fc:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800034fe:	03400613          	li	a2,52
    80003502:	05048593          	addi	a1,s1,80
    80003506:	00c78513          	addi	a0,a5,12
    8000350a:	855fd0ef          	jal	80000d5e <memmove>
  log_write(bp);
    8000350e:	854a                	mv	a0,s2
    80003510:	3f3000ef          	jal	80004102 <log_write>
  brelse(bp);
    80003514:	854a                	mv	a0,s2
    80003516:	ab7ff0ef          	jal	80002fcc <brelse>
}
    8000351a:	60e2                	ld	ra,24(sp)
    8000351c:	6442                	ld	s0,16(sp)
    8000351e:	64a2                	ld	s1,8(sp)
    80003520:	6902                	ld	s2,0(sp)
    80003522:	6105                	addi	sp,sp,32
    80003524:	8082                	ret

0000000080003526 <idup>:
{
    80003526:	1101                	addi	sp,sp,-32
    80003528:	ec06                	sd	ra,24(sp)
    8000352a:	e822                	sd	s0,16(sp)
    8000352c:	e426                	sd	s1,8(sp)
    8000352e:	1000                	addi	s0,sp,32
    80003530:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003532:	0001b517          	auipc	a0,0x1b
    80003536:	a6e50513          	addi	a0,a0,-1426 # 8001dfa0 <itable>
    8000353a:	ef4fd0ef          	jal	80000c2e <acquire>
  ip->ref++;
    8000353e:	449c                	lw	a5,8(s1)
    80003540:	2785                	addiw	a5,a5,1
    80003542:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003544:	0001b517          	auipc	a0,0x1b
    80003548:	a5c50513          	addi	a0,a0,-1444 # 8001dfa0 <itable>
    8000354c:	f76fd0ef          	jal	80000cc2 <release>
}
    80003550:	8526                	mv	a0,s1
    80003552:	60e2                	ld	ra,24(sp)
    80003554:	6442                	ld	s0,16(sp)
    80003556:	64a2                	ld	s1,8(sp)
    80003558:	6105                	addi	sp,sp,32
    8000355a:	8082                	ret

000000008000355c <ilock>:
{
    8000355c:	1101                	addi	sp,sp,-32
    8000355e:	ec06                	sd	ra,24(sp)
    80003560:	e822                	sd	s0,16(sp)
    80003562:	e426                	sd	s1,8(sp)
    80003564:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    80003566:	cd19                	beqz	a0,80003584 <ilock+0x28>
    80003568:	84aa                	mv	s1,a0
    8000356a:	451c                	lw	a5,8(a0)
    8000356c:	00f05c63          	blez	a5,80003584 <ilock+0x28>
  acquiresleep(&ip->lock);
    80003570:	0541                	addi	a0,a0,16
    80003572:	48b000ef          	jal	800041fc <acquiresleep>
  if(ip->valid == 0){
    80003576:	40bc                	lw	a5,64(s1)
    80003578:	cf89                	beqz	a5,80003592 <ilock+0x36>
}
    8000357a:	60e2                	ld	ra,24(sp)
    8000357c:	6442                	ld	s0,16(sp)
    8000357e:	64a2                	ld	s1,8(sp)
    80003580:	6105                	addi	sp,sp,32
    80003582:	8082                	ret
    80003584:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003586:	00004517          	auipc	a0,0x4
    8000358a:	ed250513          	addi	a0,a0,-302 # 80007458 <etext+0x458>
    8000358e:	a9cfd0ef          	jal	8000082a <panic>
    80003592:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003594:	40dc                	lw	a5,4(s1)
    80003596:	0047d79b          	srliw	a5,a5,0x4
    8000359a:	0001b597          	auipc	a1,0x1b
    8000359e:	9fe5a583          	lw	a1,-1538(a1) # 8001df98 <sb+0x18>
    800035a2:	9dbd                	addw	a1,a1,a5
    800035a4:	4088                	lw	a0,0(s1)
    800035a6:	91fff0ef          	jal	80002ec4 <bread>
    800035aa:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    800035ac:	05850593          	addi	a1,a0,88
    800035b0:	40dc                	lw	a5,4(s1)
    800035b2:	8bbd                	andi	a5,a5,15
    800035b4:	079a                	slli	a5,a5,0x6
    800035b6:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800035b8:	00059783          	lh	a5,0(a1)
    800035bc:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800035c0:	00259783          	lh	a5,2(a1)
    800035c4:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800035c8:	00459783          	lh	a5,4(a1)
    800035cc:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800035d0:	00659783          	lh	a5,6(a1)
    800035d4:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800035d8:	459c                	lw	a5,8(a1)
    800035da:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800035dc:	03400613          	li	a2,52
    800035e0:	05b1                	addi	a1,a1,12
    800035e2:	05048513          	addi	a0,s1,80
    800035e6:	f78fd0ef          	jal	80000d5e <memmove>
    brelse(bp);
    800035ea:	854a                	mv	a0,s2
    800035ec:	9e1ff0ef          	jal	80002fcc <brelse>
    ip->valid = 1;
    800035f0:	4785                	li	a5,1
    800035f2:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    800035f4:	04449783          	lh	a5,68(s1)
    800035f8:	c399                	beqz	a5,800035fe <ilock+0xa2>
    800035fa:	6902                	ld	s2,0(sp)
    800035fc:	bfbd                	j	8000357a <ilock+0x1e>
      panic("ilock: no type");
    800035fe:	00004517          	auipc	a0,0x4
    80003602:	e6250513          	addi	a0,a0,-414 # 80007460 <etext+0x460>
    80003606:	a24fd0ef          	jal	8000082a <panic>

000000008000360a <iunlock>:
{
    8000360a:	1101                	addi	sp,sp,-32
    8000360c:	ec06                	sd	ra,24(sp)
    8000360e:	e822                	sd	s0,16(sp)
    80003610:	e426                	sd	s1,8(sp)
    80003612:	e04a                	sd	s2,0(sp)
    80003614:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003616:	c505                	beqz	a0,8000363e <iunlock+0x34>
    80003618:	84aa                	mv	s1,a0
    8000361a:	01050913          	addi	s2,a0,16
    8000361e:	854a                	mv	a0,s2
    80003620:	45b000ef          	jal	8000427a <holdingsleep>
    80003624:	cd09                	beqz	a0,8000363e <iunlock+0x34>
    80003626:	449c                	lw	a5,8(s1)
    80003628:	00f05b63          	blez	a5,8000363e <iunlock+0x34>
  releasesleep(&ip->lock);
    8000362c:	854a                	mv	a0,s2
    8000362e:	415000ef          	jal	80004242 <releasesleep>
}
    80003632:	60e2                	ld	ra,24(sp)
    80003634:	6442                	ld	s0,16(sp)
    80003636:	64a2                	ld	s1,8(sp)
    80003638:	6902                	ld	s2,0(sp)
    8000363a:	6105                	addi	sp,sp,32
    8000363c:	8082                	ret
    panic("iunlock");
    8000363e:	00004517          	auipc	a0,0x4
    80003642:	e3250513          	addi	a0,a0,-462 # 80007470 <etext+0x470>
    80003646:	9e4fd0ef          	jal	8000082a <panic>

000000008000364a <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    8000364a:	7179                	addi	sp,sp,-48
    8000364c:	f406                	sd	ra,40(sp)
    8000364e:	f022                	sd	s0,32(sp)
    80003650:	ec26                	sd	s1,24(sp)
    80003652:	e84a                	sd	s2,16(sp)
    80003654:	e44e                	sd	s3,8(sp)
    80003656:	1800                	addi	s0,sp,48
    80003658:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    8000365a:	05050493          	addi	s1,a0,80
    8000365e:	08050913          	addi	s2,a0,128
    80003662:	a021                	j	8000366a <itrunc+0x20>
    80003664:	0491                	addi	s1,s1,4
    80003666:	01248b63          	beq	s1,s2,8000367c <itrunc+0x32>
    if(ip->addrs[i]){
    8000366a:	408c                	lw	a1,0(s1)
    8000366c:	dde5                	beqz	a1,80003664 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    8000366e:	0009a503          	lw	a0,0(s3)
    80003672:	a47ff0ef          	jal	800030b8 <bfree>
      ip->addrs[i] = 0;
    80003676:	0004a023          	sw	zero,0(s1)
    8000367a:	b7ed                	j	80003664 <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    8000367c:	0809a583          	lw	a1,128(s3)
    80003680:	ed89                	bnez	a1,8000369a <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003682:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003686:	854e                	mv	a0,s3
    80003688:	e21ff0ef          	jal	800034a8 <iupdate>
}
    8000368c:	70a2                	ld	ra,40(sp)
    8000368e:	7402                	ld	s0,32(sp)
    80003690:	64e2                	ld	s1,24(sp)
    80003692:	6942                	ld	s2,16(sp)
    80003694:	69a2                	ld	s3,8(sp)
    80003696:	6145                	addi	sp,sp,48
    80003698:	8082                	ret
    8000369a:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000369c:	0009a503          	lw	a0,0(s3)
    800036a0:	825ff0ef          	jal	80002ec4 <bread>
    800036a4:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    800036a6:	05850493          	addi	s1,a0,88
    800036aa:	45850913          	addi	s2,a0,1112
    800036ae:	a021                	j	800036b6 <itrunc+0x6c>
    800036b0:	0491                	addi	s1,s1,4
    800036b2:	01248963          	beq	s1,s2,800036c4 <itrunc+0x7a>
      if(a[j])
    800036b6:	408c                	lw	a1,0(s1)
    800036b8:	dde5                	beqz	a1,800036b0 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    800036ba:	0009a503          	lw	a0,0(s3)
    800036be:	9fbff0ef          	jal	800030b8 <bfree>
    800036c2:	b7fd                	j	800036b0 <itrunc+0x66>
    brelse(bp);
    800036c4:	8552                	mv	a0,s4
    800036c6:	907ff0ef          	jal	80002fcc <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    800036ca:	0809a583          	lw	a1,128(s3)
    800036ce:	0009a503          	lw	a0,0(s3)
    800036d2:	9e7ff0ef          	jal	800030b8 <bfree>
    ip->addrs[NDIRECT] = 0;
    800036d6:	0809a023          	sw	zero,128(s3)
    800036da:	6a02                	ld	s4,0(sp)
    800036dc:	b75d                	j	80003682 <itrunc+0x38>

00000000800036de <iput>:
{
    800036de:	1101                	addi	sp,sp,-32
    800036e0:	ec06                	sd	ra,24(sp)
    800036e2:	e822                	sd	s0,16(sp)
    800036e4:	e426                	sd	s1,8(sp)
    800036e6:	1000                	addi	s0,sp,32
    800036e8:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800036ea:	0001b517          	auipc	a0,0x1b
    800036ee:	8b650513          	addi	a0,a0,-1866 # 8001dfa0 <itable>
    800036f2:	d3cfd0ef          	jal	80000c2e <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800036f6:	4498                	lw	a4,8(s1)
    800036f8:	4785                	li	a5,1
    800036fa:	02f70063          	beq	a4,a5,8000371a <iput+0x3c>
  ip->ref--;
    800036fe:	449c                	lw	a5,8(s1)
    80003700:	37fd                	addiw	a5,a5,-1
    80003702:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003704:	0001b517          	auipc	a0,0x1b
    80003708:	89c50513          	addi	a0,a0,-1892 # 8001dfa0 <itable>
    8000370c:	db6fd0ef          	jal	80000cc2 <release>
}
    80003710:	60e2                	ld	ra,24(sp)
    80003712:	6442                	ld	s0,16(sp)
    80003714:	64a2                	ld	s1,8(sp)
    80003716:	6105                	addi	sp,sp,32
    80003718:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    8000371a:	40bc                	lw	a5,64(s1)
    8000371c:	d3ed                	beqz	a5,800036fe <iput+0x20>
    8000371e:	04a49783          	lh	a5,74(s1)
    80003722:	fff1                	bnez	a5,800036fe <iput+0x20>
    80003724:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    80003726:	01048793          	addi	a5,s1,16
    8000372a:	893e                	mv	s2,a5
    8000372c:	853e                	mv	a0,a5
    8000372e:	2cf000ef          	jal	800041fc <acquiresleep>
    release(&itable.lock);
    80003732:	0001b517          	auipc	a0,0x1b
    80003736:	86e50513          	addi	a0,a0,-1938 # 8001dfa0 <itable>
    8000373a:	d88fd0ef          	jal	80000cc2 <release>
    itrunc(ip);
    8000373e:	8526                	mv	a0,s1
    80003740:	f0bff0ef          	jal	8000364a <itrunc>
    ip->type = 0;
    80003744:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80003748:	8526                	mv	a0,s1
    8000374a:	d5fff0ef          	jal	800034a8 <iupdate>
    ip->valid = 0;
    8000374e:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003752:	854a                	mv	a0,s2
    80003754:	2ef000ef          	jal	80004242 <releasesleep>
    acquire(&itable.lock);
    80003758:	0001b517          	auipc	a0,0x1b
    8000375c:	84850513          	addi	a0,a0,-1976 # 8001dfa0 <itable>
    80003760:	ccefd0ef          	jal	80000c2e <acquire>
    80003764:	6902                	ld	s2,0(sp)
    80003766:	bf61                	j	800036fe <iput+0x20>

0000000080003768 <iunlockput>:
{
    80003768:	1101                	addi	sp,sp,-32
    8000376a:	ec06                	sd	ra,24(sp)
    8000376c:	e822                	sd	s0,16(sp)
    8000376e:	e426                	sd	s1,8(sp)
    80003770:	1000                	addi	s0,sp,32
    80003772:	84aa                	mv	s1,a0
  iunlock(ip);
    80003774:	e97ff0ef          	jal	8000360a <iunlock>
  iput(ip);
    80003778:	8526                	mv	a0,s1
    8000377a:	f65ff0ef          	jal	800036de <iput>
}
    8000377e:	60e2                	ld	ra,24(sp)
    80003780:	6442                	ld	s0,16(sp)
    80003782:	64a2                	ld	s1,8(sp)
    80003784:	6105                	addi	sp,sp,32
    80003786:	8082                	ret

0000000080003788 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003788:	0001b717          	auipc	a4,0x1b
    8000378c:	80472703          	lw	a4,-2044(a4) # 8001df8c <sb+0xc>
    80003790:	4785                	li	a5,1
    80003792:	0ae7fe63          	bgeu	a5,a4,8000384e <ireclaim+0xc6>
{
    80003796:	7139                	addi	sp,sp,-64
    80003798:	fc06                	sd	ra,56(sp)
    8000379a:	f822                	sd	s0,48(sp)
    8000379c:	f426                	sd	s1,40(sp)
    8000379e:	f04a                	sd	s2,32(sp)
    800037a0:	ec4e                	sd	s3,24(sp)
    800037a2:	e852                	sd	s4,16(sp)
    800037a4:	e456                	sd	s5,8(sp)
    800037a6:	e05a                	sd	s6,0(sp)
    800037a8:	0080                	addi	s0,sp,64
    800037aa:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800037ac:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800037ae:	0001aa17          	auipc	s4,0x1a
    800037b2:	7d2a0a13          	addi	s4,s4,2002 # 8001df80 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    800037b6:	00004b17          	auipc	s6,0x4
    800037ba:	cc2b0b13          	addi	s6,s6,-830 # 80007478 <etext+0x478>
    800037be:	a099                	j	80003804 <ireclaim+0x7c>
    800037c0:	85ce                	mv	a1,s3
    800037c2:	855a                	mv	a0,s6
    800037c4:	d3dfc0ef          	jal	80000500 <printf>
      ip = iget(dev, inum);
    800037c8:	85ce                	mv	a1,s3
    800037ca:	8556                	mv	a0,s5
    800037cc:	b1fff0ef          	jal	800032ea <iget>
    800037d0:	89aa                	mv	s3,a0
    brelse(bp);
    800037d2:	854a                	mv	a0,s2
    800037d4:	ff8ff0ef          	jal	80002fcc <brelse>
    if (ip) {
    800037d8:	00098f63          	beqz	s3,800037f6 <ireclaim+0x6e>
      begin_op();
    800037dc:	78c000ef          	jal	80003f68 <begin_op>
      ilock(ip);
    800037e0:	854e                	mv	a0,s3
    800037e2:	d7bff0ef          	jal	8000355c <ilock>
      iunlock(ip);
    800037e6:	854e                	mv	a0,s3
    800037e8:	e23ff0ef          	jal	8000360a <iunlock>
      iput(ip);
    800037ec:	854e                	mv	a0,s3
    800037ee:	ef1ff0ef          	jal	800036de <iput>
      end_op();
    800037f2:	7e6000ef          	jal	80003fd8 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800037f6:	0485                	addi	s1,s1,1
    800037f8:	00ca2703          	lw	a4,12(s4)
    800037fc:	0004879b          	sext.w	a5,s1
    80003800:	02e7fd63          	bgeu	a5,a4,8000383a <ireclaim+0xb2>
    80003804:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003808:	0044d593          	srli	a1,s1,0x4
    8000380c:	018a2783          	lw	a5,24(s4)
    80003810:	9dbd                	addw	a1,a1,a5
    80003812:	8556                	mv	a0,s5
    80003814:	eb0ff0ef          	jal	80002ec4 <bread>
    80003818:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    8000381a:	05850793          	addi	a5,a0,88
    8000381e:	00f9f713          	andi	a4,s3,15
    80003822:	071a                	slli	a4,a4,0x6
    80003824:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    80003826:	00079703          	lh	a4,0(a5)
    8000382a:	c701                	beqz	a4,80003832 <ireclaim+0xaa>
    8000382c:	00679783          	lh	a5,6(a5)
    80003830:	dbc1                	beqz	a5,800037c0 <ireclaim+0x38>
    brelse(bp);
    80003832:	854a                	mv	a0,s2
    80003834:	f98ff0ef          	jal	80002fcc <brelse>
    if (ip) {
    80003838:	bf7d                	j	800037f6 <ireclaim+0x6e>
}
    8000383a:	70e2                	ld	ra,56(sp)
    8000383c:	7442                	ld	s0,48(sp)
    8000383e:	74a2                	ld	s1,40(sp)
    80003840:	7902                	ld	s2,32(sp)
    80003842:	69e2                	ld	s3,24(sp)
    80003844:	6a42                	ld	s4,16(sp)
    80003846:	6aa2                	ld	s5,8(sp)
    80003848:	6b02                	ld	s6,0(sp)
    8000384a:	6121                	addi	sp,sp,64
    8000384c:	8082                	ret
    8000384e:	8082                	ret

0000000080003850 <fsinit>:
fsinit(int dev) {
    80003850:	1101                	addi	sp,sp,-32
    80003852:	ec06                	sd	ra,24(sp)
    80003854:	e822                	sd	s0,16(sp)
    80003856:	e426                	sd	s1,8(sp)
    80003858:	e04a                	sd	s2,0(sp)
    8000385a:	1000                	addi	s0,sp,32
    8000385c:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    8000385e:	4585                	li	a1,1
    80003860:	e64ff0ef          	jal	80002ec4 <bread>
    80003864:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003866:	02000613          	li	a2,32
    8000386a:	05850593          	addi	a1,a0,88
    8000386e:	0001a517          	auipc	a0,0x1a
    80003872:	71250513          	addi	a0,a0,1810 # 8001df80 <sb>
    80003876:	ce8fd0ef          	jal	80000d5e <memmove>
  brelse(bp);
    8000387a:	8526                	mv	a0,s1
    8000387c:	f50ff0ef          	jal	80002fcc <brelse>
  if(sb.magic != FSMAGIC)
    80003880:	0001a717          	auipc	a4,0x1a
    80003884:	70072703          	lw	a4,1792(a4) # 8001df80 <sb>
    80003888:	102037b7          	lui	a5,0x10203
    8000388c:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003890:	02f71263          	bne	a4,a5,800038b4 <fsinit+0x64>
  initlog(dev, &sb);
    80003894:	0001a597          	auipc	a1,0x1a
    80003898:	6ec58593          	addi	a1,a1,1772 # 8001df80 <sb>
    8000389c:	854a                	mv	a0,s2
    8000389e:	648000ef          	jal	80003ee6 <initlog>
  ireclaim(dev);
    800038a2:	854a                	mv	a0,s2
    800038a4:	ee5ff0ef          	jal	80003788 <ireclaim>
}
    800038a8:	60e2                	ld	ra,24(sp)
    800038aa:	6442                	ld	s0,16(sp)
    800038ac:	64a2                	ld	s1,8(sp)
    800038ae:	6902                	ld	s2,0(sp)
    800038b0:	6105                	addi	sp,sp,32
    800038b2:	8082                	ret
    panic("invalid file system");
    800038b4:	00004517          	auipc	a0,0x4
    800038b8:	be450513          	addi	a0,a0,-1052 # 80007498 <etext+0x498>
    800038bc:	f6ffc0ef          	jal	8000082a <panic>

00000000800038c0 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    800038c0:	1141                	addi	sp,sp,-16
    800038c2:	e406                	sd	ra,8(sp)
    800038c4:	e022                	sd	s0,0(sp)
    800038c6:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    800038c8:	411c                	lw	a5,0(a0)
    800038ca:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    800038cc:	415c                	lw	a5,4(a0)
    800038ce:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    800038d0:	04451783          	lh	a5,68(a0)
    800038d4:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    800038d8:	04a51783          	lh	a5,74(a0)
    800038dc:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    800038e0:	04c56783          	lwu	a5,76(a0)
    800038e4:	e99c                	sd	a5,16(a1)
}
    800038e6:	60a2                	ld	ra,8(sp)
    800038e8:	6402                	ld	s0,0(sp)
    800038ea:	0141                	addi	sp,sp,16
    800038ec:	8082                	ret

00000000800038ee <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    800038ee:	457c                	lw	a5,76(a0)
    800038f0:	0ed7e663          	bltu	a5,a3,800039dc <readi+0xee>
{
    800038f4:	7159                	addi	sp,sp,-112
    800038f6:	f486                	sd	ra,104(sp)
    800038f8:	f0a2                	sd	s0,96(sp)
    800038fa:	eca6                	sd	s1,88(sp)
    800038fc:	e0d2                	sd	s4,64(sp)
    800038fe:	fc56                	sd	s5,56(sp)
    80003900:	f85a                	sd	s6,48(sp)
    80003902:	f45e                	sd	s7,40(sp)
    80003904:	1880                	addi	s0,sp,112
    80003906:	8b2a                	mv	s6,a0
    80003908:	8bae                	mv	s7,a1
    8000390a:	8a32                	mv	s4,a2
    8000390c:	84b6                	mv	s1,a3
    8000390e:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80003910:	9f35                	addw	a4,a4,a3
    return 0;
    80003912:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003914:	0ad76b63          	bltu	a4,a3,800039ca <readi+0xdc>
    80003918:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    8000391a:	00e7f463          	bgeu	a5,a4,80003922 <readi+0x34>
    n = ip->size - off;
    8000391e:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003922:	080a8b63          	beqz	s5,800039b8 <readi+0xca>
    80003926:	e8ca                	sd	s2,80(sp)
    80003928:	f062                	sd	s8,32(sp)
    8000392a:	ec66                	sd	s9,24(sp)
    8000392c:	e86a                	sd	s10,16(sp)
    8000392e:	e46e                	sd	s11,8(sp)
    80003930:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003932:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003936:	5c7d                	li	s8,-1
    80003938:	a80d                	j	8000396a <readi+0x7c>
    8000393a:	020d1d93          	slli	s11,s10,0x20
    8000393e:	020ddd93          	srli	s11,s11,0x20
    80003942:	05890613          	addi	a2,s2,88
    80003946:	86ee                	mv	a3,s11
    80003948:	963e                	add	a2,a2,a5
    8000394a:	85d2                	mv	a1,s4
    8000394c:	855e                	mv	a0,s7
    8000394e:	97ffe0ef          	jal	800022cc <either_copyout>
    80003952:	05850363          	beq	a0,s8,80003998 <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003956:	854a                	mv	a0,s2
    80003958:	e74ff0ef          	jal	80002fcc <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    8000395c:	013d09bb          	addw	s3,s10,s3
    80003960:	009d04bb          	addw	s1,s10,s1
    80003964:	9a6e                	add	s4,s4,s11
    80003966:	0559f363          	bgeu	s3,s5,800039ac <readi+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    8000396a:	00a4d59b          	srliw	a1,s1,0xa
    8000396e:	855a                	mv	a0,s6
    80003970:	8bbff0ef          	jal	8000322a <bmap>
    80003974:	85aa                	mv	a1,a0
    if(addr == 0)
    80003976:	c139                	beqz	a0,800039bc <readi+0xce>
    bp = bread(ip->dev, addr);
    80003978:	000b2503          	lw	a0,0(s6)
    8000397c:	d48ff0ef          	jal	80002ec4 <bread>
    80003980:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003982:	3ff4f793          	andi	a5,s1,1023
    80003986:	40fc873b          	subw	a4,s9,a5
    8000398a:	413a86bb          	subw	a3,s5,s3
    8000398e:	8d3a                	mv	s10,a4
    80003990:	fae6f5e3          	bgeu	a3,a4,8000393a <readi+0x4c>
    80003994:	8d36                	mv	s10,a3
    80003996:	b755                	j	8000393a <readi+0x4c>
      brelse(bp);
    80003998:	854a                	mv	a0,s2
    8000399a:	e32ff0ef          	jal	80002fcc <brelse>
      tot = -1;
    8000399e:	59fd                	li	s3,-1
      break;
    800039a0:	6946                	ld	s2,80(sp)
    800039a2:	7c02                	ld	s8,32(sp)
    800039a4:	6ce2                	ld	s9,24(sp)
    800039a6:	6d42                	ld	s10,16(sp)
    800039a8:	6da2                	ld	s11,8(sp)
    800039aa:	a831                	j	800039c6 <readi+0xd8>
    800039ac:	6946                	ld	s2,80(sp)
    800039ae:	7c02                	ld	s8,32(sp)
    800039b0:	6ce2                	ld	s9,24(sp)
    800039b2:	6d42                	ld	s10,16(sp)
    800039b4:	6da2                	ld	s11,8(sp)
    800039b6:	a801                	j	800039c6 <readi+0xd8>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800039b8:	89d6                	mv	s3,s5
    800039ba:	a031                	j	800039c6 <readi+0xd8>
    800039bc:	6946                	ld	s2,80(sp)
    800039be:	7c02                	ld	s8,32(sp)
    800039c0:	6ce2                	ld	s9,24(sp)
    800039c2:	6d42                	ld	s10,16(sp)
    800039c4:	6da2                	ld	s11,8(sp)
  }
  return tot;
    800039c6:	854e                	mv	a0,s3
    800039c8:	69a6                	ld	s3,72(sp)
}
    800039ca:	70a6                	ld	ra,104(sp)
    800039cc:	7406                	ld	s0,96(sp)
    800039ce:	64e6                	ld	s1,88(sp)
    800039d0:	6a06                	ld	s4,64(sp)
    800039d2:	7ae2                	ld	s5,56(sp)
    800039d4:	7b42                	ld	s6,48(sp)
    800039d6:	7ba2                	ld	s7,40(sp)
    800039d8:	6165                	addi	sp,sp,112
    800039da:	8082                	ret
    return 0;
    800039dc:	4501                	li	a0,0
}
    800039de:	8082                	ret

00000000800039e0 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    800039e0:	457c                	lw	a5,76(a0)
    800039e2:	0ed7eb63          	bltu	a5,a3,80003ad8 <writei+0xf8>
{
    800039e6:	7159                	addi	sp,sp,-112
    800039e8:	f486                	sd	ra,104(sp)
    800039ea:	f0a2                	sd	s0,96(sp)
    800039ec:	e8ca                	sd	s2,80(sp)
    800039ee:	e0d2                	sd	s4,64(sp)
    800039f0:	fc56                	sd	s5,56(sp)
    800039f2:	f85a                	sd	s6,48(sp)
    800039f4:	f45e                	sd	s7,40(sp)
    800039f6:	1880                	addi	s0,sp,112
    800039f8:	8aaa                	mv	s5,a0
    800039fa:	8bae                	mv	s7,a1
    800039fc:	8a32                	mv	s4,a2
    800039fe:	8936                	mv	s2,a3
    80003a00:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003a02:	00e687bb          	addw	a5,a3,a4
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003a06:	00043737          	lui	a4,0x43
    80003a0a:	0cf76963          	bltu	a4,a5,80003adc <writei+0xfc>
    80003a0e:	0cd7e763          	bltu	a5,a3,80003adc <writei+0xfc>
    80003a12:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003a14:	0a0b0a63          	beqz	s6,80003ac8 <writei+0xe8>
    80003a18:	eca6                	sd	s1,88(sp)
    80003a1a:	f062                	sd	s8,32(sp)
    80003a1c:	ec66                	sd	s9,24(sp)
    80003a1e:	e86a                	sd	s10,16(sp)
    80003a20:	e46e                	sd	s11,8(sp)
    80003a22:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003a24:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003a28:	5c7d                	li	s8,-1
    80003a2a:	a825                	j	80003a62 <writei+0x82>
    80003a2c:	020d1d93          	slli	s11,s10,0x20
    80003a30:	020ddd93          	srli	s11,s11,0x20
    80003a34:	05848513          	addi	a0,s1,88
    80003a38:	86ee                	mv	a3,s11
    80003a3a:	8652                	mv	a2,s4
    80003a3c:	85de                	mv	a1,s7
    80003a3e:	953e                	add	a0,a0,a5
    80003a40:	8d7fe0ef          	jal	80002316 <either_copyin>
    80003a44:	05850663          	beq	a0,s8,80003a90 <writei+0xb0>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003a48:	8526                	mv	a0,s1
    80003a4a:	6b8000ef          	jal	80004102 <log_write>
    brelse(bp);
    80003a4e:	8526                	mv	a0,s1
    80003a50:	d7cff0ef          	jal	80002fcc <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003a54:	013d09bb          	addw	s3,s10,s3
    80003a58:	012d093b          	addw	s2,s10,s2
    80003a5c:	9a6e                	add	s4,s4,s11
    80003a5e:	0369fc63          	bgeu	s3,s6,80003a96 <writei+0xb6>
    uint addr = bmap(ip, off/BSIZE);
    80003a62:	00a9559b          	srliw	a1,s2,0xa
    80003a66:	8556                	mv	a0,s5
    80003a68:	fc2ff0ef          	jal	8000322a <bmap>
    80003a6c:	85aa                	mv	a1,a0
    if(addr == 0)
    80003a6e:	c505                	beqz	a0,80003a96 <writei+0xb6>
    bp = bread(ip->dev, addr);
    80003a70:	000aa503          	lw	a0,0(s5)
    80003a74:	c50ff0ef          	jal	80002ec4 <bread>
    80003a78:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003a7a:	3ff97793          	andi	a5,s2,1023
    80003a7e:	40fc873b          	subw	a4,s9,a5
    80003a82:	413b06bb          	subw	a3,s6,s3
    80003a86:	8d3a                	mv	s10,a4
    80003a88:	fae6f2e3          	bgeu	a3,a4,80003a2c <writei+0x4c>
    80003a8c:	8d36                	mv	s10,a3
    80003a8e:	bf79                	j	80003a2c <writei+0x4c>
      brelse(bp);
    80003a90:	8526                	mv	a0,s1
    80003a92:	d3aff0ef          	jal	80002fcc <brelse>
  }

  if(off > ip->size)
    80003a96:	04caa783          	lw	a5,76(s5)
    80003a9a:	0327f963          	bgeu	a5,s2,80003acc <writei+0xec>
    ip->size = off;
    80003a9e:	052aa623          	sw	s2,76(s5)
    80003aa2:	64e6                	ld	s1,88(sp)
    80003aa4:	7c02                	ld	s8,32(sp)
    80003aa6:	6ce2                	ld	s9,24(sp)
    80003aa8:	6d42                	ld	s10,16(sp)
    80003aaa:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003aac:	8556                	mv	a0,s5
    80003aae:	9fbff0ef          	jal	800034a8 <iupdate>

  return tot;
    80003ab2:	854e                	mv	a0,s3
    80003ab4:	69a6                	ld	s3,72(sp)
}
    80003ab6:	70a6                	ld	ra,104(sp)
    80003ab8:	7406                	ld	s0,96(sp)
    80003aba:	6946                	ld	s2,80(sp)
    80003abc:	6a06                	ld	s4,64(sp)
    80003abe:	7ae2                	ld	s5,56(sp)
    80003ac0:	7b42                	ld	s6,48(sp)
    80003ac2:	7ba2                	ld	s7,40(sp)
    80003ac4:	6165                	addi	sp,sp,112
    80003ac6:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003ac8:	89da                	mv	s3,s6
    80003aca:	b7cd                	j	80003aac <writei+0xcc>
    80003acc:	64e6                	ld	s1,88(sp)
    80003ace:	7c02                	ld	s8,32(sp)
    80003ad0:	6ce2                	ld	s9,24(sp)
    80003ad2:	6d42                	ld	s10,16(sp)
    80003ad4:	6da2                	ld	s11,8(sp)
    80003ad6:	bfd9                	j	80003aac <writei+0xcc>
    return -1;
    80003ad8:	557d                	li	a0,-1
}
    80003ada:	8082                	ret
    return -1;
    80003adc:	557d                	li	a0,-1
    80003ade:	bfe1                	j	80003ab6 <writei+0xd6>

0000000080003ae0 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003ae0:	1141                	addi	sp,sp,-16
    80003ae2:	e406                	sd	ra,8(sp)
    80003ae4:	e022                	sd	s0,0(sp)
    80003ae6:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003ae8:	4639                	li	a2,14
    80003aea:	ae8fd0ef          	jal	80000dd2 <strncmp>
}
    80003aee:	60a2                	ld	ra,8(sp)
    80003af0:	6402                	ld	s0,0(sp)
    80003af2:	0141                	addi	sp,sp,16
    80003af4:	8082                	ret

0000000080003af6 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003af6:	711d                	addi	sp,sp,-96
    80003af8:	ec86                	sd	ra,88(sp)
    80003afa:	e8a2                	sd	s0,80(sp)
    80003afc:	e4a6                	sd	s1,72(sp)
    80003afe:	e0ca                	sd	s2,64(sp)
    80003b00:	fc4e                	sd	s3,56(sp)
    80003b02:	f852                	sd	s4,48(sp)
    80003b04:	f456                	sd	s5,40(sp)
    80003b06:	f05a                	sd	s6,32(sp)
    80003b08:	ec5e                	sd	s7,24(sp)
    80003b0a:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003b0c:	04451703          	lh	a4,68(a0)
    80003b10:	4785                	li	a5,1
    80003b12:	00f71f63          	bne	a4,a5,80003b30 <dirlookup+0x3a>
    80003b16:	892a                	mv	s2,a0
    80003b18:	8aae                	mv	s5,a1
    80003b1a:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80003b1c:	457c                	lw	a5,76(a0)
    80003b1e:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003b20:	fa040a13          	addi	s4,s0,-96
    80003b24:	49c1                	li	s3,16
      panic("dirlookup read");
    if(de.inum == 0)
      continue;
    if(namecmp(name, de.name) == 0){
    80003b26:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003b2a:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003b2c:	e39d                	bnez	a5,80003b52 <dirlookup+0x5c>
    80003b2e:	a8b9                	j	80003b8c <dirlookup+0x96>
    panic("dirlookup not DIR");
    80003b30:	00004517          	auipc	a0,0x4
    80003b34:	98050513          	addi	a0,a0,-1664 # 800074b0 <etext+0x4b0>
    80003b38:	cf3fc0ef          	jal	8000082a <panic>
      panic("dirlookup read");
    80003b3c:	00004517          	auipc	a0,0x4
    80003b40:	98c50513          	addi	a0,a0,-1652 # 800074c8 <etext+0x4c8>
    80003b44:	ce7fc0ef          	jal	8000082a <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003b48:	24c1                	addiw	s1,s1,16
    80003b4a:	04c92783          	lw	a5,76(s2)
    80003b4e:	02f4fe63          	bgeu	s1,a5,80003b8a <dirlookup+0x94>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003b52:	874e                	mv	a4,s3
    80003b54:	86a6                	mv	a3,s1
    80003b56:	8652                	mv	a2,s4
    80003b58:	4581                	li	a1,0
    80003b5a:	854a                	mv	a0,s2
    80003b5c:	d93ff0ef          	jal	800038ee <readi>
    80003b60:	fd351ee3          	bne	a0,s3,80003b3c <dirlookup+0x46>
    if(de.inum == 0)
    80003b64:	fa045783          	lhu	a5,-96(s0)
    80003b68:	d3e5                	beqz	a5,80003b48 <dirlookup+0x52>
    if(namecmp(name, de.name) == 0){
    80003b6a:	85da                	mv	a1,s6
    80003b6c:	8556                	mv	a0,s5
    80003b6e:	f73ff0ef          	jal	80003ae0 <namecmp>
    80003b72:	f979                	bnez	a0,80003b48 <dirlookup+0x52>
      if(poff)
    80003b74:	000b8463          	beqz	s7,80003b7c <dirlookup+0x86>
        *poff = off;
    80003b78:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003b7c:	fa045583          	lhu	a1,-96(s0)
    80003b80:	00092503          	lw	a0,0(s2)
    80003b84:	f66ff0ef          	jal	800032ea <iget>
    80003b88:	a011                	j	80003b8c <dirlookup+0x96>
  return 0;
    80003b8a:	4501                	li	a0,0
}
    80003b8c:	60e6                	ld	ra,88(sp)
    80003b8e:	6446                	ld	s0,80(sp)
    80003b90:	64a6                	ld	s1,72(sp)
    80003b92:	6906                	ld	s2,64(sp)
    80003b94:	79e2                	ld	s3,56(sp)
    80003b96:	7a42                	ld	s4,48(sp)
    80003b98:	7aa2                	ld	s5,40(sp)
    80003b9a:	7b02                	ld	s6,32(sp)
    80003b9c:	6be2                	ld	s7,24(sp)
    80003b9e:	6125                	addi	sp,sp,96
    80003ba0:	8082                	ret

0000000080003ba2 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003ba2:	711d                	addi	sp,sp,-96
    80003ba4:	ec86                	sd	ra,88(sp)
    80003ba6:	e8a2                	sd	s0,80(sp)
    80003ba8:	e4a6                	sd	s1,72(sp)
    80003baa:	e0ca                	sd	s2,64(sp)
    80003bac:	fc4e                	sd	s3,56(sp)
    80003bae:	f852                	sd	s4,48(sp)
    80003bb0:	f456                	sd	s5,40(sp)
    80003bb2:	f05a                	sd	s6,32(sp)
    80003bb4:	ec5e                	sd	s7,24(sp)
    80003bb6:	e862                	sd	s8,16(sp)
    80003bb8:	e466                	sd	s9,8(sp)
    80003bba:	e06a                	sd	s10,0(sp)
    80003bbc:	1080                	addi	s0,sp,96
    80003bbe:	84aa                	mv	s1,a0
    80003bc0:	8b2e                	mv	s6,a1
    80003bc2:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003bc4:	00054703          	lbu	a4,0(a0)
    80003bc8:	02f00793          	li	a5,47
    80003bcc:	00f70f63          	beq	a4,a5,80003bea <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003bd0:	d69fd0ef          	jal	80001938 <myproc>
    80003bd4:	15053503          	ld	a0,336(a0)
    80003bd8:	94fff0ef          	jal	80003526 <idup>
    80003bdc:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003bde:	02f00993          	li	s3,47
  if(len >= DIRSIZ)
    80003be2:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003be4:	4cb9                	li	s9,14

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003be6:	4b85                	li	s7,1
    80003be8:	a879                	j	80003c86 <namex+0xe4>
    ip = iget(ROOTDEV, ROOTINO);
    80003bea:	4585                	li	a1,1
    80003bec:	852e                	mv	a0,a1
    80003bee:	efcff0ef          	jal	800032ea <iget>
    80003bf2:	8a2a                	mv	s4,a0
    80003bf4:	b7ed                	j	80003bde <namex+0x3c>
      iunlockput(ip);
    80003bf6:	8552                	mv	a0,s4
    80003bf8:	b71ff0ef          	jal	80003768 <iunlockput>
      return 0;
    80003bfc:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003bfe:	8552                	mv	a0,s4
    80003c00:	60e6                	ld	ra,88(sp)
    80003c02:	6446                	ld	s0,80(sp)
    80003c04:	64a6                	ld	s1,72(sp)
    80003c06:	6906                	ld	s2,64(sp)
    80003c08:	79e2                	ld	s3,56(sp)
    80003c0a:	7a42                	ld	s4,48(sp)
    80003c0c:	7aa2                	ld	s5,40(sp)
    80003c0e:	7b02                	ld	s6,32(sp)
    80003c10:	6be2                	ld	s7,24(sp)
    80003c12:	6c42                	ld	s8,16(sp)
    80003c14:	6ca2                	ld	s9,8(sp)
    80003c16:	6d02                	ld	s10,0(sp)
    80003c18:	6125                	addi	sp,sp,96
    80003c1a:	8082                	ret
      iunlock(ip);
    80003c1c:	8552                	mv	a0,s4
    80003c1e:	9edff0ef          	jal	8000360a <iunlock>
      return ip;
    80003c22:	bff1                	j	80003bfe <namex+0x5c>
      iunlockput(ip);
    80003c24:	8552                	mv	a0,s4
    80003c26:	b43ff0ef          	jal	80003768 <iunlockput>
      return 0;
    80003c2a:	8a4a                	mv	s4,s2
    80003c2c:	bfc9                	j	80003bfe <namex+0x5c>
  len = path - s;
    80003c2e:	40990633          	sub	a2,s2,s1
    80003c32:	00060d1b          	sext.w	s10,a2
  if(len >= DIRSIZ)
    80003c36:	09ac5463          	bge	s8,s10,80003cbe <namex+0x11c>
    memmove(name, s, DIRSIZ);
    80003c3a:	8666                	mv	a2,s9
    80003c3c:	85a6                	mv	a1,s1
    80003c3e:	8556                	mv	a0,s5
    80003c40:	91efd0ef          	jal	80000d5e <memmove>
    80003c44:	84ca                	mv	s1,s2
  while(*path == '/')
    80003c46:	0004c783          	lbu	a5,0(s1)
    80003c4a:	01379763          	bne	a5,s3,80003c58 <namex+0xb6>
    path++;
    80003c4e:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003c50:	0004c783          	lbu	a5,0(s1)
    80003c54:	ff378de3          	beq	a5,s3,80003c4e <namex+0xac>
    ilock(ip);
    80003c58:	8552                	mv	a0,s4
    80003c5a:	903ff0ef          	jal	8000355c <ilock>
    if(ip->type != T_DIR){
    80003c5e:	044a1783          	lh	a5,68(s4)
    80003c62:	f9779ae3          	bne	a5,s7,80003bf6 <namex+0x54>
    if(nameiparent && *path == '\0'){
    80003c66:	000b0563          	beqz	s6,80003c70 <namex+0xce>
    80003c6a:	0004c783          	lbu	a5,0(s1)
    80003c6e:	d7dd                	beqz	a5,80003c1c <namex+0x7a>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003c70:	4601                	li	a2,0
    80003c72:	85d6                	mv	a1,s5
    80003c74:	8552                	mv	a0,s4
    80003c76:	e81ff0ef          	jal	80003af6 <dirlookup>
    80003c7a:	892a                	mv	s2,a0
    80003c7c:	d545                	beqz	a0,80003c24 <namex+0x82>
    iunlockput(ip);
    80003c7e:	8552                	mv	a0,s4
    80003c80:	ae9ff0ef          	jal	80003768 <iunlockput>
    ip = next;
    80003c84:	8a4a                	mv	s4,s2
  while(*path == '/')
    80003c86:	0004c783          	lbu	a5,0(s1)
    80003c8a:	01379763          	bne	a5,s3,80003c98 <namex+0xf6>
    path++;
    80003c8e:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003c90:	0004c783          	lbu	a5,0(s1)
    80003c94:	ff378de3          	beq	a5,s3,80003c8e <namex+0xec>
  if(*path == 0)
    80003c98:	cf8d                	beqz	a5,80003cd2 <namex+0x130>
  while(*path != '/' && *path != 0)
    80003c9a:	0004c783          	lbu	a5,0(s1)
    80003c9e:	fd178713          	addi	a4,a5,-47
    80003ca2:	cb19                	beqz	a4,80003cb8 <namex+0x116>
    80003ca4:	cb91                	beqz	a5,80003cb8 <namex+0x116>
    80003ca6:	8926                	mv	s2,s1
    path++;
    80003ca8:	0905                	addi	s2,s2,1
  while(*path != '/' && *path != 0)
    80003caa:	00094783          	lbu	a5,0(s2)
    80003cae:	fd178713          	addi	a4,a5,-47
    80003cb2:	df35                	beqz	a4,80003c2e <namex+0x8c>
    80003cb4:	fbf5                	bnez	a5,80003ca8 <namex+0x106>
    80003cb6:	bfa5                	j	80003c2e <namex+0x8c>
    80003cb8:	8926                	mv	s2,s1
  len = path - s;
    80003cba:	4d01                	li	s10,0
    80003cbc:	4601                	li	a2,0
    memmove(name, s, len);
    80003cbe:	2601                	sext.w	a2,a2
    80003cc0:	85a6                	mv	a1,s1
    80003cc2:	8556                	mv	a0,s5
    80003cc4:	89afd0ef          	jal	80000d5e <memmove>
    name[len] = 0;
    80003cc8:	9d56                	add	s10,s10,s5
    80003cca:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7e693350>
    80003cce:	84ca                	mv	s1,s2
    80003cd0:	bf9d                	j	80003c46 <namex+0xa4>
  if(nameiparent){
    80003cd2:	f20b06e3          	beqz	s6,80003bfe <namex+0x5c>
    iput(ip);
    80003cd6:	8552                	mv	a0,s4
    80003cd8:	a07ff0ef          	jal	800036de <iput>
    return 0;
    80003cdc:	4a01                	li	s4,0
    80003cde:	b705                	j	80003bfe <namex+0x5c>

0000000080003ce0 <dirlink>:
{
    80003ce0:	715d                	addi	sp,sp,-80
    80003ce2:	e486                	sd	ra,72(sp)
    80003ce4:	e0a2                	sd	s0,64(sp)
    80003ce6:	f84a                	sd	s2,48(sp)
    80003ce8:	ec56                	sd	s5,24(sp)
    80003cea:	e85a                	sd	s6,16(sp)
    80003cec:	0880                	addi	s0,sp,80
    80003cee:	892a                	mv	s2,a0
    80003cf0:	8aae                	mv	s5,a1
    80003cf2:	8b32                	mv	s6,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003cf4:	4601                	li	a2,0
    80003cf6:	e01ff0ef          	jal	80003af6 <dirlookup>
    80003cfa:	ed1d                	bnez	a0,80003d38 <dirlink+0x58>
    80003cfc:	fc26                	sd	s1,56(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003cfe:	04c92483          	lw	s1,76(s2)
    80003d02:	c4b9                	beqz	s1,80003d50 <dirlink+0x70>
    80003d04:	f44e                	sd	s3,40(sp)
    80003d06:	f052                	sd	s4,32(sp)
    80003d08:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d0a:	fb040a13          	addi	s4,s0,-80
    80003d0e:	49c1                	li	s3,16
    80003d10:	874e                	mv	a4,s3
    80003d12:	86a6                	mv	a3,s1
    80003d14:	8652                	mv	a2,s4
    80003d16:	4581                	li	a1,0
    80003d18:	854a                	mv	a0,s2
    80003d1a:	bd5ff0ef          	jal	800038ee <readi>
    80003d1e:	03351163          	bne	a0,s3,80003d40 <dirlink+0x60>
    if(de.inum == 0)
    80003d22:	fb045783          	lhu	a5,-80(s0)
    80003d26:	c39d                	beqz	a5,80003d4c <dirlink+0x6c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003d28:	24c1                	addiw	s1,s1,16
    80003d2a:	04c92783          	lw	a5,76(s2)
    80003d2e:	fef4e1e3          	bltu	s1,a5,80003d10 <dirlink+0x30>
    80003d32:	79a2                	ld	s3,40(sp)
    80003d34:	7a02                	ld	s4,32(sp)
    80003d36:	a829                	j	80003d50 <dirlink+0x70>
    iput(ip);
    80003d38:	9a7ff0ef          	jal	800036de <iput>
    return -1;
    80003d3c:	557d                	li	a0,-1
    80003d3e:	a83d                	j	80003d7c <dirlink+0x9c>
      panic("dirlink read");
    80003d40:	00003517          	auipc	a0,0x3
    80003d44:	79850513          	addi	a0,a0,1944 # 800074d8 <etext+0x4d8>
    80003d48:	ae3fc0ef          	jal	8000082a <panic>
    80003d4c:	79a2                	ld	s3,40(sp)
    80003d4e:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003d50:	4639                	li	a2,14
    80003d52:	85d6                	mv	a1,s5
    80003d54:	fb240513          	addi	a0,s0,-78
    80003d58:	8b4fd0ef          	jal	80000e0c <strncpy>
  de.inum = inum;
    80003d5c:	fb641823          	sh	s6,-80(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d60:	4741                	li	a4,16
    80003d62:	86a6                	mv	a3,s1
    80003d64:	fb040613          	addi	a2,s0,-80
    80003d68:	4581                	li	a1,0
    80003d6a:	854a                	mv	a0,s2
    80003d6c:	c75ff0ef          	jal	800039e0 <writei>
    80003d70:	1541                	addi	a0,a0,-16
    80003d72:	00a03533          	snez	a0,a0
    80003d76:	40a0053b          	negw	a0,a0
    80003d7a:	74e2                	ld	s1,56(sp)
}
    80003d7c:	60a6                	ld	ra,72(sp)
    80003d7e:	6406                	ld	s0,64(sp)
    80003d80:	7942                	ld	s2,48(sp)
    80003d82:	6ae2                	ld	s5,24(sp)
    80003d84:	6b42                	ld	s6,16(sp)
    80003d86:	6161                	addi	sp,sp,80
    80003d88:	8082                	ret

0000000080003d8a <namei>:

struct inode*
namei(char *path)
{
    80003d8a:	1101                	addi	sp,sp,-32
    80003d8c:	ec06                	sd	ra,24(sp)
    80003d8e:	e822                	sd	s0,16(sp)
    80003d90:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003d92:	fe040613          	addi	a2,s0,-32
    80003d96:	4581                	li	a1,0
    80003d98:	e0bff0ef          	jal	80003ba2 <namex>
}
    80003d9c:	60e2                	ld	ra,24(sp)
    80003d9e:	6442                	ld	s0,16(sp)
    80003da0:	6105                	addi	sp,sp,32
    80003da2:	8082                	ret

0000000080003da4 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003da4:	1141                	addi	sp,sp,-16
    80003da6:	e406                	sd	ra,8(sp)
    80003da8:	e022                	sd	s0,0(sp)
    80003daa:	0800                	addi	s0,sp,16
    80003dac:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003dae:	4585                	li	a1,1
    80003db0:	df3ff0ef          	jal	80003ba2 <namex>
}
    80003db4:	60a2                	ld	ra,8(sp)
    80003db6:	6402                	ld	s0,0(sp)
    80003db8:	0141                	addi	sp,sp,16
    80003dba:	8082                	ret

0000000080003dbc <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003dbc:	1101                	addi	sp,sp,-32
    80003dbe:	ec06                	sd	ra,24(sp)
    80003dc0:	e822                	sd	s0,16(sp)
    80003dc2:	e426                	sd	s1,8(sp)
    80003dc4:	e04a                	sd	s2,0(sp)
    80003dc6:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003dc8:	0001c917          	auipc	s2,0x1c
    80003dcc:	c8090913          	addi	s2,s2,-896 # 8001fa48 <log>
    80003dd0:	01892583          	lw	a1,24(s2)
    80003dd4:	02492503          	lw	a0,36(s2)
    80003dd8:	8ecff0ef          	jal	80002ec4 <bread>
    80003ddc:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003dde:	02892603          	lw	a2,40(s2)
    80003de2:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003de4:	00c05f63          	blez	a2,80003e02 <write_head+0x46>
    80003de8:	0001c717          	auipc	a4,0x1c
    80003dec:	c8c70713          	addi	a4,a4,-884 # 8001fa74 <log+0x2c>
    80003df0:	87aa                	mv	a5,a0
    80003df2:	060a                	slli	a2,a2,0x2
    80003df4:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003df6:	4314                	lw	a3,0(a4)
    80003df8:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003dfa:	0711                	addi	a4,a4,4
    80003dfc:	0791                	addi	a5,a5,4
    80003dfe:	fec79ce3          	bne	a5,a2,80003df6 <write_head+0x3a>
  }
  bwrite(buf);
    80003e02:	8526                	mv	a0,s1
    80003e04:	996ff0ef          	jal	80002f9a <bwrite>
  brelse(buf);
    80003e08:	8526                	mv	a0,s1
    80003e0a:	9c2ff0ef          	jal	80002fcc <brelse>
}
    80003e0e:	60e2                	ld	ra,24(sp)
    80003e10:	6442                	ld	s0,16(sp)
    80003e12:	64a2                	ld	s1,8(sp)
    80003e14:	6902                	ld	s2,0(sp)
    80003e16:	6105                	addi	sp,sp,32
    80003e18:	8082                	ret

0000000080003e1a <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e1a:	0001c797          	auipc	a5,0x1c
    80003e1e:	c567a783          	lw	a5,-938(a5) # 8001fa70 <log+0x28>
    80003e22:	0cf05163          	blez	a5,80003ee4 <install_trans+0xca>
{
    80003e26:	715d                	addi	sp,sp,-80
    80003e28:	e486                	sd	ra,72(sp)
    80003e2a:	e0a2                	sd	s0,64(sp)
    80003e2c:	fc26                	sd	s1,56(sp)
    80003e2e:	f84a                	sd	s2,48(sp)
    80003e30:	f44e                	sd	s3,40(sp)
    80003e32:	f052                	sd	s4,32(sp)
    80003e34:	ec56                	sd	s5,24(sp)
    80003e36:	e85a                	sd	s6,16(sp)
    80003e38:	e45e                	sd	s7,8(sp)
    80003e3a:	e062                	sd	s8,0(sp)
    80003e3c:	0880                	addi	s0,sp,80
    80003e3e:	8b2a                	mv	s6,a0
    80003e40:	0001ca97          	auipc	s5,0x1c
    80003e44:	c34a8a93          	addi	s5,s5,-972 # 8001fa74 <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e48:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003e4a:	00003c17          	auipc	s8,0x3
    80003e4e:	69ec0c13          	addi	s8,s8,1694 # 800074e8 <etext+0x4e8>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003e52:	0001ca17          	auipc	s4,0x1c
    80003e56:	bf6a0a13          	addi	s4,s4,-1034 # 8001fa48 <log>
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003e5a:	40000b93          	li	s7,1024
    80003e5e:	a025                	j	80003e86 <install_trans+0x6c>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003e60:	000aa603          	lw	a2,0(s5)
    80003e64:	85ce                	mv	a1,s3
    80003e66:	8562                	mv	a0,s8
    80003e68:	e98fc0ef          	jal	80000500 <printf>
    80003e6c:	a839                	j	80003e8a <install_trans+0x70>
    brelse(lbuf);
    80003e6e:	854a                	mv	a0,s2
    80003e70:	95cff0ef          	jal	80002fcc <brelse>
    brelse(dbuf);
    80003e74:	8526                	mv	a0,s1
    80003e76:	956ff0ef          	jal	80002fcc <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e7a:	2985                	addiw	s3,s3,1
    80003e7c:	0a91                	addi	s5,s5,4
    80003e7e:	028a2783          	lw	a5,40(s4)
    80003e82:	04f9d563          	bge	s3,a5,80003ecc <install_trans+0xb2>
    if(recovering) {
    80003e86:	fc0b1de3          	bnez	s6,80003e60 <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003e8a:	018a2583          	lw	a1,24(s4)
    80003e8e:	013585bb          	addw	a1,a1,s3
    80003e92:	2585                	addiw	a1,a1,1
    80003e94:	024a2503          	lw	a0,36(s4)
    80003e98:	82cff0ef          	jal	80002ec4 <bread>
    80003e9c:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003e9e:	000aa583          	lw	a1,0(s5)
    80003ea2:	024a2503          	lw	a0,36(s4)
    80003ea6:	81eff0ef          	jal	80002ec4 <bread>
    80003eaa:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003eac:	865e                	mv	a2,s7
    80003eae:	05890593          	addi	a1,s2,88
    80003eb2:	05850513          	addi	a0,a0,88
    80003eb6:	ea9fc0ef          	jal	80000d5e <memmove>
    bwrite(dbuf);  // write dst to disk
    80003eba:	8526                	mv	a0,s1
    80003ebc:	8deff0ef          	jal	80002f9a <bwrite>
    if(recovering == 0)
    80003ec0:	fa0b17e3          	bnez	s6,80003e6e <install_trans+0x54>
      bunpin(dbuf);
    80003ec4:	8526                	mv	a0,s1
    80003ec6:	9beff0ef          	jal	80003084 <bunpin>
    80003eca:	b755                	j	80003e6e <install_trans+0x54>
}
    80003ecc:	60a6                	ld	ra,72(sp)
    80003ece:	6406                	ld	s0,64(sp)
    80003ed0:	74e2                	ld	s1,56(sp)
    80003ed2:	7942                	ld	s2,48(sp)
    80003ed4:	79a2                	ld	s3,40(sp)
    80003ed6:	7a02                	ld	s4,32(sp)
    80003ed8:	6ae2                	ld	s5,24(sp)
    80003eda:	6b42                	ld	s6,16(sp)
    80003edc:	6ba2                	ld	s7,8(sp)
    80003ede:	6c02                	ld	s8,0(sp)
    80003ee0:	6161                	addi	sp,sp,80
    80003ee2:	8082                	ret
    80003ee4:	8082                	ret

0000000080003ee6 <initlog>:
{
    80003ee6:	7179                	addi	sp,sp,-48
    80003ee8:	f406                	sd	ra,40(sp)
    80003eea:	f022                	sd	s0,32(sp)
    80003eec:	ec26                	sd	s1,24(sp)
    80003eee:	e84a                	sd	s2,16(sp)
    80003ef0:	e44e                	sd	s3,8(sp)
    80003ef2:	1800                	addi	s0,sp,48
    80003ef4:	84aa                	mv	s1,a0
    80003ef6:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003ef8:	0001c917          	auipc	s2,0x1c
    80003efc:	b5090913          	addi	s2,s2,-1200 # 8001fa48 <log>
    80003f00:	00003597          	auipc	a1,0x3
    80003f04:	60858593          	addi	a1,a1,1544 # 80007508 <etext+0x508>
    80003f08:	854a                	mv	a0,s2
    80003f0a:	c9bfc0ef          	jal	80000ba4 <initlock>
  log.start = sb->logstart;
    80003f0e:	0149a583          	lw	a1,20(s3)
    80003f12:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80003f16:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80003f1a:	8526                	mv	a0,s1
    80003f1c:	fa9fe0ef          	jal	80002ec4 <bread>
  log.lh.n = lh->n;
    80003f20:	4d30                	lw	a2,88(a0)
    80003f22:	02c92423          	sw	a2,40(s2)
  for (i = 0; i < log.lh.n; i++) {
    80003f26:	00c05f63          	blez	a2,80003f44 <initlog+0x5e>
    80003f2a:	87aa                	mv	a5,a0
    80003f2c:	0001c717          	auipc	a4,0x1c
    80003f30:	b4870713          	addi	a4,a4,-1208 # 8001fa74 <log+0x2c>
    80003f34:	060a                	slli	a2,a2,0x2
    80003f36:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003f38:	4ff4                	lw	a3,92(a5)
    80003f3a:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003f3c:	0791                	addi	a5,a5,4
    80003f3e:	0711                	addi	a4,a4,4
    80003f40:	fec79ce3          	bne	a5,a2,80003f38 <initlog+0x52>
  brelse(buf);
    80003f44:	888ff0ef          	jal	80002fcc <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003f48:	4505                	li	a0,1
    80003f4a:	ed1ff0ef          	jal	80003e1a <install_trans>
  log.lh.n = 0;
    80003f4e:	0001c797          	auipc	a5,0x1c
    80003f52:	b207a123          	sw	zero,-1246(a5) # 8001fa70 <log+0x28>
  write_head(); // clear the log
    80003f56:	e67ff0ef          	jal	80003dbc <write_head>
}
    80003f5a:	70a2                	ld	ra,40(sp)
    80003f5c:	7402                	ld	s0,32(sp)
    80003f5e:	64e2                	ld	s1,24(sp)
    80003f60:	6942                	ld	s2,16(sp)
    80003f62:	69a2                	ld	s3,8(sp)
    80003f64:	6145                	addi	sp,sp,48
    80003f66:	8082                	ret

0000000080003f68 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003f68:	1101                	addi	sp,sp,-32
    80003f6a:	ec06                	sd	ra,24(sp)
    80003f6c:	e822                	sd	s0,16(sp)
    80003f6e:	e426                	sd	s1,8(sp)
    80003f70:	e04a                	sd	s2,0(sp)
    80003f72:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003f74:	0001c517          	auipc	a0,0x1c
    80003f78:	ad450513          	addi	a0,a0,-1324 # 8001fa48 <log>
    80003f7c:	cb3fc0ef          	jal	80000c2e <acquire>
  while(1){
    if(log.committing){
    80003f80:	0001c497          	auipc	s1,0x1c
    80003f84:	ac848493          	addi	s1,s1,-1336 # 8001fa48 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003f88:	4979                	li	s2,30
    80003f8a:	a029                	j	80003f94 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003f8c:	85a6                	mv	a1,s1
    80003f8e:	8526                	mv	a0,s1
    80003f90:	fe3fd0ef          	jal	80001f72 <sleep>
    if(log.committing){
    80003f94:	509c                	lw	a5,32(s1)
    80003f96:	fbfd                	bnez	a5,80003f8c <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003f98:	4cd8                	lw	a4,28(s1)
    80003f9a:	2705                	addiw	a4,a4,1
    80003f9c:	0027179b          	slliw	a5,a4,0x2
    80003fa0:	9fb9                	addw	a5,a5,a4
    80003fa2:	0017979b          	slliw	a5,a5,0x1
    80003fa6:	5494                	lw	a3,40(s1)
    80003fa8:	9fb5                	addw	a5,a5,a3
    80003faa:	00f95763          	bge	s2,a5,80003fb8 <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003fae:	85a6                	mv	a1,s1
    80003fb0:	8526                	mv	a0,s1
    80003fb2:	fc1fd0ef          	jal	80001f72 <sleep>
    80003fb6:	bff9                	j	80003f94 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003fb8:	0001c797          	auipc	a5,0x1c
    80003fbc:	aae7a623          	sw	a4,-1364(a5) # 8001fa64 <log+0x1c>
      release(&log.lock);
    80003fc0:	0001c517          	auipc	a0,0x1c
    80003fc4:	a8850513          	addi	a0,a0,-1400 # 8001fa48 <log>
    80003fc8:	cfbfc0ef          	jal	80000cc2 <release>
      break;
    }
  }
}
    80003fcc:	60e2                	ld	ra,24(sp)
    80003fce:	6442                	ld	s0,16(sp)
    80003fd0:	64a2                	ld	s1,8(sp)
    80003fd2:	6902                	ld	s2,0(sp)
    80003fd4:	6105                	addi	sp,sp,32
    80003fd6:	8082                	ret

0000000080003fd8 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003fd8:	7139                	addi	sp,sp,-64
    80003fda:	fc06                	sd	ra,56(sp)
    80003fdc:	f822                	sd	s0,48(sp)
    80003fde:	f426                	sd	s1,40(sp)
    80003fe0:	f04a                	sd	s2,32(sp)
    80003fe2:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003fe4:	0001c497          	auipc	s1,0x1c
    80003fe8:	a6448493          	addi	s1,s1,-1436 # 8001fa48 <log>
    80003fec:	8526                	mv	a0,s1
    80003fee:	c41fc0ef          	jal	80000c2e <acquire>
  log.outstanding -= 1;
    80003ff2:	4cdc                	lw	a5,28(s1)
    80003ff4:	37fd                	addiw	a5,a5,-1
    80003ff6:	893e                	mv	s2,a5
    80003ff8:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80003ffa:	509c                	lw	a5,32(s1)
    80003ffc:	e7b1                	bnez	a5,80004048 <end_op+0x70>
    panic("log.committing");
  if(log.outstanding == 0){
    80003ffe:	04091e63          	bnez	s2,8000405a <end_op+0x82>
    do_commit = 1;
    log.committing = 1;
    80004002:	0001c497          	auipc	s1,0x1c
    80004006:	a4648493          	addi	s1,s1,-1466 # 8001fa48 <log>
    8000400a:	4785                	li	a5,1
    8000400c:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    8000400e:	8526                	mv	a0,s1
    80004010:	cb3fc0ef          	jal	80000cc2 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80004014:	549c                	lw	a5,40(s1)
    80004016:	06f04463          	bgtz	a5,8000407e <end_op+0xa6>
    acquire(&log.lock);
    8000401a:	0001c517          	auipc	a0,0x1c
    8000401e:	a2e50513          	addi	a0,a0,-1490 # 8001fa48 <log>
    80004022:	c0dfc0ef          	jal	80000c2e <acquire>
    log.committing = 0;
    80004026:	0001c797          	auipc	a5,0x1c
    8000402a:	a407a123          	sw	zero,-1470(a5) # 8001fa68 <log+0x20>
    wakeup(&log);
    8000402e:	0001c517          	auipc	a0,0x1c
    80004032:	a1a50513          	addi	a0,a0,-1510 # 8001fa48 <log>
    80004036:	f89fd0ef          	jal	80001fbe <wakeup>
    release(&log.lock);
    8000403a:	0001c517          	auipc	a0,0x1c
    8000403e:	a0e50513          	addi	a0,a0,-1522 # 8001fa48 <log>
    80004042:	c81fc0ef          	jal	80000cc2 <release>
}
    80004046:	a035                	j	80004072 <end_op+0x9a>
    80004048:	ec4e                	sd	s3,24(sp)
    8000404a:	e852                	sd	s4,16(sp)
    8000404c:	e456                	sd	s5,8(sp)
    panic("log.committing");
    8000404e:	00003517          	auipc	a0,0x3
    80004052:	4c250513          	addi	a0,a0,1218 # 80007510 <etext+0x510>
    80004056:	fd4fc0ef          	jal	8000082a <panic>
    wakeup(&log);
    8000405a:	0001c517          	auipc	a0,0x1c
    8000405e:	9ee50513          	addi	a0,a0,-1554 # 8001fa48 <log>
    80004062:	f5dfd0ef          	jal	80001fbe <wakeup>
  release(&log.lock);
    80004066:	0001c517          	auipc	a0,0x1c
    8000406a:	9e250513          	addi	a0,a0,-1566 # 8001fa48 <log>
    8000406e:	c55fc0ef          	jal	80000cc2 <release>
}
    80004072:	70e2                	ld	ra,56(sp)
    80004074:	7442                	ld	s0,48(sp)
    80004076:	74a2                	ld	s1,40(sp)
    80004078:	7902                	ld	s2,32(sp)
    8000407a:	6121                	addi	sp,sp,64
    8000407c:	8082                	ret
    8000407e:	ec4e                	sd	s3,24(sp)
    80004080:	e852                	sd	s4,16(sp)
    80004082:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80004084:	0001ca97          	auipc	s5,0x1c
    80004088:	9f0a8a93          	addi	s5,s5,-1552 # 8001fa74 <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    8000408c:	0001ca17          	auipc	s4,0x1c
    80004090:	9bca0a13          	addi	s4,s4,-1604 # 8001fa48 <log>
    80004094:	018a2583          	lw	a1,24(s4)
    80004098:	012585bb          	addw	a1,a1,s2
    8000409c:	2585                	addiw	a1,a1,1
    8000409e:	024a2503          	lw	a0,36(s4)
    800040a2:	e23fe0ef          	jal	80002ec4 <bread>
    800040a6:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800040a8:	000aa583          	lw	a1,0(s5)
    800040ac:	024a2503          	lw	a0,36(s4)
    800040b0:	e15fe0ef          	jal	80002ec4 <bread>
    800040b4:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800040b6:	40000613          	li	a2,1024
    800040ba:	05850593          	addi	a1,a0,88
    800040be:	05848513          	addi	a0,s1,88
    800040c2:	c9dfc0ef          	jal	80000d5e <memmove>
    bwrite(to);  // write the log
    800040c6:	8526                	mv	a0,s1
    800040c8:	ed3fe0ef          	jal	80002f9a <bwrite>
    brelse(from);
    800040cc:	854e                	mv	a0,s3
    800040ce:	efffe0ef          	jal	80002fcc <brelse>
    brelse(to);
    800040d2:	8526                	mv	a0,s1
    800040d4:	ef9fe0ef          	jal	80002fcc <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800040d8:	2905                	addiw	s2,s2,1
    800040da:	0a91                	addi	s5,s5,4
    800040dc:	028a2783          	lw	a5,40(s4)
    800040e0:	faf94ae3          	blt	s2,a5,80004094 <end_op+0xbc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    800040e4:	cd9ff0ef          	jal	80003dbc <write_head>
    install_trans(0); // Now install writes to home locations
    800040e8:	4501                	li	a0,0
    800040ea:	d31ff0ef          	jal	80003e1a <install_trans>
    log.lh.n = 0;
    800040ee:	0001c797          	auipc	a5,0x1c
    800040f2:	9807a123          	sw	zero,-1662(a5) # 8001fa70 <log+0x28>
    write_head();    // Erase the transaction from the log
    800040f6:	cc7ff0ef          	jal	80003dbc <write_head>
    800040fa:	69e2                	ld	s3,24(sp)
    800040fc:	6a42                	ld	s4,16(sp)
    800040fe:	6aa2                	ld	s5,8(sp)
    80004100:	bf29                	j	8000401a <end_op+0x42>

0000000080004102 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004102:	1101                	addi	sp,sp,-32
    80004104:	ec06                	sd	ra,24(sp)
    80004106:	e822                	sd	s0,16(sp)
    80004108:	e426                	sd	s1,8(sp)
    8000410a:	1000                	addi	s0,sp,32
    8000410c:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    8000410e:	0001c517          	auipc	a0,0x1c
    80004112:	93a50513          	addi	a0,a0,-1734 # 8001fa48 <log>
    80004116:	b19fc0ef          	jal	80000c2e <acquire>
  if (log.lh.n >= LOGBLOCKS)
    8000411a:	0001c617          	auipc	a2,0x1c
    8000411e:	95662603          	lw	a2,-1706(a2) # 8001fa70 <log+0x28>
    80004122:	47f5                	li	a5,29
    80004124:	04c7cd63          	blt	a5,a2,8000417e <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004128:	0001c797          	auipc	a5,0x1c
    8000412c:	93c7a783          	lw	a5,-1732(a5) # 8001fa64 <log+0x1c>
    80004130:	04f05d63          	blez	a5,8000418a <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004134:	4781                	li	a5,0
    80004136:	06c05063          	blez	a2,80004196 <log_write+0x94>
    if (log.lh.block[i] == b->blockno)   // log absorption
    8000413a:	44cc                	lw	a1,12(s1)
    8000413c:	0001c717          	auipc	a4,0x1c
    80004140:	93870713          	addi	a4,a4,-1736 # 8001fa74 <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    80004144:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004146:	4314                	lw	a3,0(a4)
    80004148:	04b68763          	beq	a3,a1,80004196 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    8000414c:	2785                	addiw	a5,a5,1
    8000414e:	0711                	addi	a4,a4,4
    80004150:	fef61be3          	bne	a2,a5,80004146 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004154:	060a                	slli	a2,a2,0x2
    80004156:	02060613          	addi	a2,a2,32
    8000415a:	0001c797          	auipc	a5,0x1c
    8000415e:	8ee78793          	addi	a5,a5,-1810 # 8001fa48 <log>
    80004162:	97b2                	add	a5,a5,a2
    80004164:	44d8                	lw	a4,12(s1)
    80004166:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80004168:	8526                	mv	a0,s1
    8000416a:	ee7fe0ef          	jal	80003050 <bpin>
    log.lh.n++;
    8000416e:	0001c717          	auipc	a4,0x1c
    80004172:	8da70713          	addi	a4,a4,-1830 # 8001fa48 <log>
    80004176:	571c                	lw	a5,40(a4)
    80004178:	2785                	addiw	a5,a5,1
    8000417a:	d71c                	sw	a5,40(a4)
    8000417c:	a815                	j	800041b0 <log_write+0xae>
    panic("too big a transaction");
    8000417e:	00003517          	auipc	a0,0x3
    80004182:	3a250513          	addi	a0,a0,930 # 80007520 <etext+0x520>
    80004186:	ea4fc0ef          	jal	8000082a <panic>
    panic("log_write outside of trans");
    8000418a:	00003517          	auipc	a0,0x3
    8000418e:	3ae50513          	addi	a0,a0,942 # 80007538 <etext+0x538>
    80004192:	e98fc0ef          	jal	8000082a <panic>
  log.lh.block[i] = b->blockno;
    80004196:	00279693          	slli	a3,a5,0x2
    8000419a:	02068693          	addi	a3,a3,32
    8000419e:	0001c717          	auipc	a4,0x1c
    800041a2:	8aa70713          	addi	a4,a4,-1878 # 8001fa48 <log>
    800041a6:	9736                	add	a4,a4,a3
    800041a8:	44d4                	lw	a3,12(s1)
    800041aa:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    800041ac:	faf60ee3          	beq	a2,a5,80004168 <log_write+0x66>
  }
  release(&log.lock);
    800041b0:	0001c517          	auipc	a0,0x1c
    800041b4:	89850513          	addi	a0,a0,-1896 # 8001fa48 <log>
    800041b8:	b0bfc0ef          	jal	80000cc2 <release>
}
    800041bc:	60e2                	ld	ra,24(sp)
    800041be:	6442                	ld	s0,16(sp)
    800041c0:	64a2                	ld	s1,8(sp)
    800041c2:	6105                	addi	sp,sp,32
    800041c4:	8082                	ret

00000000800041c6 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800041c6:	1101                	addi	sp,sp,-32
    800041c8:	ec06                	sd	ra,24(sp)
    800041ca:	e822                	sd	s0,16(sp)
    800041cc:	e426                	sd	s1,8(sp)
    800041ce:	e04a                	sd	s2,0(sp)
    800041d0:	1000                	addi	s0,sp,32
    800041d2:	84aa                	mv	s1,a0
    800041d4:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800041d6:	00003597          	auipc	a1,0x3
    800041da:	38258593          	addi	a1,a1,898 # 80007558 <etext+0x558>
    800041de:	0521                	addi	a0,a0,8
    800041e0:	9c5fc0ef          	jal	80000ba4 <initlock>
  lk->name = name;
    800041e4:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    800041e8:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800041ec:	0204a423          	sw	zero,40(s1)
}
    800041f0:	60e2                	ld	ra,24(sp)
    800041f2:	6442                	ld	s0,16(sp)
    800041f4:	64a2                	ld	s1,8(sp)
    800041f6:	6902                	ld	s2,0(sp)
    800041f8:	6105                	addi	sp,sp,32
    800041fa:	8082                	ret

00000000800041fc <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    800041fc:	1101                	addi	sp,sp,-32
    800041fe:	ec06                	sd	ra,24(sp)
    80004200:	e822                	sd	s0,16(sp)
    80004202:	e426                	sd	s1,8(sp)
    80004204:	e04a                	sd	s2,0(sp)
    80004206:	1000                	addi	s0,sp,32
    80004208:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000420a:	00850913          	addi	s2,a0,8
    8000420e:	854a                	mv	a0,s2
    80004210:	a1ffc0ef          	jal	80000c2e <acquire>
  while (lk->locked) {
    80004214:	409c                	lw	a5,0(s1)
    80004216:	c799                	beqz	a5,80004224 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80004218:	85ca                	mv	a1,s2
    8000421a:	8526                	mv	a0,s1
    8000421c:	d57fd0ef          	jal	80001f72 <sleep>
  while (lk->locked) {
    80004220:	409c                	lw	a5,0(s1)
    80004222:	fbfd                	bnez	a5,80004218 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80004224:	4785                	li	a5,1
    80004226:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004228:	f10fd0ef          	jal	80001938 <myproc>
    8000422c:	591c                	lw	a5,48(a0)
    8000422e:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004230:	854a                	mv	a0,s2
    80004232:	a91fc0ef          	jal	80000cc2 <release>
}
    80004236:	60e2                	ld	ra,24(sp)
    80004238:	6442                	ld	s0,16(sp)
    8000423a:	64a2                	ld	s1,8(sp)
    8000423c:	6902                	ld	s2,0(sp)
    8000423e:	6105                	addi	sp,sp,32
    80004240:	8082                	ret

0000000080004242 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004242:	1101                	addi	sp,sp,-32
    80004244:	ec06                	sd	ra,24(sp)
    80004246:	e822                	sd	s0,16(sp)
    80004248:	e426                	sd	s1,8(sp)
    8000424a:	e04a                	sd	s2,0(sp)
    8000424c:	1000                	addi	s0,sp,32
    8000424e:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004250:	00850913          	addi	s2,a0,8
    80004254:	854a                	mv	a0,s2
    80004256:	9d9fc0ef          	jal	80000c2e <acquire>
  lk->locked = 0;
    8000425a:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000425e:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004262:	8526                	mv	a0,s1
    80004264:	d5bfd0ef          	jal	80001fbe <wakeup>
  release(&lk->lk);
    80004268:	854a                	mv	a0,s2
    8000426a:	a59fc0ef          	jal	80000cc2 <release>
}
    8000426e:	60e2                	ld	ra,24(sp)
    80004270:	6442                	ld	s0,16(sp)
    80004272:	64a2                	ld	s1,8(sp)
    80004274:	6902                	ld	s2,0(sp)
    80004276:	6105                	addi	sp,sp,32
    80004278:	8082                	ret

000000008000427a <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000427a:	7179                	addi	sp,sp,-48
    8000427c:	f406                	sd	ra,40(sp)
    8000427e:	f022                	sd	s0,32(sp)
    80004280:	ec26                	sd	s1,24(sp)
    80004282:	e84a                	sd	s2,16(sp)
    80004284:	1800                	addi	s0,sp,48
    80004286:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80004288:	00850913          	addi	s2,a0,8
    8000428c:	854a                	mv	a0,s2
    8000428e:	9a1fc0ef          	jal	80000c2e <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004292:	409c                	lw	a5,0(s1)
    80004294:	ef81                	bnez	a5,800042ac <holdingsleep+0x32>
    80004296:	4481                	li	s1,0
  release(&lk->lk);
    80004298:	854a                	mv	a0,s2
    8000429a:	a29fc0ef          	jal	80000cc2 <release>
  return r;
}
    8000429e:	8526                	mv	a0,s1
    800042a0:	70a2                	ld	ra,40(sp)
    800042a2:	7402                	ld	s0,32(sp)
    800042a4:	64e2                	ld	s1,24(sp)
    800042a6:	6942                	ld	s2,16(sp)
    800042a8:	6145                	addi	sp,sp,48
    800042aa:	8082                	ret
    800042ac:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800042ae:	0284a983          	lw	s3,40(s1)
    800042b2:	e86fd0ef          	jal	80001938 <myproc>
    800042b6:	5904                	lw	s1,48(a0)
    800042b8:	413484b3          	sub	s1,s1,s3
    800042bc:	0014b493          	seqz	s1,s1
    800042c0:	69a2                	ld	s3,8(sp)
    800042c2:	bfd9                	j	80004298 <holdingsleep+0x1e>

00000000800042c4 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800042c4:	1141                	addi	sp,sp,-16
    800042c6:	e406                	sd	ra,8(sp)
    800042c8:	e022                	sd	s0,0(sp)
    800042ca:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800042cc:	00003597          	auipc	a1,0x3
    800042d0:	29c58593          	addi	a1,a1,668 # 80007568 <etext+0x568>
    800042d4:	0001c517          	auipc	a0,0x1c
    800042d8:	8bc50513          	addi	a0,a0,-1860 # 8001fb90 <ftable>
    800042dc:	8c9fc0ef          	jal	80000ba4 <initlock>
}
    800042e0:	60a2                	ld	ra,8(sp)
    800042e2:	6402                	ld	s0,0(sp)
    800042e4:	0141                	addi	sp,sp,16
    800042e6:	8082                	ret

00000000800042e8 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    800042e8:	1101                	addi	sp,sp,-32
    800042ea:	ec06                	sd	ra,24(sp)
    800042ec:	e822                	sd	s0,16(sp)
    800042ee:	e426                	sd	s1,8(sp)
    800042f0:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800042f2:	0001c517          	auipc	a0,0x1c
    800042f6:	89e50513          	addi	a0,a0,-1890 # 8001fb90 <ftable>
    800042fa:	935fc0ef          	jal	80000c2e <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800042fe:	0001c497          	auipc	s1,0x1c
    80004302:	8aa48493          	addi	s1,s1,-1878 # 8001fba8 <ftable+0x18>
    80004306:	0001d717          	auipc	a4,0x1d
    8000430a:	84270713          	addi	a4,a4,-1982 # 80020b48 <disk>
    if(f->ref == 0){
    8000430e:	40dc                	lw	a5,4(s1)
    80004310:	cf89                	beqz	a5,8000432a <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004312:	02848493          	addi	s1,s1,40
    80004316:	fee49ce3          	bne	s1,a4,8000430e <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    8000431a:	0001c517          	auipc	a0,0x1c
    8000431e:	87650513          	addi	a0,a0,-1930 # 8001fb90 <ftable>
    80004322:	9a1fc0ef          	jal	80000cc2 <release>
  return 0;
    80004326:	4481                	li	s1,0
    80004328:	a809                	j	8000433a <filealloc+0x52>
      f->ref = 1;
    8000432a:	4785                	li	a5,1
    8000432c:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000432e:	0001c517          	auipc	a0,0x1c
    80004332:	86250513          	addi	a0,a0,-1950 # 8001fb90 <ftable>
    80004336:	98dfc0ef          	jal	80000cc2 <release>
}
    8000433a:	8526                	mv	a0,s1
    8000433c:	60e2                	ld	ra,24(sp)
    8000433e:	6442                	ld	s0,16(sp)
    80004340:	64a2                	ld	s1,8(sp)
    80004342:	6105                	addi	sp,sp,32
    80004344:	8082                	ret

0000000080004346 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80004346:	1101                	addi	sp,sp,-32
    80004348:	ec06                	sd	ra,24(sp)
    8000434a:	e822                	sd	s0,16(sp)
    8000434c:	e426                	sd	s1,8(sp)
    8000434e:	1000                	addi	s0,sp,32
    80004350:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004352:	0001c517          	auipc	a0,0x1c
    80004356:	83e50513          	addi	a0,a0,-1986 # 8001fb90 <ftable>
    8000435a:	8d5fc0ef          	jal	80000c2e <acquire>
  if(f->ref < 1)
    8000435e:	40dc                	lw	a5,4(s1)
    80004360:	02f05063          	blez	a5,80004380 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80004364:	2785                	addiw	a5,a5,1
    80004366:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004368:	0001c517          	auipc	a0,0x1c
    8000436c:	82850513          	addi	a0,a0,-2008 # 8001fb90 <ftable>
    80004370:	953fc0ef          	jal	80000cc2 <release>
  return f;
}
    80004374:	8526                	mv	a0,s1
    80004376:	60e2                	ld	ra,24(sp)
    80004378:	6442                	ld	s0,16(sp)
    8000437a:	64a2                	ld	s1,8(sp)
    8000437c:	6105                	addi	sp,sp,32
    8000437e:	8082                	ret
    panic("filedup");
    80004380:	00003517          	auipc	a0,0x3
    80004384:	1f050513          	addi	a0,a0,496 # 80007570 <etext+0x570>
    80004388:	ca2fc0ef          	jal	8000082a <panic>

000000008000438c <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    8000438c:	7139                	addi	sp,sp,-64
    8000438e:	fc06                	sd	ra,56(sp)
    80004390:	f822                	sd	s0,48(sp)
    80004392:	f426                	sd	s1,40(sp)
    80004394:	0080                	addi	s0,sp,64
    80004396:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004398:	0001b517          	auipc	a0,0x1b
    8000439c:	7f850513          	addi	a0,a0,2040 # 8001fb90 <ftable>
    800043a0:	88ffc0ef          	jal	80000c2e <acquire>
  if(f->ref < 1)
    800043a4:	40dc                	lw	a5,4(s1)
    800043a6:	04f05a63          	blez	a5,800043fa <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    800043aa:	37fd                	addiw	a5,a5,-1
    800043ac:	c0dc                	sw	a5,4(s1)
    800043ae:	06f04063          	bgtz	a5,8000440e <fileclose+0x82>
    800043b2:	f04a                	sd	s2,32(sp)
    800043b4:	ec4e                	sd	s3,24(sp)
    800043b6:	e852                	sd	s4,16(sp)
    800043b8:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800043ba:	0004a903          	lw	s2,0(s1)
    800043be:	0094c783          	lbu	a5,9(s1)
    800043c2:	89be                	mv	s3,a5
    800043c4:	689c                	ld	a5,16(s1)
    800043c6:	8a3e                	mv	s4,a5
    800043c8:	6c9c                	ld	a5,24(s1)
    800043ca:	8abe                	mv	s5,a5
  f->ref = 0;
    800043cc:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800043d0:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800043d4:	0001b517          	auipc	a0,0x1b
    800043d8:	7bc50513          	addi	a0,a0,1980 # 8001fb90 <ftable>
    800043dc:	8e7fc0ef          	jal	80000cc2 <release>

  if(ff.type == FD_PIPE){
    800043e0:	4785                	li	a5,1
    800043e2:	04f90163          	beq	s2,a5,80004424 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    800043e6:	ffe9079b          	addiw	a5,s2,-2
    800043ea:	4705                	li	a4,1
    800043ec:	04f77563          	bgeu	a4,a5,80004436 <fileclose+0xaa>
    800043f0:	7902                	ld	s2,32(sp)
    800043f2:	69e2                	ld	s3,24(sp)
    800043f4:	6a42                	ld	s4,16(sp)
    800043f6:	6aa2                	ld	s5,8(sp)
    800043f8:	a00d                	j	8000441a <fileclose+0x8e>
    800043fa:	f04a                	sd	s2,32(sp)
    800043fc:	ec4e                	sd	s3,24(sp)
    800043fe:	e852                	sd	s4,16(sp)
    80004400:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004402:	00003517          	auipc	a0,0x3
    80004406:	17650513          	addi	a0,a0,374 # 80007578 <etext+0x578>
    8000440a:	c20fc0ef          	jal	8000082a <panic>
    release(&ftable.lock);
    8000440e:	0001b517          	auipc	a0,0x1b
    80004412:	78250513          	addi	a0,a0,1922 # 8001fb90 <ftable>
    80004416:	8adfc0ef          	jal	80000cc2 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    8000441a:	70e2                	ld	ra,56(sp)
    8000441c:	7442                	ld	s0,48(sp)
    8000441e:	74a2                	ld	s1,40(sp)
    80004420:	6121                	addi	sp,sp,64
    80004422:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004424:	85ce                	mv	a1,s3
    80004426:	8552                	mv	a0,s4
    80004428:	348000ef          	jal	80004770 <pipeclose>
    8000442c:	7902                	ld	s2,32(sp)
    8000442e:	69e2                	ld	s3,24(sp)
    80004430:	6a42                	ld	s4,16(sp)
    80004432:	6aa2                	ld	s5,8(sp)
    80004434:	b7dd                	j	8000441a <fileclose+0x8e>
    begin_op();
    80004436:	b33ff0ef          	jal	80003f68 <begin_op>
    iput(ff.ip);
    8000443a:	8556                	mv	a0,s5
    8000443c:	aa2ff0ef          	jal	800036de <iput>
    end_op();
    80004440:	b99ff0ef          	jal	80003fd8 <end_op>
    80004444:	7902                	ld	s2,32(sp)
    80004446:	69e2                	ld	s3,24(sp)
    80004448:	6a42                	ld	s4,16(sp)
    8000444a:	6aa2                	ld	s5,8(sp)
    8000444c:	b7f9                	j	8000441a <fileclose+0x8e>

000000008000444e <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    8000444e:	715d                	addi	sp,sp,-80
    80004450:	e486                	sd	ra,72(sp)
    80004452:	e0a2                	sd	s0,64(sp)
    80004454:	fc26                	sd	s1,56(sp)
    80004456:	f052                	sd	s4,32(sp)
    80004458:	0880                	addi	s0,sp,80
    8000445a:	84aa                	mv	s1,a0
    8000445c:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    8000445e:	cdafd0ef          	jal	80001938 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80004462:	409c                	lw	a5,0(s1)
    80004464:	37f9                	addiw	a5,a5,-2
    80004466:	4705                	li	a4,1
    80004468:	04f76263          	bltu	a4,a5,800044ac <filestat+0x5e>
    8000446c:	f84a                	sd	s2,48(sp)
    8000446e:	f44e                	sd	s3,40(sp)
    80004470:	89aa                	mv	s3,a0
    ilock(f->ip);
    80004472:	6c88                	ld	a0,24(s1)
    80004474:	8e8ff0ef          	jal	8000355c <ilock>
    stati(f->ip, &st);
    80004478:	fb840913          	addi	s2,s0,-72
    8000447c:	85ca                	mv	a1,s2
    8000447e:	6c88                	ld	a0,24(s1)
    80004480:	c40ff0ef          	jal	800038c0 <stati>
    iunlock(f->ip);
    80004484:	6c88                	ld	a0,24(s1)
    80004486:	984ff0ef          	jal	8000360a <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    8000448a:	46e1                	li	a3,24
    8000448c:	864a                	mv	a2,s2
    8000448e:	85d2                	mv	a1,s4
    80004490:	0509b503          	ld	a0,80(s3)
    80004494:	9cafd0ef          	jal	8000165e <copyout>
    80004498:	41f5551b          	sraiw	a0,a0,0x1f
    8000449c:	7942                	ld	s2,48(sp)
    8000449e:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800044a0:	60a6                	ld	ra,72(sp)
    800044a2:	6406                	ld	s0,64(sp)
    800044a4:	74e2                	ld	s1,56(sp)
    800044a6:	7a02                	ld	s4,32(sp)
    800044a8:	6161                	addi	sp,sp,80
    800044aa:	8082                	ret
  return -1;
    800044ac:	557d                	li	a0,-1
    800044ae:	bfcd                	j	800044a0 <filestat+0x52>

00000000800044b0 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800044b0:	7179                	addi	sp,sp,-48
    800044b2:	f406                	sd	ra,40(sp)
    800044b4:	f022                	sd	s0,32(sp)
    800044b6:	e84a                	sd	s2,16(sp)
    800044b8:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    800044ba:	00854783          	lbu	a5,8(a0)
    800044be:	cfd1                	beqz	a5,8000455a <fileread+0xaa>
    800044c0:	ec26                	sd	s1,24(sp)
    800044c2:	e44e                	sd	s3,8(sp)
    800044c4:	84aa                	mv	s1,a0
    800044c6:	892e                	mv	s2,a1
    800044c8:	89b2                	mv	s3,a2
    return -1;

  if(f->type == FD_PIPE){
    800044ca:	411c                	lw	a5,0(a0)
    800044cc:	4705                	li	a4,1
    800044ce:	04e78363          	beq	a5,a4,80004514 <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800044d2:	470d                	li	a4,3
    800044d4:	04e78763          	beq	a5,a4,80004522 <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    800044d8:	4709                	li	a4,2
    800044da:	06e79a63          	bne	a5,a4,8000454e <fileread+0x9e>
    ilock(f->ip);
    800044de:	6d08                	ld	a0,24(a0)
    800044e0:	87cff0ef          	jal	8000355c <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    800044e4:	874e                	mv	a4,s3
    800044e6:	5094                	lw	a3,32(s1)
    800044e8:	864a                	mv	a2,s2
    800044ea:	4585                	li	a1,1
    800044ec:	6c88                	ld	a0,24(s1)
    800044ee:	c00ff0ef          	jal	800038ee <readi>
    800044f2:	892a                	mv	s2,a0
    800044f4:	00a05563          	blez	a0,800044fe <fileread+0x4e>
      f->off += r;
    800044f8:	509c                	lw	a5,32(s1)
    800044fa:	9fa9                	addw	a5,a5,a0
    800044fc:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800044fe:	6c88                	ld	a0,24(s1)
    80004500:	90aff0ef          	jal	8000360a <iunlock>
    80004504:	64e2                	ld	s1,24(sp)
    80004506:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004508:	854a                	mv	a0,s2
    8000450a:	70a2                	ld	ra,40(sp)
    8000450c:	7402                	ld	s0,32(sp)
    8000450e:	6942                	ld	s2,16(sp)
    80004510:	6145                	addi	sp,sp,48
    80004512:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004514:	6908                	ld	a0,16(a0)
    80004516:	3b0000ef          	jal	800048c6 <piperead>
    8000451a:	892a                	mv	s2,a0
    8000451c:	64e2                	ld	s1,24(sp)
    8000451e:	69a2                	ld	s3,8(sp)
    80004520:	b7e5                	j	80004508 <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004522:	02451783          	lh	a5,36(a0)
    80004526:	03079693          	slli	a3,a5,0x30
    8000452a:	92c1                	srli	a3,a3,0x30
    8000452c:	4725                	li	a4,9
    8000452e:	02d76963          	bltu	a4,a3,80004560 <fileread+0xb0>
    80004532:	0792                	slli	a5,a5,0x4
    80004534:	0001b717          	auipc	a4,0x1b
    80004538:	5bc70713          	addi	a4,a4,1468 # 8001faf0 <devsw>
    8000453c:	97ba                	add	a5,a5,a4
    8000453e:	639c                	ld	a5,0(a5)
    80004540:	c78d                	beqz	a5,8000456a <fileread+0xba>
    r = devsw[f->major].read(1, addr, n);
    80004542:	4505                	li	a0,1
    80004544:	9782                	jalr	a5
    80004546:	892a                	mv	s2,a0
    80004548:	64e2                	ld	s1,24(sp)
    8000454a:	69a2                	ld	s3,8(sp)
    8000454c:	bf75                	j	80004508 <fileread+0x58>
    panic("fileread");
    8000454e:	00003517          	auipc	a0,0x3
    80004552:	03a50513          	addi	a0,a0,58 # 80007588 <etext+0x588>
    80004556:	ad4fc0ef          	jal	8000082a <panic>
    return -1;
    8000455a:	57fd                	li	a5,-1
    8000455c:	893e                	mv	s2,a5
    8000455e:	b76d                	j	80004508 <fileread+0x58>
      return -1;
    80004560:	57fd                	li	a5,-1
    80004562:	893e                	mv	s2,a5
    80004564:	64e2                	ld	s1,24(sp)
    80004566:	69a2                	ld	s3,8(sp)
    80004568:	b745                	j	80004508 <fileread+0x58>
    8000456a:	57fd                	li	a5,-1
    8000456c:	893e                	mv	s2,a5
    8000456e:	64e2                	ld	s1,24(sp)
    80004570:	69a2                	ld	s3,8(sp)
    80004572:	bf59                	j	80004508 <fileread+0x58>

0000000080004574 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80004574:	00954783          	lbu	a5,9(a0)
    80004578:	10078f63          	beqz	a5,80004696 <filewrite+0x122>
{
    8000457c:	711d                	addi	sp,sp,-96
    8000457e:	ec86                	sd	ra,88(sp)
    80004580:	e8a2                	sd	s0,80(sp)
    80004582:	e0ca                	sd	s2,64(sp)
    80004584:	f456                	sd	s5,40(sp)
    80004586:	f05a                	sd	s6,32(sp)
    80004588:	1080                	addi	s0,sp,96
    8000458a:	892a                	mv	s2,a0
    8000458c:	8b2e                	mv	s6,a1
    8000458e:	8ab2                	mv	s5,a2
    return -1;

  if(f->type == FD_PIPE){
    80004590:	411c                	lw	a5,0(a0)
    80004592:	4705                	li	a4,1
    80004594:	02e78a63          	beq	a5,a4,800045c8 <filewrite+0x54>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004598:	470d                	li	a4,3
    8000459a:	02e78b63          	beq	a5,a4,800045d0 <filewrite+0x5c>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    8000459e:	4709                	li	a4,2
    800045a0:	0ce79f63          	bne	a5,a4,8000467e <filewrite+0x10a>
    800045a4:	f852                	sd	s4,48(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    800045a6:	0ac05a63          	blez	a2,8000465a <filewrite+0xe6>
    800045aa:	e4a6                	sd	s1,72(sp)
    800045ac:	fc4e                	sd	s3,56(sp)
    800045ae:	ec5e                	sd	s7,24(sp)
    800045b0:	e862                	sd	s8,16(sp)
    800045b2:	e466                	sd	s9,8(sp)
    int i = 0;
    800045b4:	4a01                	li	s4,0
      int n1 = n - i;
      if(n1 > max)
    800045b6:	6b85                	lui	s7,0x1
    800045b8:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800045bc:	6785                	lui	a5,0x1
    800045be:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    800045c2:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800045c4:	4c05                	li	s8,1
    800045c6:	a8ad                	j	80004640 <filewrite+0xcc>
    ret = pipewrite(f->pipe, addr, n);
    800045c8:	6908                	ld	a0,16(a0)
    800045ca:	204000ef          	jal	800047ce <pipewrite>
    800045ce:	a04d                	j	80004670 <filewrite+0xfc>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    800045d0:	02451783          	lh	a5,36(a0)
    800045d4:	03079693          	slli	a3,a5,0x30
    800045d8:	92c1                	srli	a3,a3,0x30
    800045da:	4725                	li	a4,9
    800045dc:	0ad76f63          	bltu	a4,a3,8000469a <filewrite+0x126>
    800045e0:	0792                	slli	a5,a5,0x4
    800045e2:	0001b717          	auipc	a4,0x1b
    800045e6:	50e70713          	addi	a4,a4,1294 # 8001faf0 <devsw>
    800045ea:	97ba                	add	a5,a5,a4
    800045ec:	679c                	ld	a5,8(a5)
    800045ee:	cbc5                	beqz	a5,8000469e <filewrite+0x12a>
    ret = devsw[f->major].write(1, addr, n);
    800045f0:	4505                	li	a0,1
    800045f2:	9782                	jalr	a5
    800045f4:	a8b5                	j	80004670 <filewrite+0xfc>
      if(n1 > max)
    800045f6:	2981                	sext.w	s3,s3
      begin_op();
    800045f8:	971ff0ef          	jal	80003f68 <begin_op>
      ilock(f->ip);
    800045fc:	01893503          	ld	a0,24(s2)
    80004600:	f5dfe0ef          	jal	8000355c <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004604:	874e                	mv	a4,s3
    80004606:	02092683          	lw	a3,32(s2)
    8000460a:	016a0633          	add	a2,s4,s6
    8000460e:	85e2                	mv	a1,s8
    80004610:	01893503          	ld	a0,24(s2)
    80004614:	bccff0ef          	jal	800039e0 <writei>
    80004618:	84aa                	mv	s1,a0
    8000461a:	00a05763          	blez	a0,80004628 <filewrite+0xb4>
        f->off += r;
    8000461e:	02092783          	lw	a5,32(s2)
    80004622:	9fa9                	addw	a5,a5,a0
    80004624:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004628:	01893503          	ld	a0,24(s2)
    8000462c:	fdffe0ef          	jal	8000360a <iunlock>
      end_op();
    80004630:	9a9ff0ef          	jal	80003fd8 <end_op>

      if(r != n1){
    80004634:	02999563          	bne	s3,s1,8000465e <filewrite+0xea>
        // error from writei
        break;
      }
      i += r;
    80004638:	01448a3b          	addw	s4,s1,s4
    while(i < n){
    8000463c:	015a5963          	bge	s4,s5,8000464e <filewrite+0xda>
      int n1 = n - i;
    80004640:	414a87bb          	subw	a5,s5,s4
    80004644:	89be                	mv	s3,a5
      if(n1 > max)
    80004646:	fafbd8e3          	bge	s7,a5,800045f6 <filewrite+0x82>
    8000464a:	89e6                	mv	s3,s9
    8000464c:	b76d                	j	800045f6 <filewrite+0x82>
    8000464e:	64a6                	ld	s1,72(sp)
    80004650:	79e2                	ld	s3,56(sp)
    80004652:	6be2                	ld	s7,24(sp)
    80004654:	6c42                	ld	s8,16(sp)
    80004656:	6ca2                	ld	s9,8(sp)
    80004658:	a801                	j	80004668 <filewrite+0xf4>
    int i = 0;
    8000465a:	4a01                	li	s4,0
    8000465c:	a031                	j	80004668 <filewrite+0xf4>
    8000465e:	64a6                	ld	s1,72(sp)
    80004660:	79e2                	ld	s3,56(sp)
    80004662:	6be2                	ld	s7,24(sp)
    80004664:	6c42                	ld	s8,16(sp)
    80004666:	6ca2                	ld	s9,8(sp)
    }
    ret = (i == n ? n : -1);
    80004668:	034a9d63          	bne	s5,s4,800046a2 <filewrite+0x12e>
    8000466c:	8556                	mv	a0,s5
    8000466e:	7a42                	ld	s4,48(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004670:	60e6                	ld	ra,88(sp)
    80004672:	6446                	ld	s0,80(sp)
    80004674:	6906                	ld	s2,64(sp)
    80004676:	7aa2                	ld	s5,40(sp)
    80004678:	7b02                	ld	s6,32(sp)
    8000467a:	6125                	addi	sp,sp,96
    8000467c:	8082                	ret
    8000467e:	e4a6                	sd	s1,72(sp)
    80004680:	fc4e                	sd	s3,56(sp)
    80004682:	f852                	sd	s4,48(sp)
    80004684:	ec5e                	sd	s7,24(sp)
    80004686:	e862                	sd	s8,16(sp)
    80004688:	e466                	sd	s9,8(sp)
    panic("filewrite");
    8000468a:	00003517          	auipc	a0,0x3
    8000468e:	f0e50513          	addi	a0,a0,-242 # 80007598 <etext+0x598>
    80004692:	998fc0ef          	jal	8000082a <panic>
    return -1;
    80004696:	557d                	li	a0,-1
}
    80004698:	8082                	ret
      return -1;
    8000469a:	557d                	li	a0,-1
    8000469c:	bfd1                	j	80004670 <filewrite+0xfc>
    8000469e:	557d                	li	a0,-1
    800046a0:	bfc1                	j	80004670 <filewrite+0xfc>
    ret = (i == n ? n : -1);
    800046a2:	557d                	li	a0,-1
    800046a4:	7a42                	ld	s4,48(sp)
    800046a6:	b7e9                	j	80004670 <filewrite+0xfc>

00000000800046a8 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800046a8:	7179                	addi	sp,sp,-48
    800046aa:	f406                	sd	ra,40(sp)
    800046ac:	f022                	sd	s0,32(sp)
    800046ae:	ec26                	sd	s1,24(sp)
    800046b0:	e052                	sd	s4,0(sp)
    800046b2:	1800                	addi	s0,sp,48
    800046b4:	84aa                	mv	s1,a0
    800046b6:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800046b8:	0005b023          	sd	zero,0(a1)
    800046bc:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800046c0:	c29ff0ef          	jal	800042e8 <filealloc>
    800046c4:	e088                	sd	a0,0(s1)
    800046c6:	c549                	beqz	a0,80004750 <pipealloc+0xa8>
    800046c8:	c21ff0ef          	jal	800042e8 <filealloc>
    800046cc:	00aa3023          	sd	a0,0(s4)
    800046d0:	cd25                	beqz	a0,80004748 <pipealloc+0xa0>
    800046d2:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    800046d4:	c76fc0ef          	jal	80000b4a <kalloc>
    800046d8:	892a                	mv	s2,a0
    800046da:	c12d                	beqz	a0,8000473c <pipealloc+0x94>
    800046dc:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    800046de:	4985                	li	s3,1
    800046e0:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    800046e4:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    800046e8:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    800046ec:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    800046f0:	00003597          	auipc	a1,0x3
    800046f4:	eb858593          	addi	a1,a1,-328 # 800075a8 <etext+0x5a8>
    800046f8:	cacfc0ef          	jal	80000ba4 <initlock>
  (*f0)->type = FD_PIPE;
    800046fc:	609c                	ld	a5,0(s1)
    800046fe:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004702:	609c                	ld	a5,0(s1)
    80004704:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004708:	609c                	ld	a5,0(s1)
    8000470a:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    8000470e:	609c                	ld	a5,0(s1)
    80004710:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004714:	000a3783          	ld	a5,0(s4)
    80004718:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    8000471c:	000a3783          	ld	a5,0(s4)
    80004720:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004724:	000a3783          	ld	a5,0(s4)
    80004728:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    8000472c:	000a3783          	ld	a5,0(s4)
    80004730:	0127b823          	sd	s2,16(a5)
  return 0;
    80004734:	4501                	li	a0,0
    80004736:	6942                	ld	s2,16(sp)
    80004738:	69a2                	ld	s3,8(sp)
    8000473a:	a01d                	j	80004760 <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    8000473c:	6088                	ld	a0,0(s1)
    8000473e:	c119                	beqz	a0,80004744 <pipealloc+0x9c>
    80004740:	6942                	ld	s2,16(sp)
    80004742:	a029                	j	8000474c <pipealloc+0xa4>
    80004744:	6942                	ld	s2,16(sp)
    80004746:	a029                	j	80004750 <pipealloc+0xa8>
    80004748:	6088                	ld	a0,0(s1)
    8000474a:	c10d                	beqz	a0,8000476c <pipealloc+0xc4>
    fileclose(*f0);
    8000474c:	c41ff0ef          	jal	8000438c <fileclose>
  if(*f1)
    80004750:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004754:	557d                	li	a0,-1
  if(*f1)
    80004756:	c789                	beqz	a5,80004760 <pipealloc+0xb8>
    fileclose(*f1);
    80004758:	853e                	mv	a0,a5
    8000475a:	c33ff0ef          	jal	8000438c <fileclose>
  return -1;
    8000475e:	557d                	li	a0,-1
}
    80004760:	70a2                	ld	ra,40(sp)
    80004762:	7402                	ld	s0,32(sp)
    80004764:	64e2                	ld	s1,24(sp)
    80004766:	6a02                	ld	s4,0(sp)
    80004768:	6145                	addi	sp,sp,48
    8000476a:	8082                	ret
  return -1;
    8000476c:	557d                	li	a0,-1
    8000476e:	bfcd                	j	80004760 <pipealloc+0xb8>

0000000080004770 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004770:	1101                	addi	sp,sp,-32
    80004772:	ec06                	sd	ra,24(sp)
    80004774:	e822                	sd	s0,16(sp)
    80004776:	e426                	sd	s1,8(sp)
    80004778:	e04a                	sd	s2,0(sp)
    8000477a:	1000                	addi	s0,sp,32
    8000477c:	84aa                	mv	s1,a0
    8000477e:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004780:	caefc0ef          	jal	80000c2e <acquire>
  if(writable){
    80004784:	02090763          	beqz	s2,800047b2 <pipeclose+0x42>
    pi->writeopen = 0;
    80004788:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    8000478c:	21848513          	addi	a0,s1,536
    80004790:	82ffd0ef          	jal	80001fbe <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004794:	2204a783          	lw	a5,544(s1)
    80004798:	e781                	bnez	a5,800047a0 <pipeclose+0x30>
    8000479a:	2244a783          	lw	a5,548(s1)
    8000479e:	c38d                	beqz	a5,800047c0 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char*)pi);
  } else
    release(&pi->lock);
    800047a0:	8526                	mv	a0,s1
    800047a2:	d20fc0ef          	jal	80000cc2 <release>
}
    800047a6:	60e2                	ld	ra,24(sp)
    800047a8:	6442                	ld	s0,16(sp)
    800047aa:	64a2                	ld	s1,8(sp)
    800047ac:	6902                	ld	s2,0(sp)
    800047ae:	6105                	addi	sp,sp,32
    800047b0:	8082                	ret
    pi->readopen = 0;
    800047b2:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    800047b6:	21c48513          	addi	a0,s1,540
    800047ba:	805fd0ef          	jal	80001fbe <wakeup>
    800047be:	bfd9                	j	80004794 <pipeclose+0x24>
    release(&pi->lock);
    800047c0:	8526                	mv	a0,s1
    800047c2:	d00fc0ef          	jal	80000cc2 <release>
    kfree((char*)pi);
    800047c6:	8526                	mv	a0,s1
    800047c8:	a9afc0ef          	jal	80000a62 <kfree>
    800047cc:	bfe9                	j	800047a6 <pipeclose+0x36>

00000000800047ce <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    800047ce:	7159                	addi	sp,sp,-112
    800047d0:	f486                	sd	ra,104(sp)
    800047d2:	f0a2                	sd	s0,96(sp)
    800047d4:	eca6                	sd	s1,88(sp)
    800047d6:	e8ca                	sd	s2,80(sp)
    800047d8:	e4ce                	sd	s3,72(sp)
    800047da:	e0d2                	sd	s4,64(sp)
    800047dc:	fc56                	sd	s5,56(sp)
    800047de:	1880                	addi	s0,sp,112
    800047e0:	84aa                	mv	s1,a0
    800047e2:	8aae                	mv	s5,a1
    800047e4:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    800047e6:	952fd0ef          	jal	80001938 <myproc>
    800047ea:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    800047ec:	8526                	mv	a0,s1
    800047ee:	c40fc0ef          	jal	80000c2e <acquire>
  while(i < n){
    800047f2:	0d405263          	blez	s4,800048b6 <pipewrite+0xe8>
    800047f6:	f85a                	sd	s6,48(sp)
    800047f8:	f45e                	sd	s7,40(sp)
    800047fa:	f062                	sd	s8,32(sp)
    800047fc:	ec66                	sd	s9,24(sp)
    800047fe:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004800:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004802:	f9f40c13          	addi	s8,s0,-97
    80004806:	4b85                	li	s7,1
    80004808:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    8000480a:	21848d13          	addi	s10,s1,536
      sleep(&pi->nwrite, &pi->lock);
    8000480e:	21c48c93          	addi	s9,s1,540
    80004812:	a82d                	j	8000484c <pipewrite+0x7e>
      release(&pi->lock);
    80004814:	8526                	mv	a0,s1
    80004816:	cacfc0ef          	jal	80000cc2 <release>
      return -1;
    8000481a:	597d                	li	s2,-1
    8000481c:	7b42                	ld	s6,48(sp)
    8000481e:	7ba2                	ld	s7,40(sp)
    80004820:	7c02                	ld	s8,32(sp)
    80004822:	6ce2                	ld	s9,24(sp)
    80004824:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004826:	854a                	mv	a0,s2
    80004828:	70a6                	ld	ra,104(sp)
    8000482a:	7406                	ld	s0,96(sp)
    8000482c:	64e6                	ld	s1,88(sp)
    8000482e:	6946                	ld	s2,80(sp)
    80004830:	69a6                	ld	s3,72(sp)
    80004832:	6a06                	ld	s4,64(sp)
    80004834:	7ae2                	ld	s5,56(sp)
    80004836:	6165                	addi	sp,sp,112
    80004838:	8082                	ret
      wakeup(&pi->nread);
    8000483a:	856a                	mv	a0,s10
    8000483c:	f82fd0ef          	jal	80001fbe <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004840:	85a6                	mv	a1,s1
    80004842:	8566                	mv	a0,s9
    80004844:	f2efd0ef          	jal	80001f72 <sleep>
  while(i < n){
    80004848:	05495a63          	bge	s2,s4,8000489c <pipewrite+0xce>
    if(pi->readopen == 0 || killed(pr)){
    8000484c:	2204a783          	lw	a5,544(s1)
    80004850:	d3f1                	beqz	a5,80004814 <pipewrite+0x46>
    80004852:	854e                	mv	a0,s3
    80004854:	95bfd0ef          	jal	800021ae <killed>
    80004858:	fd55                	bnez	a0,80004814 <pipewrite+0x46>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    8000485a:	2184a783          	lw	a5,536(s1)
    8000485e:	21c4a703          	lw	a4,540(s1)
    80004862:	2007879b          	addiw	a5,a5,512
    80004866:	fcf70ae3          	beq	a4,a5,8000483a <pipewrite+0x6c>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    8000486a:	86de                	mv	a3,s7
    8000486c:	01590633          	add	a2,s2,s5
    80004870:	85e2                	mv	a1,s8
    80004872:	0509b503          	ld	a0,80(s3)
    80004876:	ea7fc0ef          	jal	8000171c <copyin>
    8000487a:	05650063          	beq	a0,s6,800048ba <pipewrite+0xec>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    8000487e:	21c4a783          	lw	a5,540(s1)
    80004882:	0017871b          	addiw	a4,a5,1
    80004886:	20e4ae23          	sw	a4,540(s1)
    8000488a:	1ff7f793          	andi	a5,a5,511
    8000488e:	97a6                	add	a5,a5,s1
    80004890:	f9f44703          	lbu	a4,-97(s0)
    80004894:	00e78c23          	sb	a4,24(a5)
      i++;
    80004898:	2905                	addiw	s2,s2,1
    8000489a:	b77d                	j	80004848 <pipewrite+0x7a>
    8000489c:	7b42                	ld	s6,48(sp)
    8000489e:	7ba2                	ld	s7,40(sp)
    800048a0:	7c02                	ld	s8,32(sp)
    800048a2:	6ce2                	ld	s9,24(sp)
    800048a4:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    800048a6:	21848513          	addi	a0,s1,536
    800048aa:	f14fd0ef          	jal	80001fbe <wakeup>
  release(&pi->lock);
    800048ae:	8526                	mv	a0,s1
    800048b0:	c12fc0ef          	jal	80000cc2 <release>
  return i;
    800048b4:	bf8d                	j	80004826 <pipewrite+0x58>
  int i = 0;
    800048b6:	4901                	li	s2,0
    800048b8:	b7fd                	j	800048a6 <pipewrite+0xd8>
    800048ba:	7b42                	ld	s6,48(sp)
    800048bc:	7ba2                	ld	s7,40(sp)
    800048be:	7c02                	ld	s8,32(sp)
    800048c0:	6ce2                	ld	s9,24(sp)
    800048c2:	6d42                	ld	s10,16(sp)
    800048c4:	b7cd                	j	800048a6 <pipewrite+0xd8>

00000000800048c6 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    800048c6:	711d                	addi	sp,sp,-96
    800048c8:	ec86                	sd	ra,88(sp)
    800048ca:	e8a2                	sd	s0,80(sp)
    800048cc:	e4a6                	sd	s1,72(sp)
    800048ce:	e0ca                	sd	s2,64(sp)
    800048d0:	fc4e                	sd	s3,56(sp)
    800048d2:	f852                	sd	s4,48(sp)
    800048d4:	f456                	sd	s5,40(sp)
    800048d6:	1080                	addi	s0,sp,96
    800048d8:	84aa                	mv	s1,a0
    800048da:	892e                	mv	s2,a1
    800048dc:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    800048de:	85afd0ef          	jal	80001938 <myproc>
    800048e2:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    800048e4:	8526                	mv	a0,s1
    800048e6:	b48fc0ef          	jal	80000c2e <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800048ea:	2184a703          	lw	a4,536(s1)
    800048ee:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800048f2:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800048f6:	02f71763          	bne	a4,a5,80004924 <piperead+0x5e>
    800048fa:	2244a783          	lw	a5,548(s1)
    800048fe:	cf85                	beqz	a5,80004936 <piperead+0x70>
    if(killed(pr)){
    80004900:	8552                	mv	a0,s4
    80004902:	8adfd0ef          	jal	800021ae <killed>
    80004906:	e11d                	bnez	a0,8000492c <piperead+0x66>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004908:	85a6                	mv	a1,s1
    8000490a:	854e                	mv	a0,s3
    8000490c:	e66fd0ef          	jal	80001f72 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004910:	2184a703          	lw	a4,536(s1)
    80004914:	21c4a783          	lw	a5,540(s1)
    80004918:	fef701e3          	beq	a4,a5,800048fa <piperead+0x34>
    8000491c:	f05a                	sd	s6,32(sp)
    8000491e:	ec5e                	sd	s7,24(sp)
    80004920:	e862                	sd	s8,16(sp)
    80004922:	a829                	j	8000493c <piperead+0x76>
    80004924:	f05a                	sd	s6,32(sp)
    80004926:	ec5e                	sd	s7,24(sp)
    80004928:	e862                	sd	s8,16(sp)
    8000492a:	a809                	j	8000493c <piperead+0x76>
      release(&pi->lock);
    8000492c:	8526                	mv	a0,s1
    8000492e:	b94fc0ef          	jal	80000cc2 <release>
      return -1;
    80004932:	59fd                	li	s3,-1
    80004934:	a0a5                	j	8000499c <piperead+0xd6>
    80004936:	f05a                	sd	s6,32(sp)
    80004938:	ec5e                	sd	s7,24(sp)
    8000493a:	e862                	sd	s8,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000493c:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    8000493e:	faf40c13          	addi	s8,s0,-81
    80004942:	4b85                	li	s7,1
    80004944:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004946:	05505163          	blez	s5,80004988 <piperead+0xc2>
    if(pi->nread == pi->nwrite)
    8000494a:	2184a783          	lw	a5,536(s1)
    8000494e:	21c4a703          	lw	a4,540(s1)
    80004952:	02f70b63          	beq	a4,a5,80004988 <piperead+0xc2>
    ch = pi->data[pi->nread % PIPESIZE];
    80004956:	1ff7f793          	andi	a5,a5,511
    8000495a:	97a6                	add	a5,a5,s1
    8000495c:	0187c783          	lbu	a5,24(a5)
    80004960:	faf407a3          	sb	a5,-81(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    80004964:	86de                	mv	a3,s7
    80004966:	8662                	mv	a2,s8
    80004968:	85ca                	mv	a1,s2
    8000496a:	050a3503          	ld	a0,80(s4)
    8000496e:	cf1fc0ef          	jal	8000165e <copyout>
    80004972:	03650f63          	beq	a0,s6,800049b0 <piperead+0xea>
      if(i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004976:	2184a783          	lw	a5,536(s1)
    8000497a:	2785                	addiw	a5,a5,1
    8000497c:	20f4ac23          	sw	a5,536(s1)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004980:	2985                	addiw	s3,s3,1
    80004982:	0905                	addi	s2,s2,1
    80004984:	fd3a93e3          	bne	s5,s3,8000494a <piperead+0x84>
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004988:	21c48513          	addi	a0,s1,540
    8000498c:	e32fd0ef          	jal	80001fbe <wakeup>
  release(&pi->lock);
    80004990:	8526                	mv	a0,s1
    80004992:	b30fc0ef          	jal	80000cc2 <release>
    80004996:	7b02                	ld	s6,32(sp)
    80004998:	6be2                	ld	s7,24(sp)
    8000499a:	6c42                	ld	s8,16(sp)
  return i;
}
    8000499c:	854e                	mv	a0,s3
    8000499e:	60e6                	ld	ra,88(sp)
    800049a0:	6446                	ld	s0,80(sp)
    800049a2:	64a6                	ld	s1,72(sp)
    800049a4:	6906                	ld	s2,64(sp)
    800049a6:	79e2                	ld	s3,56(sp)
    800049a8:	7a42                	ld	s4,48(sp)
    800049aa:	7aa2                	ld	s5,40(sp)
    800049ac:	6125                	addi	sp,sp,96
    800049ae:	8082                	ret
      if(i == 0)
    800049b0:	fc099ce3          	bnez	s3,80004988 <piperead+0xc2>
        i = -1;
    800049b4:	89aa                	mv	s3,a0
    800049b6:	bfc9                	j	80004988 <piperead+0xc2>

00000000800049b8 <flags2perm>:

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    800049b8:	1141                	addi	sp,sp,-16
    800049ba:	e406                	sd	ra,8(sp)
    800049bc:	e022                	sd	s0,0(sp)
    800049be:	0800                	addi	s0,sp,16
    800049c0:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    800049c2:	0035151b          	slliw	a0,a0,0x3
    800049c6:	8921                	andi	a0,a0,8
      perm = PTE_X;
    if(flags & 0x2)
    800049c8:	8b89                	andi	a5,a5,2
    800049ca:	c399                	beqz	a5,800049d0 <flags2perm+0x18>
      perm |= PTE_W;
    800049cc:	00456513          	ori	a0,a0,4
    return perm;
}
    800049d0:	60a2                	ld	ra,8(sp)
    800049d2:	6402                	ld	s0,0(sp)
    800049d4:	0141                	addi	sp,sp,16
    800049d6:	8082                	ret

00000000800049d8 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    800049d8:	dd010113          	addi	sp,sp,-560
    800049dc:	22113423          	sd	ra,552(sp)
    800049e0:	22813023          	sd	s0,544(sp)
    800049e4:	20913c23          	sd	s1,536(sp)
    800049e8:	21213823          	sd	s2,528(sp)
    800049ec:	1c00                	addi	s0,sp,560
    800049ee:	892a                	mv	s2,a0
    800049f0:	dea43023          	sd	a0,-544(s0)
    800049f4:	deb43823          	sd	a1,-528(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    800049f8:	f41fc0ef          	jal	80001938 <myproc>
    800049fc:	84aa                	mv	s1,a0

  begin_op();
    800049fe:	d6aff0ef          	jal	80003f68 <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    80004a02:	854a                	mv	a0,s2
    80004a04:	b86ff0ef          	jal	80003d8a <namei>
    80004a08:	cd31                	beqz	a0,80004a64 <kexec+0x8c>
    80004a0a:	21413023          	sd	s4,512(sp)
    80004a0e:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004a10:	b4dfe0ef          	jal	8000355c <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004a14:	04000713          	li	a4,64
    80004a18:	4681                	li	a3,0
    80004a1a:	e5040613          	addi	a2,s0,-432
    80004a1e:	4581                	li	a1,0
    80004a20:	8552                	mv	a0,s4
    80004a22:	ecdfe0ef          	jal	800038ee <readi>
    80004a26:	04000793          	li	a5,64
    80004a2a:	00f51a63          	bne	a0,a5,80004a3e <kexec+0x66>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    80004a2e:	e5042703          	lw	a4,-432(s0)
    80004a32:	464c47b7          	lui	a5,0x464c4
    80004a36:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004a3a:	02f70963          	beq	a4,a5,80004a6c <kexec+0x94>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004a3e:	8552                	mv	a0,s4
    80004a40:	d29fe0ef          	jal	80003768 <iunlockput>
    end_op();
    80004a44:	d94ff0ef          	jal	80003fd8 <end_op>
  }
  return -1;
    80004a48:	557d                	li	a0,-1
    80004a4a:	20013a03          	ld	s4,512(sp)
}
    80004a4e:	22813083          	ld	ra,552(sp)
    80004a52:	22013403          	ld	s0,544(sp)
    80004a56:	21813483          	ld	s1,536(sp)
    80004a5a:	21013903          	ld	s2,528(sp)
    80004a5e:	23010113          	addi	sp,sp,560
    80004a62:	8082                	ret
    end_op();
    80004a64:	d74ff0ef          	jal	80003fd8 <end_op>
    return -1;
    80004a68:	557d                	li	a0,-1
    80004a6a:	b7d5                	j	80004a4e <kexec+0x76>
    80004a6c:	fbda                	sd	s6,496(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    80004a6e:	8526                	mv	a0,s1
    80004a70:	fd3fc0ef          	jal	80001a42 <proc_pagetable>
    80004a74:	8b2a                	mv	s6,a0
    80004a76:	2a050563          	beqz	a0,80004d20 <kexec+0x348>
    80004a7a:	21313423          	sd	s3,520(sp)
    80004a7e:	ffd6                	sd	s5,504(sp)
    80004a80:	f7de                	sd	s7,488(sp)
    80004a82:	f3e2                	sd	s8,480(sp)
    80004a84:	efe6                	sd	s9,472(sp)
    80004a86:	ebea                	sd	s10,464(sp)
    80004a88:	e7ee                	sd	s11,456(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004a8a:	e8845783          	lhu	a5,-376(s0)
    80004a8e:	0e078963          	beqz	a5,80004b80 <kexec+0x1a8>
    80004a92:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004a96:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004a98:	4d01                	li	s10,0
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004a9a:	03800d93          	li	s11,56
    if(ph.vaddr % PGSIZE != 0)
    80004a9e:	6c85                	lui	s9,0x1
    80004aa0:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004aa4:	dcf43c23          	sd	a5,-552(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    80004aa8:	6a85                	lui	s5,0x1
    80004aaa:	a085                	j	80004b0a <kexec+0x132>
      panic("loadseg: address should exist");
    80004aac:	00003517          	auipc	a0,0x3
    80004ab0:	b0450513          	addi	a0,a0,-1276 # 800075b0 <etext+0x5b0>
    80004ab4:	d77fb0ef          	jal	8000082a <panic>
    if(sz - i < PGSIZE)
    80004ab8:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80004aba:	874a                	mv	a4,s2
    80004abc:	009b86bb          	addw	a3,s7,s1
    80004ac0:	4581                	li	a1,0
    80004ac2:	8552                	mv	a0,s4
    80004ac4:	e2bfe0ef          	jal	800038ee <readi>
    80004ac8:	26a91063          	bne	s2,a0,80004d28 <kexec+0x350>
  for(i = 0; i < sz; i += PGSIZE){
    80004acc:	009a84bb          	addw	s1,s5,s1
    80004ad0:	0334f263          	bgeu	s1,s3,80004af4 <kexec+0x11c>
    pa = walkaddr(pagetable, va + i);
    80004ad4:	02049593          	slli	a1,s1,0x20
    80004ad8:	9181                	srli	a1,a1,0x20
    80004ada:	95e2                	add	a1,a1,s8
    80004adc:	855a                	mv	a0,s6
    80004ade:	d52fc0ef          	jal	80001030 <walkaddr>
    80004ae2:	862a                	mv	a2,a0
    if(pa == 0)
    80004ae4:	d561                	beqz	a0,80004aac <kexec+0xd4>
    if(sz - i < PGSIZE)
    80004ae6:	409987bb          	subw	a5,s3,s1
    80004aea:	893e                	mv	s2,a5
    80004aec:	fcfcf6e3          	bgeu	s9,a5,80004ab8 <kexec+0xe0>
    80004af0:	8956                	mv	s2,s5
    80004af2:	b7d9                	j	80004ab8 <kexec+0xe0>
    sz = sz1;
    80004af4:	de843903          	ld	s2,-536(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004af8:	2d05                	addiw	s10,s10,1
    80004afa:	df843783          	ld	a5,-520(s0)
    80004afe:	0387869b          	addiw	a3,a5,56
    80004b02:	e8845783          	lhu	a5,-376(s0)
    80004b06:	06fd5e63          	bge	s10,a5,80004b82 <kexec+0x1aa>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004b0a:	ded43c23          	sd	a3,-520(s0)
    80004b0e:	876e                	mv	a4,s11
    80004b10:	e1840613          	addi	a2,s0,-488
    80004b14:	4581                	li	a1,0
    80004b16:	8552                	mv	a0,s4
    80004b18:	dd7fe0ef          	jal	800038ee <readi>
    80004b1c:	21b51463          	bne	a0,s11,80004d24 <kexec+0x34c>
    if(ph.type != ELF_PROG_LOAD)
    80004b20:	e1842783          	lw	a5,-488(s0)
    80004b24:	4705                	li	a4,1
    80004b26:	fce799e3          	bne	a5,a4,80004af8 <kexec+0x120>
    if(ph.memsz < ph.filesz)
    80004b2a:	e4043483          	ld	s1,-448(s0)
    80004b2e:	e3843783          	ld	a5,-456(s0)
    80004b32:	20f4ea63          	bltu	s1,a5,80004d46 <kexec+0x36e>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80004b36:	e2843783          	ld	a5,-472(s0)
    80004b3a:	94be                	add	s1,s1,a5
    80004b3c:	20f4e863          	bltu	s1,a5,80004d4c <kexec+0x374>
    if(ph.vaddr % PGSIZE != 0)
    80004b40:	dd843703          	ld	a4,-552(s0)
    80004b44:	8ff9                	and	a5,a5,a4
    80004b46:	20079663          	bnez	a5,80004d52 <kexec+0x37a>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80004b4a:	e1c42503          	lw	a0,-484(s0)
    80004b4e:	e6bff0ef          	jal	800049b8 <flags2perm>
    80004b52:	86aa                	mv	a3,a0
    80004b54:	8626                	mv	a2,s1
    80004b56:	85ca                	mv	a1,s2
    80004b58:	855a                	mv	a0,s6
    80004b5a:	facfc0ef          	jal	80001306 <uvmalloc>
    80004b5e:	dea43423          	sd	a0,-536(s0)
    80004b62:	1e050b63          	beqz	a0,80004d58 <kexec+0x380>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004b66:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80004b6a:	00098863          	beqz	s3,80004b7a <kexec+0x1a2>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004b6e:	e2843c03          	ld	s8,-472(s0)
    80004b72:	e2042b83          	lw	s7,-480(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80004b76:	4481                	li	s1,0
    80004b78:	bfb1                	j	80004ad4 <kexec+0xfc>
    sz = sz1;
    80004b7a:	de843903          	ld	s2,-536(s0)
    80004b7e:	bfad                	j	80004af8 <kexec+0x120>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004b80:	4901                	li	s2,0
  iunlockput(ip);
    80004b82:	8552                	mv	a0,s4
    80004b84:	be5fe0ef          	jal	80003768 <iunlockput>
  end_op();
    80004b88:	c50ff0ef          	jal	80003fd8 <end_op>
  p = myproc();
    80004b8c:	dadfc0ef          	jal	80001938 <myproc>
    80004b90:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80004b92:	04853d03          	ld	s10,72(a0)
  sz = PGROUNDUP(sz);
    80004b96:	6985                	lui	s3,0x1
    80004b98:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    80004b9a:	99ca                	add	s3,s3,s2
    80004b9c:	77fd                	lui	a5,0xfffff
    80004b9e:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    80004ba2:	4691                	li	a3,4
    80004ba4:	6609                	lui	a2,0x2
    80004ba6:	964e                	add	a2,a2,s3
    80004ba8:	85ce                	mv	a1,s3
    80004baa:	855a                	mv	a0,s6
    80004bac:	f5afc0ef          	jal	80001306 <uvmalloc>
    80004bb0:	8a2a                	mv	s4,a0
    80004bb2:	e115                	bnez	a0,80004bd6 <kexec+0x1fe>
    proc_freepagetable(pagetable, sz);
    80004bb4:	85ce                	mv	a1,s3
    80004bb6:	855a                	mv	a0,s6
    80004bb8:	f0ffc0ef          	jal	80001ac6 <proc_freepagetable>
  return -1;
    80004bbc:	557d                	li	a0,-1
    80004bbe:	20813983          	ld	s3,520(sp)
    80004bc2:	20013a03          	ld	s4,512(sp)
    80004bc6:	7afe                	ld	s5,504(sp)
    80004bc8:	7b5e                	ld	s6,496(sp)
    80004bca:	7bbe                	ld	s7,488(sp)
    80004bcc:	7c1e                	ld	s8,480(sp)
    80004bce:	6cfe                	ld	s9,472(sp)
    80004bd0:	6d5e                	ld	s10,464(sp)
    80004bd2:	6dbe                	ld	s11,456(sp)
    80004bd4:	bdad                	j	80004a4e <kexec+0x76>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    80004bd6:	75f9                	lui	a1,0xffffe
    80004bd8:	95aa                	add	a1,a1,a0
    80004bda:	855a                	mv	a0,s6
    80004bdc:	8fdfc0ef          	jal	800014d8 <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    80004be0:	800a0b93          	addi	s7,s4,-2048
    80004be4:	800b8b93          	addi	s7,s7,-2048
  for(argc = 0; argv[argc]; argc++) {
    80004be8:	df043783          	ld	a5,-528(s0)
    80004bec:	6388                	ld	a0,0(a5)
  sp = sz;
    80004bee:	8952                	mv	s2,s4
  for(argc = 0; argv[argc]; argc++) {
    80004bf0:	4481                	li	s1,0
    ustack[argc] = sp;
    80004bf2:	e9040c93          	addi	s9,s0,-368
    if(argc >= MAXARG)
    80004bf6:	02000c13          	li	s8,32
  for(argc = 0; argv[argc]; argc++) {
    80004bfa:	cd21                	beqz	a0,80004c52 <kexec+0x27a>
    sp -= strlen(argv[argc]) + 1;
    80004bfc:	a8cfc0ef          	jal	80000e88 <strlen>
    80004c00:	0015079b          	addiw	a5,a0,1
    80004c04:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004c08:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80004c0c:	15796963          	bltu	s2,s7,80004d5e <kexec+0x386>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004c10:	df043d83          	ld	s11,-528(s0)
    80004c14:	000db983          	ld	s3,0(s11)
    80004c18:	854e                	mv	a0,s3
    80004c1a:	a6efc0ef          	jal	80000e88 <strlen>
    80004c1e:	0015069b          	addiw	a3,a0,1
    80004c22:	864e                	mv	a2,s3
    80004c24:	85ca                	mv	a1,s2
    80004c26:	855a                	mv	a0,s6
    80004c28:	a37fc0ef          	jal	8000165e <copyout>
    80004c2c:	12054b63          	bltz	a0,80004d62 <kexec+0x38a>
    ustack[argc] = sp;
    80004c30:	00349793          	slli	a5,s1,0x3
    80004c34:	97e6                	add	a5,a5,s9
    80004c36:	0127b023          	sd	s2,0(a5) # fffffffffffff000 <end+0xffffffff7e693350>
  for(argc = 0; argv[argc]; argc++) {
    80004c3a:	0485                	addi	s1,s1,1
    80004c3c:	008d8793          	addi	a5,s11,8
    80004c40:	def43823          	sd	a5,-528(s0)
    80004c44:	008db503          	ld	a0,8(s11)
    80004c48:	c509                	beqz	a0,80004c52 <kexec+0x27a>
    if(argc >= MAXARG)
    80004c4a:	fb8499e3          	bne	s1,s8,80004bfc <kexec+0x224>
  sz = sz1;
    80004c4e:	89d2                	mv	s3,s4
    80004c50:	b795                	j	80004bb4 <kexec+0x1dc>
  ustack[argc] = 0;
    80004c52:	00349793          	slli	a5,s1,0x3
    80004c56:	f9078793          	addi	a5,a5,-112
    80004c5a:	97a2                	add	a5,a5,s0
    80004c5c:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004c60:	00349693          	slli	a3,s1,0x3
    80004c64:	06a1                	addi	a3,a3,8
    80004c66:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004c6a:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80004c6e:	89d2                	mv	s3,s4
  if(sp < stackbase)
    80004c70:	f57962e3          	bltu	s2,s7,80004bb4 <kexec+0x1dc>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004c74:	e9040613          	addi	a2,s0,-368
    80004c78:	85ca                	mv	a1,s2
    80004c7a:	855a                	mv	a0,s6
    80004c7c:	9e3fc0ef          	jal	8000165e <copyout>
    80004c80:	f2054ae3          	bltz	a0,80004bb4 <kexec+0x1dc>
  p->trapframe->a1 = sp;
    80004c84:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    80004c88:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80004c8c:	de043783          	ld	a5,-544(s0)
    80004c90:	0007c703          	lbu	a4,0(a5)
    80004c94:	cf11                	beqz	a4,80004cb0 <kexec+0x2d8>
    80004c96:	0785                	addi	a5,a5,1
    if(*s == '/')
    80004c98:	02f00693          	li	a3,47
    80004c9c:	a029                	j	80004ca6 <kexec+0x2ce>
  for(last=s=path; *s; s++)
    80004c9e:	0785                	addi	a5,a5,1
    80004ca0:	fff7c703          	lbu	a4,-1(a5)
    80004ca4:	c711                	beqz	a4,80004cb0 <kexec+0x2d8>
    if(*s == '/')
    80004ca6:	fed71ce3          	bne	a4,a3,80004c9e <kexec+0x2c6>
      last = s+1;
    80004caa:	def43023          	sd	a5,-544(s0)
    80004cae:	bfc5                	j	80004c9e <kexec+0x2c6>
  safestrcpy(oldname, p->name, sizeof(oldname));
    80004cb0:	158a8993          	addi	s3,s5,344
    80004cb4:	e0840b93          	addi	s7,s0,-504
    80004cb8:	4641                	li	a2,16
    80004cba:	85ce                	mv	a1,s3
    80004cbc:	855e                	mv	a0,s7
    80004cbe:	994fc0ef          	jal	80000e52 <safestrcpy>
  safestrcpy(p->name, last, sizeof(p->name));
    80004cc2:	4641                	li	a2,16
    80004cc4:	de043583          	ld	a1,-544(s0)
    80004cc8:	854e                	mv	a0,s3
    80004cca:	988fc0ef          	jal	80000e52 <safestrcpy>
  log_fork(p->pid, oldname, p->pid, p->name, r_cycle()); // Modifications by Z. Liu and Y. Wang, 2025
    80004cce:	030aa503          	lw	a0,48(s5)
  asm volatile("csrr %0, cycle" : "=r" (x));
    80004cd2:	c0002773          	rdcycle	a4
    80004cd6:	86ce                	mv	a3,s3
    80004cd8:	862a                	mv	a2,a0
    80004cda:	85de                	mv	a1,s7
    80004cdc:	106010ef          	jal	80005de2 <log_fork>
  oldpagetable = p->pagetable;
    80004ce0:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80004ce4:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    80004ce8:	054ab423          	sd	s4,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = ulib.c:start()
    80004cec:	058ab783          	ld	a5,88(s5)
    80004cf0:	e6843703          	ld	a4,-408(s0)
    80004cf4:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004cf6:	058ab783          	ld	a5,88(s5)
    80004cfa:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004cfe:	85ea                	mv	a1,s10
    80004d00:	dc7fc0ef          	jal	80001ac6 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004d04:	0004851b          	sext.w	a0,s1
    80004d08:	20813983          	ld	s3,520(sp)
    80004d0c:	20013a03          	ld	s4,512(sp)
    80004d10:	7afe                	ld	s5,504(sp)
    80004d12:	7b5e                	ld	s6,496(sp)
    80004d14:	7bbe                	ld	s7,488(sp)
    80004d16:	7c1e                	ld	s8,480(sp)
    80004d18:	6cfe                	ld	s9,472(sp)
    80004d1a:	6d5e                	ld	s10,464(sp)
    80004d1c:	6dbe                	ld	s11,456(sp)
    80004d1e:	bb05                	j	80004a4e <kexec+0x76>
    80004d20:	7b5e                	ld	s6,496(sp)
    80004d22:	bb31                	j	80004a3e <kexec+0x66>
    80004d24:	df243423          	sd	s2,-536(s0)
    proc_freepagetable(pagetable, sz);
    80004d28:	de843583          	ld	a1,-536(s0)
    80004d2c:	855a                	mv	a0,s6
    80004d2e:	d99fc0ef          	jal	80001ac6 <proc_freepagetable>
  if(ip){
    80004d32:	20813983          	ld	s3,520(sp)
    80004d36:	7afe                	ld	s5,504(sp)
    80004d38:	7b5e                	ld	s6,496(sp)
    80004d3a:	7bbe                	ld	s7,488(sp)
    80004d3c:	7c1e                	ld	s8,480(sp)
    80004d3e:	6cfe                	ld	s9,472(sp)
    80004d40:	6d5e                	ld	s10,464(sp)
    80004d42:	6dbe                	ld	s11,456(sp)
    80004d44:	b9ed                	j	80004a3e <kexec+0x66>
    80004d46:	df243423          	sd	s2,-536(s0)
    80004d4a:	bff9                	j	80004d28 <kexec+0x350>
    80004d4c:	df243423          	sd	s2,-536(s0)
    80004d50:	bfe1                	j	80004d28 <kexec+0x350>
    80004d52:	df243423          	sd	s2,-536(s0)
    80004d56:	bfc9                	j	80004d28 <kexec+0x350>
    80004d58:	df243423          	sd	s2,-536(s0)
    80004d5c:	b7f1                	j	80004d28 <kexec+0x350>
  sz = sz1;
    80004d5e:	89d2                	mv	s3,s4
    80004d60:	bd91                	j	80004bb4 <kexec+0x1dc>
    80004d62:	89d2                	mv	s3,s4
    80004d64:	bd81                	j	80004bb4 <kexec+0x1dc>

0000000080004d66 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004d66:	7179                	addi	sp,sp,-48
    80004d68:	f406                	sd	ra,40(sp)
    80004d6a:	f022                	sd	s0,32(sp)
    80004d6c:	ec26                	sd	s1,24(sp)
    80004d6e:	e84a                	sd	s2,16(sp)
    80004d70:	1800                	addi	s0,sp,48
    80004d72:	892e                	mv	s2,a1
    80004d74:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004d76:	fdc40593          	addi	a1,s0,-36
    80004d7a:	b05fd0ef          	jal	8000287e <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004d7e:	fdc42703          	lw	a4,-36(s0)
    80004d82:	47bd                	li	a5,15
    80004d84:	02e7ea63          	bltu	a5,a4,80004db8 <argfd+0x52>
    80004d88:	bb1fc0ef          	jal	80001938 <myproc>
    80004d8c:	fdc42703          	lw	a4,-36(s0)
    80004d90:	00371793          	slli	a5,a4,0x3
    80004d94:	0d078793          	addi	a5,a5,208
    80004d98:	953e                	add	a0,a0,a5
    80004d9a:	611c                	ld	a5,0(a0)
    80004d9c:	c385                	beqz	a5,80004dbc <argfd+0x56>
    return -1;
  if(pfd)
    80004d9e:	00090463          	beqz	s2,80004da6 <argfd+0x40>
    *pfd = fd;
    80004da2:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004da6:	4501                	li	a0,0
  if(pf)
    80004da8:	c091                	beqz	s1,80004dac <argfd+0x46>
    *pf = f;
    80004daa:	e09c                	sd	a5,0(s1)
}
    80004dac:	70a2                	ld	ra,40(sp)
    80004dae:	7402                	ld	s0,32(sp)
    80004db0:	64e2                	ld	s1,24(sp)
    80004db2:	6942                	ld	s2,16(sp)
    80004db4:	6145                	addi	sp,sp,48
    80004db6:	8082                	ret
    return -1;
    80004db8:	557d                	li	a0,-1
    80004dba:	bfcd                	j	80004dac <argfd+0x46>
    80004dbc:	557d                	li	a0,-1
    80004dbe:	b7fd                	j	80004dac <argfd+0x46>

0000000080004dc0 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004dc0:	1101                	addi	sp,sp,-32
    80004dc2:	ec06                	sd	ra,24(sp)
    80004dc4:	e822                	sd	s0,16(sp)
    80004dc6:	e426                	sd	s1,8(sp)
    80004dc8:	1000                	addi	s0,sp,32
    80004dca:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004dcc:	b6dfc0ef          	jal	80001938 <myproc>
    80004dd0:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004dd2:	0d050793          	addi	a5,a0,208
    80004dd6:	4501                	li	a0,0
    80004dd8:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004dda:	6398                	ld	a4,0(a5)
    80004ddc:	cb19                	beqz	a4,80004df2 <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80004dde:	2505                	addiw	a0,a0,1
    80004de0:	07a1                	addi	a5,a5,8
    80004de2:	fed51ce3          	bne	a0,a3,80004dda <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004de6:	557d                	li	a0,-1
}
    80004de8:	60e2                	ld	ra,24(sp)
    80004dea:	6442                	ld	s0,16(sp)
    80004dec:	64a2                	ld	s1,8(sp)
    80004dee:	6105                	addi	sp,sp,32
    80004df0:	8082                	ret
      p->ofile[fd] = f;
    80004df2:	00351793          	slli	a5,a0,0x3
    80004df6:	0d078793          	addi	a5,a5,208
    80004dfa:	963e                	add	a2,a2,a5
    80004dfc:	e204                	sd	s1,0(a2)
      return fd;
    80004dfe:	b7ed                	j	80004de8 <fdalloc+0x28>

0000000080004e00 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80004e00:	715d                	addi	sp,sp,-80
    80004e02:	e486                	sd	ra,72(sp)
    80004e04:	e0a2                	sd	s0,64(sp)
    80004e06:	fc26                	sd	s1,56(sp)
    80004e08:	f84a                	sd	s2,48(sp)
    80004e0a:	f44e                	sd	s3,40(sp)
    80004e0c:	f052                	sd	s4,32(sp)
    80004e0e:	ec56                	sd	s5,24(sp)
    80004e10:	e85a                	sd	s6,16(sp)
    80004e12:	0880                	addi	s0,sp,80
    80004e14:	892e                	mv	s2,a1
    80004e16:	8a2e                	mv	s4,a1
    80004e18:	8ab2                	mv	s5,a2
    80004e1a:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004e1c:	fb040593          	addi	a1,s0,-80
    80004e20:	f85fe0ef          	jal	80003da4 <nameiparent>
    80004e24:	84aa                	mv	s1,a0
    80004e26:	10050763          	beqz	a0,80004f34 <create+0x134>
    return 0;

  ilock(dp);
    80004e2a:	f32fe0ef          	jal	8000355c <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004e2e:	4601                	li	a2,0
    80004e30:	fb040593          	addi	a1,s0,-80
    80004e34:	8526                	mv	a0,s1
    80004e36:	cc1fe0ef          	jal	80003af6 <dirlookup>
    80004e3a:	89aa                	mv	s3,a0
    80004e3c:	c131                	beqz	a0,80004e80 <create+0x80>
    iunlockput(dp);
    80004e3e:	8526                	mv	a0,s1
    80004e40:	929fe0ef          	jal	80003768 <iunlockput>
    ilock(ip);
    80004e44:	854e                	mv	a0,s3
    80004e46:	f16fe0ef          	jal	8000355c <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004e4a:	4789                	li	a5,2
    80004e4c:	02f91563          	bne	s2,a5,80004e76 <create+0x76>
    80004e50:	0449d783          	lhu	a5,68(s3)
    80004e54:	37f9                	addiw	a5,a5,-2
    80004e56:	17c2                	slli	a5,a5,0x30
    80004e58:	93c1                	srli	a5,a5,0x30
    80004e5a:	4705                	li	a4,1
    80004e5c:	00f76d63          	bltu	a4,a5,80004e76 <create+0x76>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004e60:	854e                	mv	a0,s3
    80004e62:	60a6                	ld	ra,72(sp)
    80004e64:	6406                	ld	s0,64(sp)
    80004e66:	74e2                	ld	s1,56(sp)
    80004e68:	7942                	ld	s2,48(sp)
    80004e6a:	79a2                	ld	s3,40(sp)
    80004e6c:	7a02                	ld	s4,32(sp)
    80004e6e:	6ae2                	ld	s5,24(sp)
    80004e70:	6b42                	ld	s6,16(sp)
    80004e72:	6161                	addi	sp,sp,80
    80004e74:	8082                	ret
    iunlockput(ip);
    80004e76:	854e                	mv	a0,s3
    80004e78:	8f1fe0ef          	jal	80003768 <iunlockput>
    return 0;
    80004e7c:	4981                	li	s3,0
    80004e7e:	b7cd                	j	80004e60 <create+0x60>
  if((ip = ialloc(dp->dev, type)) == 0){
    80004e80:	85ca                	mv	a1,s2
    80004e82:	4088                	lw	a0,0(s1)
    80004e84:	d68fe0ef          	jal	800033ec <ialloc>
    80004e88:	892a                	mv	s2,a0
    80004e8a:	cd15                	beqz	a0,80004ec6 <create+0xc6>
  ilock(ip);
    80004e8c:	ed0fe0ef          	jal	8000355c <ilock>
  ip->major = major;
    80004e90:	05591323          	sh	s5,70(s2)
  ip->minor = minor;
    80004e94:	05691423          	sh	s6,72(s2)
  ip->nlink = 1;
    80004e98:	4785                	li	a5,1
    80004e9a:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004e9e:	854a                	mv	a0,s2
    80004ea0:	e08fe0ef          	jal	800034a8 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004ea4:	4705                	li	a4,1
    80004ea6:	02ea0463          	beq	s4,a4,80004ece <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80004eaa:	00492603          	lw	a2,4(s2)
    80004eae:	fb040593          	addi	a1,s0,-80
    80004eb2:	8526                	mv	a0,s1
    80004eb4:	e2dfe0ef          	jal	80003ce0 <dirlink>
    80004eb8:	06054263          	bltz	a0,80004f1c <create+0x11c>
  iunlockput(dp);
    80004ebc:	8526                	mv	a0,s1
    80004ebe:	8abfe0ef          	jal	80003768 <iunlockput>
  return ip;
    80004ec2:	89ca                	mv	s3,s2
    80004ec4:	bf71                	j	80004e60 <create+0x60>
    iunlockput(dp);
    80004ec6:	8526                	mv	a0,s1
    80004ec8:	8a1fe0ef          	jal	80003768 <iunlockput>
    return 0;
    80004ecc:	bf51                	j	80004e60 <create+0x60>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004ece:	00492603          	lw	a2,4(s2)
    80004ed2:	00002597          	auipc	a1,0x2
    80004ed6:	6fe58593          	addi	a1,a1,1790 # 800075d0 <etext+0x5d0>
    80004eda:	854a                	mv	a0,s2
    80004edc:	e05fe0ef          	jal	80003ce0 <dirlink>
    80004ee0:	02054e63          	bltz	a0,80004f1c <create+0x11c>
    80004ee4:	40d0                	lw	a2,4(s1)
    80004ee6:	00002597          	auipc	a1,0x2
    80004eea:	6f258593          	addi	a1,a1,1778 # 800075d8 <etext+0x5d8>
    80004eee:	854a                	mv	a0,s2
    80004ef0:	df1fe0ef          	jal	80003ce0 <dirlink>
    80004ef4:	02054463          	bltz	a0,80004f1c <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80004ef8:	00492603          	lw	a2,4(s2)
    80004efc:	fb040593          	addi	a1,s0,-80
    80004f00:	8526                	mv	a0,s1
    80004f02:	ddffe0ef          	jal	80003ce0 <dirlink>
    80004f06:	00054b63          	bltz	a0,80004f1c <create+0x11c>
    dp->nlink++;  // for ".."
    80004f0a:	04a4d783          	lhu	a5,74(s1)
    80004f0e:	2785                	addiw	a5,a5,1
    80004f10:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004f14:	8526                	mv	a0,s1
    80004f16:	d92fe0ef          	jal	800034a8 <iupdate>
    80004f1a:	b74d                	j	80004ebc <create+0xbc>
  ip->nlink = 0;
    80004f1c:	04091523          	sh	zero,74(s2)
  iupdate(ip);
    80004f20:	854a                	mv	a0,s2
    80004f22:	d86fe0ef          	jal	800034a8 <iupdate>
  iunlockput(ip);
    80004f26:	854a                	mv	a0,s2
    80004f28:	841fe0ef          	jal	80003768 <iunlockput>
  iunlockput(dp);
    80004f2c:	8526                	mv	a0,s1
    80004f2e:	83bfe0ef          	jal	80003768 <iunlockput>
  return 0;
    80004f32:	b73d                	j	80004e60 <create+0x60>
    return 0;
    80004f34:	89aa                	mv	s3,a0
    80004f36:	b72d                	j	80004e60 <create+0x60>

0000000080004f38 <sys_dup>:
{
    80004f38:	7179                	addi	sp,sp,-48
    80004f3a:	f406                	sd	ra,40(sp)
    80004f3c:	f022                	sd	s0,32(sp)
    80004f3e:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004f40:	fd840613          	addi	a2,s0,-40
    80004f44:	4581                	li	a1,0
    80004f46:	4501                	li	a0,0
    80004f48:	e1fff0ef          	jal	80004d66 <argfd>
    return -1;
    80004f4c:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004f4e:	02054363          	bltz	a0,80004f74 <sys_dup+0x3c>
    80004f52:	ec26                	sd	s1,24(sp)
    80004f54:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004f56:	fd843483          	ld	s1,-40(s0)
    80004f5a:	8526                	mv	a0,s1
    80004f5c:	e65ff0ef          	jal	80004dc0 <fdalloc>
    80004f60:	892a                	mv	s2,a0
    return -1;
    80004f62:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004f64:	00054d63          	bltz	a0,80004f7e <sys_dup+0x46>
  filedup(f);
    80004f68:	8526                	mv	a0,s1
    80004f6a:	bdcff0ef          	jal	80004346 <filedup>
  return fd;
    80004f6e:	87ca                	mv	a5,s2
    80004f70:	64e2                	ld	s1,24(sp)
    80004f72:	6942                	ld	s2,16(sp)
}
    80004f74:	853e                	mv	a0,a5
    80004f76:	70a2                	ld	ra,40(sp)
    80004f78:	7402                	ld	s0,32(sp)
    80004f7a:	6145                	addi	sp,sp,48
    80004f7c:	8082                	ret
    80004f7e:	64e2                	ld	s1,24(sp)
    80004f80:	6942                	ld	s2,16(sp)
    80004f82:	bfcd                	j	80004f74 <sys_dup+0x3c>

0000000080004f84 <sys_read>:
{
    80004f84:	7179                	addi	sp,sp,-48
    80004f86:	f406                	sd	ra,40(sp)
    80004f88:	f022                	sd	s0,32(sp)
    80004f8a:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004f8c:	fd840593          	addi	a1,s0,-40
    80004f90:	4505                	li	a0,1
    80004f92:	909fd0ef          	jal	8000289a <argaddr>
  argint(2, &n);
    80004f96:	fe440593          	addi	a1,s0,-28
    80004f9a:	4509                	li	a0,2
    80004f9c:	8e3fd0ef          	jal	8000287e <argint>
  if(argfd(0, 0, &f) < 0)
    80004fa0:	fe840613          	addi	a2,s0,-24
    80004fa4:	4581                	li	a1,0
    80004fa6:	4501                	li	a0,0
    80004fa8:	dbfff0ef          	jal	80004d66 <argfd>
    80004fac:	87aa                	mv	a5,a0
    return -1;
    80004fae:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004fb0:	0007ca63          	bltz	a5,80004fc4 <sys_read+0x40>
  return fileread(f, p, n);
    80004fb4:	fe442603          	lw	a2,-28(s0)
    80004fb8:	fd843583          	ld	a1,-40(s0)
    80004fbc:	fe843503          	ld	a0,-24(s0)
    80004fc0:	cf0ff0ef          	jal	800044b0 <fileread>
}
    80004fc4:	70a2                	ld	ra,40(sp)
    80004fc6:	7402                	ld	s0,32(sp)
    80004fc8:	6145                	addi	sp,sp,48
    80004fca:	8082                	ret

0000000080004fcc <sys_write>:
{
    80004fcc:	7179                	addi	sp,sp,-48
    80004fce:	f406                	sd	ra,40(sp)
    80004fd0:	f022                	sd	s0,32(sp)
    80004fd2:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004fd4:	fd840593          	addi	a1,s0,-40
    80004fd8:	4505                	li	a0,1
    80004fda:	8c1fd0ef          	jal	8000289a <argaddr>
  argint(2, &n);
    80004fde:	fe440593          	addi	a1,s0,-28
    80004fe2:	4509                	li	a0,2
    80004fe4:	89bfd0ef          	jal	8000287e <argint>
  if(argfd(0, 0, &f) < 0)
    80004fe8:	fe840613          	addi	a2,s0,-24
    80004fec:	4581                	li	a1,0
    80004fee:	4501                	li	a0,0
    80004ff0:	d77ff0ef          	jal	80004d66 <argfd>
    80004ff4:	87aa                	mv	a5,a0
    return -1;
    80004ff6:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004ff8:	0007ca63          	bltz	a5,8000500c <sys_write+0x40>
  return filewrite(f, p, n);
    80004ffc:	fe442603          	lw	a2,-28(s0)
    80005000:	fd843583          	ld	a1,-40(s0)
    80005004:	fe843503          	ld	a0,-24(s0)
    80005008:	d6cff0ef          	jal	80004574 <filewrite>
}
    8000500c:	70a2                	ld	ra,40(sp)
    8000500e:	7402                	ld	s0,32(sp)
    80005010:	6145                	addi	sp,sp,48
    80005012:	8082                	ret

0000000080005014 <sys_close>:
{
    80005014:	1101                	addi	sp,sp,-32
    80005016:	ec06                	sd	ra,24(sp)
    80005018:	e822                	sd	s0,16(sp)
    8000501a:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    8000501c:	fe040613          	addi	a2,s0,-32
    80005020:	fec40593          	addi	a1,s0,-20
    80005024:	4501                	li	a0,0
    80005026:	d41ff0ef          	jal	80004d66 <argfd>
    return -1;
    8000502a:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    8000502c:	02054163          	bltz	a0,8000504e <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    80005030:	909fc0ef          	jal	80001938 <myproc>
    80005034:	fec42783          	lw	a5,-20(s0)
    80005038:	078e                	slli	a5,a5,0x3
    8000503a:	0d078793          	addi	a5,a5,208
    8000503e:	953e                	add	a0,a0,a5
    80005040:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80005044:	fe043503          	ld	a0,-32(s0)
    80005048:	b44ff0ef          	jal	8000438c <fileclose>
  return 0;
    8000504c:	4781                	li	a5,0
}
    8000504e:	853e                	mv	a0,a5
    80005050:	60e2                	ld	ra,24(sp)
    80005052:	6442                	ld	s0,16(sp)
    80005054:	6105                	addi	sp,sp,32
    80005056:	8082                	ret

0000000080005058 <sys_fstat>:
{
    80005058:	1101                	addi	sp,sp,-32
    8000505a:	ec06                	sd	ra,24(sp)
    8000505c:	e822                	sd	s0,16(sp)
    8000505e:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80005060:	fe040593          	addi	a1,s0,-32
    80005064:	4505                	li	a0,1
    80005066:	835fd0ef          	jal	8000289a <argaddr>
  if(argfd(0, 0, &f) < 0)
    8000506a:	fe840613          	addi	a2,s0,-24
    8000506e:	4581                	li	a1,0
    80005070:	4501                	li	a0,0
    80005072:	cf5ff0ef          	jal	80004d66 <argfd>
    80005076:	87aa                	mv	a5,a0
    return -1;
    80005078:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    8000507a:	0007c863          	bltz	a5,8000508a <sys_fstat+0x32>
  return filestat(f, st);
    8000507e:	fe043583          	ld	a1,-32(s0)
    80005082:	fe843503          	ld	a0,-24(s0)
    80005086:	bc8ff0ef          	jal	8000444e <filestat>
}
    8000508a:	60e2                	ld	ra,24(sp)
    8000508c:	6442                	ld	s0,16(sp)
    8000508e:	6105                	addi	sp,sp,32
    80005090:	8082                	ret

0000000080005092 <sys_link>:
{
    80005092:	7169                	addi	sp,sp,-304
    80005094:	f606                	sd	ra,296(sp)
    80005096:	f222                	sd	s0,288(sp)
    80005098:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000509a:	08000613          	li	a2,128
    8000509e:	ed040593          	addi	a1,s0,-304
    800050a2:	4501                	li	a0,0
    800050a4:	813fd0ef          	jal	800028b6 <argstr>
    return -1;
    800050a8:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800050aa:	0c054e63          	bltz	a0,80005186 <sys_link+0xf4>
    800050ae:	08000613          	li	a2,128
    800050b2:	f5040593          	addi	a1,s0,-176
    800050b6:	4505                	li	a0,1
    800050b8:	ffefd0ef          	jal	800028b6 <argstr>
    return -1;
    800050bc:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800050be:	0c054463          	bltz	a0,80005186 <sys_link+0xf4>
    800050c2:	ee26                	sd	s1,280(sp)
  begin_op();
    800050c4:	ea5fe0ef          	jal	80003f68 <begin_op>
  if((ip = namei(old)) == 0){
    800050c8:	ed040513          	addi	a0,s0,-304
    800050cc:	cbffe0ef          	jal	80003d8a <namei>
    800050d0:	84aa                	mv	s1,a0
    800050d2:	c53d                	beqz	a0,80005140 <sys_link+0xae>
  ilock(ip);
    800050d4:	c88fe0ef          	jal	8000355c <ilock>
  if(ip->type == T_DIR){
    800050d8:	04449703          	lh	a4,68(s1)
    800050dc:	4785                	li	a5,1
    800050de:	06f70663          	beq	a4,a5,8000514a <sys_link+0xb8>
    800050e2:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    800050e4:	04a4d783          	lhu	a5,74(s1)
    800050e8:	2785                	addiw	a5,a5,1
    800050ea:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800050ee:	8526                	mv	a0,s1
    800050f0:	bb8fe0ef          	jal	800034a8 <iupdate>
  iunlock(ip);
    800050f4:	8526                	mv	a0,s1
    800050f6:	d14fe0ef          	jal	8000360a <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    800050fa:	fd040593          	addi	a1,s0,-48
    800050fe:	f5040513          	addi	a0,s0,-176
    80005102:	ca3fe0ef          	jal	80003da4 <nameiparent>
    80005106:	892a                	mv	s2,a0
    80005108:	cd21                	beqz	a0,80005160 <sys_link+0xce>
  ilock(dp);
    8000510a:	c52fe0ef          	jal	8000355c <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    8000510e:	854a                	mv	a0,s2
    80005110:	00092703          	lw	a4,0(s2)
    80005114:	409c                	lw	a5,0(s1)
    80005116:	04f71263          	bne	a4,a5,8000515a <sys_link+0xc8>
    8000511a:	40d0                	lw	a2,4(s1)
    8000511c:	fd040593          	addi	a1,s0,-48
    80005120:	bc1fe0ef          	jal	80003ce0 <dirlink>
    80005124:	02054b63          	bltz	a0,8000515a <sys_link+0xc8>
  iunlockput(dp);
    80005128:	854a                	mv	a0,s2
    8000512a:	e3efe0ef          	jal	80003768 <iunlockput>
  iput(ip);
    8000512e:	8526                	mv	a0,s1
    80005130:	daefe0ef          	jal	800036de <iput>
  end_op();
    80005134:	ea5fe0ef          	jal	80003fd8 <end_op>
  return 0;
    80005138:	4781                	li	a5,0
    8000513a:	64f2                	ld	s1,280(sp)
    8000513c:	6952                	ld	s2,272(sp)
    8000513e:	a0a1                	j	80005186 <sys_link+0xf4>
    end_op();
    80005140:	e99fe0ef          	jal	80003fd8 <end_op>
    return -1;
    80005144:	57fd                	li	a5,-1
    80005146:	64f2                	ld	s1,280(sp)
    80005148:	a83d                	j	80005186 <sys_link+0xf4>
    iunlockput(ip);
    8000514a:	8526                	mv	a0,s1
    8000514c:	e1cfe0ef          	jal	80003768 <iunlockput>
    end_op();
    80005150:	e89fe0ef          	jal	80003fd8 <end_op>
    return -1;
    80005154:	57fd                	li	a5,-1
    80005156:	64f2                	ld	s1,280(sp)
    80005158:	a03d                	j	80005186 <sys_link+0xf4>
    iunlockput(dp);
    8000515a:	854a                	mv	a0,s2
    8000515c:	e0cfe0ef          	jal	80003768 <iunlockput>
  ilock(ip);
    80005160:	8526                	mv	a0,s1
    80005162:	bfafe0ef          	jal	8000355c <ilock>
  ip->nlink--;
    80005166:	04a4d783          	lhu	a5,74(s1)
    8000516a:	37fd                	addiw	a5,a5,-1
    8000516c:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005170:	8526                	mv	a0,s1
    80005172:	b36fe0ef          	jal	800034a8 <iupdate>
  iunlockput(ip);
    80005176:	8526                	mv	a0,s1
    80005178:	df0fe0ef          	jal	80003768 <iunlockput>
  end_op();
    8000517c:	e5dfe0ef          	jal	80003fd8 <end_op>
  return -1;
    80005180:	57fd                	li	a5,-1
    80005182:	64f2                	ld	s1,280(sp)
    80005184:	6952                	ld	s2,272(sp)
}
    80005186:	853e                	mv	a0,a5
    80005188:	70b2                	ld	ra,296(sp)
    8000518a:	7412                	ld	s0,288(sp)
    8000518c:	6155                	addi	sp,sp,304
    8000518e:	8082                	ret

0000000080005190 <sys_unlink>:
{
    80005190:	7151                	addi	sp,sp,-240
    80005192:	f586                	sd	ra,232(sp)
    80005194:	f1a2                	sd	s0,224(sp)
    80005196:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80005198:	08000613          	li	a2,128
    8000519c:	f3040593          	addi	a1,s0,-208
    800051a0:	4501                	li	a0,0
    800051a2:	f14fd0ef          	jal	800028b6 <argstr>
    800051a6:	14054d63          	bltz	a0,80005300 <sys_unlink+0x170>
    800051aa:	eda6                	sd	s1,216(sp)
  begin_op();
    800051ac:	dbdfe0ef          	jal	80003f68 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    800051b0:	fb040593          	addi	a1,s0,-80
    800051b4:	f3040513          	addi	a0,s0,-208
    800051b8:	bedfe0ef          	jal	80003da4 <nameiparent>
    800051bc:	84aa                	mv	s1,a0
    800051be:	c955                	beqz	a0,80005272 <sys_unlink+0xe2>
  ilock(dp);
    800051c0:	b9cfe0ef          	jal	8000355c <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800051c4:	00002597          	auipc	a1,0x2
    800051c8:	40c58593          	addi	a1,a1,1036 # 800075d0 <etext+0x5d0>
    800051cc:	fb040513          	addi	a0,s0,-80
    800051d0:	911fe0ef          	jal	80003ae0 <namecmp>
    800051d4:	10050b63          	beqz	a0,800052ea <sys_unlink+0x15a>
    800051d8:	00002597          	auipc	a1,0x2
    800051dc:	40058593          	addi	a1,a1,1024 # 800075d8 <etext+0x5d8>
    800051e0:	fb040513          	addi	a0,s0,-80
    800051e4:	8fdfe0ef          	jal	80003ae0 <namecmp>
    800051e8:	10050163          	beqz	a0,800052ea <sys_unlink+0x15a>
    800051ec:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    800051ee:	f2c40613          	addi	a2,s0,-212
    800051f2:	fb040593          	addi	a1,s0,-80
    800051f6:	8526                	mv	a0,s1
    800051f8:	8fffe0ef          	jal	80003af6 <dirlookup>
    800051fc:	892a                	mv	s2,a0
    800051fe:	0e050563          	beqz	a0,800052e8 <sys_unlink+0x158>
    80005202:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    80005204:	b58fe0ef          	jal	8000355c <ilock>
  if(ip->nlink < 1)
    80005208:	04a91783          	lh	a5,74(s2)
    8000520c:	06f05863          	blez	a5,8000527c <sys_unlink+0xec>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80005210:	04491703          	lh	a4,68(s2)
    80005214:	4785                	li	a5,1
    80005216:	06f70963          	beq	a4,a5,80005288 <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    8000521a:	fc040993          	addi	s3,s0,-64
    8000521e:	4641                	li	a2,16
    80005220:	4581                	li	a1,0
    80005222:	854e                	mv	a0,s3
    80005224:	adbfb0ef          	jal	80000cfe <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005228:	4741                	li	a4,16
    8000522a:	f2c42683          	lw	a3,-212(s0)
    8000522e:	864e                	mv	a2,s3
    80005230:	4581                	li	a1,0
    80005232:	8526                	mv	a0,s1
    80005234:	facfe0ef          	jal	800039e0 <writei>
    80005238:	47c1                	li	a5,16
    8000523a:	08f51863          	bne	a0,a5,800052ca <sys_unlink+0x13a>
  if(ip->type == T_DIR){
    8000523e:	04491703          	lh	a4,68(s2)
    80005242:	4785                	li	a5,1
    80005244:	08f70963          	beq	a4,a5,800052d6 <sys_unlink+0x146>
  iunlockput(dp);
    80005248:	8526                	mv	a0,s1
    8000524a:	d1efe0ef          	jal	80003768 <iunlockput>
  ip->nlink--;
    8000524e:	04a95783          	lhu	a5,74(s2)
    80005252:	37fd                	addiw	a5,a5,-1
    80005254:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005258:	854a                	mv	a0,s2
    8000525a:	a4efe0ef          	jal	800034a8 <iupdate>
  iunlockput(ip);
    8000525e:	854a                	mv	a0,s2
    80005260:	d08fe0ef          	jal	80003768 <iunlockput>
  end_op();
    80005264:	d75fe0ef          	jal	80003fd8 <end_op>
  return 0;
    80005268:	4501                	li	a0,0
    8000526a:	64ee                	ld	s1,216(sp)
    8000526c:	694e                	ld	s2,208(sp)
    8000526e:	69ae                	ld	s3,200(sp)
    80005270:	a061                	j	800052f8 <sys_unlink+0x168>
    end_op();
    80005272:	d67fe0ef          	jal	80003fd8 <end_op>
    return -1;
    80005276:	557d                	li	a0,-1
    80005278:	64ee                	ld	s1,216(sp)
    8000527a:	a8bd                	j	800052f8 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    8000527c:	00002517          	auipc	a0,0x2
    80005280:	36450513          	addi	a0,a0,868 # 800075e0 <etext+0x5e0>
    80005284:	da6fb0ef          	jal	8000082a <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005288:	04c92703          	lw	a4,76(s2)
    8000528c:	02000793          	li	a5,32
    80005290:	f8e7f5e3          	bgeu	a5,a4,8000521a <sys_unlink+0x8a>
    80005294:	89be                	mv	s3,a5
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005296:	4741                	li	a4,16
    80005298:	86ce                	mv	a3,s3
    8000529a:	f1840613          	addi	a2,s0,-232
    8000529e:	4581                	li	a1,0
    800052a0:	854a                	mv	a0,s2
    800052a2:	e4cfe0ef          	jal	800038ee <readi>
    800052a6:	47c1                	li	a5,16
    800052a8:	00f51b63          	bne	a0,a5,800052be <sys_unlink+0x12e>
    if(de.inum != 0)
    800052ac:	f1845783          	lhu	a5,-232(s0)
    800052b0:	ebb1                	bnez	a5,80005304 <sys_unlink+0x174>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800052b2:	29c1                	addiw	s3,s3,16
    800052b4:	04c92783          	lw	a5,76(s2)
    800052b8:	fcf9efe3          	bltu	s3,a5,80005296 <sys_unlink+0x106>
    800052bc:	bfb9                	j	8000521a <sys_unlink+0x8a>
      panic("isdirempty: readi");
    800052be:	00002517          	auipc	a0,0x2
    800052c2:	33a50513          	addi	a0,a0,826 # 800075f8 <etext+0x5f8>
    800052c6:	d64fb0ef          	jal	8000082a <panic>
    panic("unlink: writei");
    800052ca:	00002517          	auipc	a0,0x2
    800052ce:	34650513          	addi	a0,a0,838 # 80007610 <etext+0x610>
    800052d2:	d58fb0ef          	jal	8000082a <panic>
    dp->nlink--;
    800052d6:	04a4d783          	lhu	a5,74(s1)
    800052da:	37fd                	addiw	a5,a5,-1
    800052dc:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800052e0:	8526                	mv	a0,s1
    800052e2:	9c6fe0ef          	jal	800034a8 <iupdate>
    800052e6:	b78d                	j	80005248 <sys_unlink+0xb8>
    800052e8:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800052ea:	8526                	mv	a0,s1
    800052ec:	c7cfe0ef          	jal	80003768 <iunlockput>
  end_op();
    800052f0:	ce9fe0ef          	jal	80003fd8 <end_op>
  return -1;
    800052f4:	557d                	li	a0,-1
    800052f6:	64ee                	ld	s1,216(sp)
}
    800052f8:	70ae                	ld	ra,232(sp)
    800052fa:	740e                	ld	s0,224(sp)
    800052fc:	616d                	addi	sp,sp,240
    800052fe:	8082                	ret
    return -1;
    80005300:	557d                	li	a0,-1
    80005302:	bfdd                	j	800052f8 <sys_unlink+0x168>
    iunlockput(ip);
    80005304:	854a                	mv	a0,s2
    80005306:	c62fe0ef          	jal	80003768 <iunlockput>
    goto bad;
    8000530a:	694e                	ld	s2,208(sp)
    8000530c:	69ae                	ld	s3,200(sp)
    8000530e:	bff1                	j	800052ea <sys_unlink+0x15a>

0000000080005310 <sys_open>:

uint64
sys_open(void)
{
    80005310:	7131                	addi	sp,sp,-192
    80005312:	fd06                	sd	ra,184(sp)
    80005314:	f922                	sd	s0,176(sp)
    80005316:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005318:	f4c40593          	addi	a1,s0,-180
    8000531c:	4505                	li	a0,1
    8000531e:	d60fd0ef          	jal	8000287e <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005322:	08000613          	li	a2,128
    80005326:	f5040593          	addi	a1,s0,-176
    8000532a:	4501                	li	a0,0
    8000532c:	d8afd0ef          	jal	800028b6 <argstr>
    80005330:	87aa                	mv	a5,a0
    return -1;
    80005332:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005334:	0a07c363          	bltz	a5,800053da <sys_open+0xca>
    80005338:	f526                	sd	s1,168(sp)

  begin_op();
    8000533a:	c2ffe0ef          	jal	80003f68 <begin_op>

  if(omode & O_CREATE){
    8000533e:	f4c42783          	lw	a5,-180(s0)
    80005342:	2007f793          	andi	a5,a5,512
    80005346:	c3dd                	beqz	a5,800053ec <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    80005348:	4681                	li	a3,0
    8000534a:	4601                	li	a2,0
    8000534c:	4589                	li	a1,2
    8000534e:	f5040513          	addi	a0,s0,-176
    80005352:	aafff0ef          	jal	80004e00 <create>
    80005356:	84aa                	mv	s1,a0
    if(ip == 0){
    80005358:	c549                	beqz	a0,800053e2 <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    8000535a:	04449703          	lh	a4,68(s1)
    8000535e:	478d                	li	a5,3
    80005360:	00f71763          	bne	a4,a5,8000536e <sys_open+0x5e>
    80005364:	0464d703          	lhu	a4,70(s1)
    80005368:	47a5                	li	a5,9
    8000536a:	0ae7ee63          	bltu	a5,a4,80005426 <sys_open+0x116>
    8000536e:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80005370:	f79fe0ef          	jal	800042e8 <filealloc>
    80005374:	892a                	mv	s2,a0
    80005376:	c561                	beqz	a0,8000543e <sys_open+0x12e>
    80005378:	ed4e                	sd	s3,152(sp)
    8000537a:	a47ff0ef          	jal	80004dc0 <fdalloc>
    8000537e:	89aa                	mv	s3,a0
    80005380:	0a054b63          	bltz	a0,80005436 <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005384:	04449703          	lh	a4,68(s1)
    80005388:	478d                	li	a5,3
    8000538a:	0cf70363          	beq	a4,a5,80005450 <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000538e:	4789                	li	a5,2
    80005390:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005394:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005398:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    8000539c:	f4c42783          	lw	a5,-180(s0)
    800053a0:	0017f713          	andi	a4,a5,1
    800053a4:	00174713          	xori	a4,a4,1
    800053a8:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800053ac:	0037f713          	andi	a4,a5,3
    800053b0:	00e03733          	snez	a4,a4
    800053b4:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    800053b8:	4007f793          	andi	a5,a5,1024
    800053bc:	c791                	beqz	a5,800053c8 <sys_open+0xb8>
    800053be:	04449703          	lh	a4,68(s1)
    800053c2:	4789                	li	a5,2
    800053c4:	08f70d63          	beq	a4,a5,8000545e <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    800053c8:	8526                	mv	a0,s1
    800053ca:	a40fe0ef          	jal	8000360a <iunlock>
  end_op();
    800053ce:	c0bfe0ef          	jal	80003fd8 <end_op>

  return fd;
    800053d2:	854e                	mv	a0,s3
    800053d4:	74aa                	ld	s1,168(sp)
    800053d6:	790a                	ld	s2,160(sp)
    800053d8:	69ea                	ld	s3,152(sp)
}
    800053da:	70ea                	ld	ra,184(sp)
    800053dc:	744a                	ld	s0,176(sp)
    800053de:	6129                	addi	sp,sp,192
    800053e0:	8082                	ret
      end_op();
    800053e2:	bf7fe0ef          	jal	80003fd8 <end_op>
      return -1;
    800053e6:	557d                	li	a0,-1
    800053e8:	74aa                	ld	s1,168(sp)
    800053ea:	bfc5                	j	800053da <sys_open+0xca>
    if((ip = namei(path)) == 0){
    800053ec:	f5040513          	addi	a0,s0,-176
    800053f0:	99bfe0ef          	jal	80003d8a <namei>
    800053f4:	84aa                	mv	s1,a0
    800053f6:	c11d                	beqz	a0,8000541c <sys_open+0x10c>
    ilock(ip);
    800053f8:	964fe0ef          	jal	8000355c <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    800053fc:	04449703          	lh	a4,68(s1)
    80005400:	4785                	li	a5,1
    80005402:	f4f71ce3          	bne	a4,a5,8000535a <sys_open+0x4a>
    80005406:	f4c42783          	lw	a5,-180(s0)
    8000540a:	d3b5                	beqz	a5,8000536e <sys_open+0x5e>
      iunlockput(ip);
    8000540c:	8526                	mv	a0,s1
    8000540e:	b5afe0ef          	jal	80003768 <iunlockput>
      end_op();
    80005412:	bc7fe0ef          	jal	80003fd8 <end_op>
      return -1;
    80005416:	557d                	li	a0,-1
    80005418:	74aa                	ld	s1,168(sp)
    8000541a:	b7c1                	j	800053da <sys_open+0xca>
      end_op();
    8000541c:	bbdfe0ef          	jal	80003fd8 <end_op>
      return -1;
    80005420:	557d                	li	a0,-1
    80005422:	74aa                	ld	s1,168(sp)
    80005424:	bf5d                	j	800053da <sys_open+0xca>
    iunlockput(ip);
    80005426:	8526                	mv	a0,s1
    80005428:	b40fe0ef          	jal	80003768 <iunlockput>
    end_op();
    8000542c:	badfe0ef          	jal	80003fd8 <end_op>
    return -1;
    80005430:	557d                	li	a0,-1
    80005432:	74aa                	ld	s1,168(sp)
    80005434:	b75d                	j	800053da <sys_open+0xca>
      fileclose(f);
    80005436:	854a                	mv	a0,s2
    80005438:	f55fe0ef          	jal	8000438c <fileclose>
    8000543c:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000543e:	8526                	mv	a0,s1
    80005440:	b28fe0ef          	jal	80003768 <iunlockput>
    end_op();
    80005444:	b95fe0ef          	jal	80003fd8 <end_op>
    return -1;
    80005448:	557d                	li	a0,-1
    8000544a:	74aa                	ld	s1,168(sp)
    8000544c:	790a                	ld	s2,160(sp)
    8000544e:	b771                	j	800053da <sys_open+0xca>
    f->type = FD_DEVICE;
    80005450:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005454:	04649783          	lh	a5,70(s1)
    80005458:	02f91223          	sh	a5,36(s2)
    8000545c:	bf35                	j	80005398 <sys_open+0x88>
    itrunc(ip);
    8000545e:	8526                	mv	a0,s1
    80005460:	9eafe0ef          	jal	8000364a <itrunc>
    80005464:	b795                	j	800053c8 <sys_open+0xb8>

0000000080005466 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005466:	7175                	addi	sp,sp,-144
    80005468:	e506                	sd	ra,136(sp)
    8000546a:	e122                	sd	s0,128(sp)
    8000546c:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000546e:	afbfe0ef          	jal	80003f68 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80005472:	08000613          	li	a2,128
    80005476:	f7040593          	addi	a1,s0,-144
    8000547a:	4501                	li	a0,0
    8000547c:	c3afd0ef          	jal	800028b6 <argstr>
    80005480:	02054363          	bltz	a0,800054a6 <sys_mkdir+0x40>
    80005484:	4681                	li	a3,0
    80005486:	4601                	li	a2,0
    80005488:	4585                	li	a1,1
    8000548a:	f7040513          	addi	a0,s0,-144
    8000548e:	973ff0ef          	jal	80004e00 <create>
    80005492:	c911                	beqz	a0,800054a6 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005494:	ad4fe0ef          	jal	80003768 <iunlockput>
  end_op();
    80005498:	b41fe0ef          	jal	80003fd8 <end_op>
  return 0;
    8000549c:	4501                	li	a0,0
}
    8000549e:	60aa                	ld	ra,136(sp)
    800054a0:	640a                	ld	s0,128(sp)
    800054a2:	6149                	addi	sp,sp,144
    800054a4:	8082                	ret
    end_op();
    800054a6:	b33fe0ef          	jal	80003fd8 <end_op>
    return -1;
    800054aa:	557d                	li	a0,-1
    800054ac:	bfcd                	j	8000549e <sys_mkdir+0x38>

00000000800054ae <sys_mknod>:

uint64
sys_mknod(void)
{
    800054ae:	7135                	addi	sp,sp,-160
    800054b0:	ed06                	sd	ra,152(sp)
    800054b2:	e922                	sd	s0,144(sp)
    800054b4:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800054b6:	ab3fe0ef          	jal	80003f68 <begin_op>
  argint(1, &major);
    800054ba:	f6c40593          	addi	a1,s0,-148
    800054be:	4505                	li	a0,1
    800054c0:	bbefd0ef          	jal	8000287e <argint>
  argint(2, &minor);
    800054c4:	f6840593          	addi	a1,s0,-152
    800054c8:	4509                	li	a0,2
    800054ca:	bb4fd0ef          	jal	8000287e <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800054ce:	08000613          	li	a2,128
    800054d2:	f7040593          	addi	a1,s0,-144
    800054d6:	4501                	li	a0,0
    800054d8:	bdefd0ef          	jal	800028b6 <argstr>
    800054dc:	02054563          	bltz	a0,80005506 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800054e0:	f6841683          	lh	a3,-152(s0)
    800054e4:	f6c41603          	lh	a2,-148(s0)
    800054e8:	458d                	li	a1,3
    800054ea:	f7040513          	addi	a0,s0,-144
    800054ee:	913ff0ef          	jal	80004e00 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800054f2:	c911                	beqz	a0,80005506 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800054f4:	a74fe0ef          	jal	80003768 <iunlockput>
  end_op();
    800054f8:	ae1fe0ef          	jal	80003fd8 <end_op>
  return 0;
    800054fc:	4501                	li	a0,0
}
    800054fe:	60ea                	ld	ra,152(sp)
    80005500:	644a                	ld	s0,144(sp)
    80005502:	610d                	addi	sp,sp,160
    80005504:	8082                	ret
    end_op();
    80005506:	ad3fe0ef          	jal	80003fd8 <end_op>
    return -1;
    8000550a:	557d                	li	a0,-1
    8000550c:	bfcd                	j	800054fe <sys_mknod+0x50>

000000008000550e <sys_chdir>:

uint64
sys_chdir(void)
{
    8000550e:	7135                	addi	sp,sp,-160
    80005510:	ed06                	sd	ra,152(sp)
    80005512:	e922                	sd	s0,144(sp)
    80005514:	e14a                	sd	s2,128(sp)
    80005516:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005518:	c20fc0ef          	jal	80001938 <myproc>
    8000551c:	892a                	mv	s2,a0
  
  begin_op();
    8000551e:	a4bfe0ef          	jal	80003f68 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80005522:	08000613          	li	a2,128
    80005526:	f6040593          	addi	a1,s0,-160
    8000552a:	4501                	li	a0,0
    8000552c:	b8afd0ef          	jal	800028b6 <argstr>
    80005530:	04054363          	bltz	a0,80005576 <sys_chdir+0x68>
    80005534:	e526                	sd	s1,136(sp)
    80005536:	f6040513          	addi	a0,s0,-160
    8000553a:	851fe0ef          	jal	80003d8a <namei>
    8000553e:	84aa                	mv	s1,a0
    80005540:	c915                	beqz	a0,80005574 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005542:	81afe0ef          	jal	8000355c <ilock>
  if(ip->type != T_DIR){
    80005546:	04449703          	lh	a4,68(s1)
    8000554a:	4785                	li	a5,1
    8000554c:	02f71963          	bne	a4,a5,8000557e <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005550:	8526                	mv	a0,s1
    80005552:	8b8fe0ef          	jal	8000360a <iunlock>
  iput(p->cwd);
    80005556:	15093503          	ld	a0,336(s2)
    8000555a:	984fe0ef          	jal	800036de <iput>
  end_op();
    8000555e:	a7bfe0ef          	jal	80003fd8 <end_op>
  p->cwd = ip;
    80005562:	14993823          	sd	s1,336(s2)
  return 0;
    80005566:	4501                	li	a0,0
    80005568:	64aa                	ld	s1,136(sp)
}
    8000556a:	60ea                	ld	ra,152(sp)
    8000556c:	644a                	ld	s0,144(sp)
    8000556e:	690a                	ld	s2,128(sp)
    80005570:	610d                	addi	sp,sp,160
    80005572:	8082                	ret
    80005574:	64aa                	ld	s1,136(sp)
    end_op();
    80005576:	a63fe0ef          	jal	80003fd8 <end_op>
    return -1;
    8000557a:	557d                	li	a0,-1
    8000557c:	b7fd                	j	8000556a <sys_chdir+0x5c>
    iunlockput(ip);
    8000557e:	8526                	mv	a0,s1
    80005580:	9e8fe0ef          	jal	80003768 <iunlockput>
    end_op();
    80005584:	a55fe0ef          	jal	80003fd8 <end_op>
    return -1;
    80005588:	557d                	li	a0,-1
    8000558a:	64aa                	ld	s1,136(sp)
    8000558c:	bff9                	j	8000556a <sys_chdir+0x5c>

000000008000558e <sys_exec>:

uint64
sys_exec(void)
{
    8000558e:	7105                	addi	sp,sp,-480
    80005590:	ef86                	sd	ra,472(sp)
    80005592:	eba2                	sd	s0,464(sp)
    80005594:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005596:	e2840593          	addi	a1,s0,-472
    8000559a:	4505                	li	a0,1
    8000559c:	afefd0ef          	jal	8000289a <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    800055a0:	08000613          	li	a2,128
    800055a4:	f3040593          	addi	a1,s0,-208
    800055a8:	4501                	li	a0,0
    800055aa:	b0cfd0ef          	jal	800028b6 <argstr>
    800055ae:	87aa                	mv	a5,a0
    return -1;
    800055b0:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    800055b2:	0e07c063          	bltz	a5,80005692 <sys_exec+0x104>
    800055b6:	e7a6                	sd	s1,456(sp)
    800055b8:	e3ca                	sd	s2,448(sp)
    800055ba:	ff4e                	sd	s3,440(sp)
    800055bc:	fb52                	sd	s4,432(sp)
    800055be:	f756                	sd	s5,424(sp)
    800055c0:	f35a                	sd	s6,416(sp)
    800055c2:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    800055c4:	e3040a13          	addi	s4,s0,-464
    800055c8:	10000613          	li	a2,256
    800055cc:	4581                	li	a1,0
    800055ce:	8552                	mv	a0,s4
    800055d0:	f2efb0ef          	jal	80000cfe <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    800055d4:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    800055d6:	89d2                	mv	s3,s4
    800055d8:	4901                	li	s2,0
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800055da:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if(argv[i] == 0)
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800055de:	6b05                	lui	s6,0x1
    if(i >= NELEM(argv)){
    800055e0:	02000b93          	li	s7,32
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800055e4:	00391513          	slli	a0,s2,0x3
    800055e8:	85d6                	mv	a1,s5
    800055ea:	e2843783          	ld	a5,-472(s0)
    800055ee:	953e                	add	a0,a0,a5
    800055f0:	a04fd0ef          	jal	800027f4 <fetchaddr>
    800055f4:	02054663          	bltz	a0,80005620 <sys_exec+0x92>
    if(uarg == 0){
    800055f8:	e2043783          	ld	a5,-480(s0)
    800055fc:	c7a1                	beqz	a5,80005644 <sys_exec+0xb6>
    argv[i] = kalloc();
    800055fe:	d4cfb0ef          	jal	80000b4a <kalloc>
    80005602:	85aa                	mv	a1,a0
    80005604:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80005608:	cd01                	beqz	a0,80005620 <sys_exec+0x92>
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000560a:	865a                	mv	a2,s6
    8000560c:	e2043503          	ld	a0,-480(s0)
    80005610:	a2efd0ef          	jal	8000283e <fetchstr>
    80005614:	00054663          	bltz	a0,80005620 <sys_exec+0x92>
    if(i >= NELEM(argv)){
    80005618:	0905                	addi	s2,s2,1
    8000561a:	09a1                	addi	s3,s3,8
    8000561c:	fd7914e3          	bne	s2,s7,800055e4 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005620:	100a0a13          	addi	s4,s4,256
    80005624:	6088                	ld	a0,0(s1)
    80005626:	cd31                	beqz	a0,80005682 <sys_exec+0xf4>
    kfree(argv[i]);
    80005628:	c3afb0ef          	jal	80000a62 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000562c:	04a1                	addi	s1,s1,8
    8000562e:	ff449be3          	bne	s1,s4,80005624 <sys_exec+0x96>
  return -1;
    80005632:	557d                	li	a0,-1
    80005634:	64be                	ld	s1,456(sp)
    80005636:	691e                	ld	s2,448(sp)
    80005638:	79fa                	ld	s3,440(sp)
    8000563a:	7a5a                	ld	s4,432(sp)
    8000563c:	7aba                	ld	s5,424(sp)
    8000563e:	7b1a                	ld	s6,416(sp)
    80005640:	6bfa                	ld	s7,408(sp)
    80005642:	a881                	j	80005692 <sys_exec+0x104>
      argv[i] = 0;
    80005644:	0009079b          	sext.w	a5,s2
    80005648:	e3040593          	addi	a1,s0,-464
    8000564c:	078e                	slli	a5,a5,0x3
    8000564e:	97ae                	add	a5,a5,a1
    80005650:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005654:	f3040513          	addi	a0,s0,-208
    80005658:	b80ff0ef          	jal	800049d8 <kexec>
    8000565c:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000565e:	100a0a13          	addi	s4,s4,256
    80005662:	6088                	ld	a0,0(s1)
    80005664:	c511                	beqz	a0,80005670 <sys_exec+0xe2>
    kfree(argv[i]);
    80005666:	bfcfb0ef          	jal	80000a62 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000566a:	04a1                	addi	s1,s1,8
    8000566c:	ff449be3          	bne	s1,s4,80005662 <sys_exec+0xd4>
  return ret;
    80005670:	854a                	mv	a0,s2
    80005672:	64be                	ld	s1,456(sp)
    80005674:	691e                	ld	s2,448(sp)
    80005676:	79fa                	ld	s3,440(sp)
    80005678:	7a5a                	ld	s4,432(sp)
    8000567a:	7aba                	ld	s5,424(sp)
    8000567c:	7b1a                	ld	s6,416(sp)
    8000567e:	6bfa                	ld	s7,408(sp)
    80005680:	a809                	j	80005692 <sys_exec+0x104>
  return -1;
    80005682:	557d                	li	a0,-1
    80005684:	64be                	ld	s1,456(sp)
    80005686:	691e                	ld	s2,448(sp)
    80005688:	79fa                	ld	s3,440(sp)
    8000568a:	7a5a                	ld	s4,432(sp)
    8000568c:	7aba                	ld	s5,424(sp)
    8000568e:	7b1a                	ld	s6,416(sp)
    80005690:	6bfa                	ld	s7,408(sp)
}
    80005692:	60fe                	ld	ra,472(sp)
    80005694:	645e                	ld	s0,464(sp)
    80005696:	613d                	addi	sp,sp,480
    80005698:	8082                	ret

000000008000569a <sys_pipe>:

uint64
sys_pipe(void)
{
    8000569a:	7139                	addi	sp,sp,-64
    8000569c:	fc06                	sd	ra,56(sp)
    8000569e:	f822                	sd	s0,48(sp)
    800056a0:	f426                	sd	s1,40(sp)
    800056a2:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    800056a4:	a94fc0ef          	jal	80001938 <myproc>
    800056a8:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    800056aa:	fd840593          	addi	a1,s0,-40
    800056ae:	4501                	li	a0,0
    800056b0:	9eafd0ef          	jal	8000289a <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    800056b4:	fc840593          	addi	a1,s0,-56
    800056b8:	fd040513          	addi	a0,s0,-48
    800056bc:	fedfe0ef          	jal	800046a8 <pipealloc>
    return -1;
    800056c0:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    800056c2:	0a054763          	bltz	a0,80005770 <sys_pipe+0xd6>
  fd0 = -1;
    800056c6:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    800056ca:	fd043503          	ld	a0,-48(s0)
    800056ce:	ef2ff0ef          	jal	80004dc0 <fdalloc>
    800056d2:	fca42223          	sw	a0,-60(s0)
    800056d6:	08054463          	bltz	a0,8000575e <sys_pipe+0xc4>
    800056da:	fc843503          	ld	a0,-56(s0)
    800056de:	ee2ff0ef          	jal	80004dc0 <fdalloc>
    800056e2:	fca42023          	sw	a0,-64(s0)
    800056e6:	06054263          	bltz	a0,8000574a <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800056ea:	4691                	li	a3,4
    800056ec:	fc440613          	addi	a2,s0,-60
    800056f0:	fd843583          	ld	a1,-40(s0)
    800056f4:	68a8                	ld	a0,80(s1)
    800056f6:	f69fb0ef          	jal	8000165e <copyout>
    800056fa:	00054e63          	bltz	a0,80005716 <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800056fe:	4691                	li	a3,4
    80005700:	fc040613          	addi	a2,s0,-64
    80005704:	fd843583          	ld	a1,-40(s0)
    80005708:	95b6                	add	a1,a1,a3
    8000570a:	68a8                	ld	a0,80(s1)
    8000570c:	f53fb0ef          	jal	8000165e <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005710:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005712:	04055f63          	bgez	a0,80005770 <sys_pipe+0xd6>
    p->ofile[fd0] = 0;
    80005716:	fc442783          	lw	a5,-60(s0)
    8000571a:	078e                	slli	a5,a5,0x3
    8000571c:	0d078793          	addi	a5,a5,208
    80005720:	97a6                	add	a5,a5,s1
    80005722:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005726:	fc042783          	lw	a5,-64(s0)
    8000572a:	078e                	slli	a5,a5,0x3
    8000572c:	0d078793          	addi	a5,a5,208
    80005730:	97a6                	add	a5,a5,s1
    80005732:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005736:	fd043503          	ld	a0,-48(s0)
    8000573a:	c53fe0ef          	jal	8000438c <fileclose>
    fileclose(wf);
    8000573e:	fc843503          	ld	a0,-56(s0)
    80005742:	c4bfe0ef          	jal	8000438c <fileclose>
    return -1;
    80005746:	57fd                	li	a5,-1
    80005748:	a025                	j	80005770 <sys_pipe+0xd6>
    if(fd0 >= 0)
    8000574a:	fc442783          	lw	a5,-60(s0)
    8000574e:	0007c863          	bltz	a5,8000575e <sys_pipe+0xc4>
      p->ofile[fd0] = 0;
    80005752:	078e                	slli	a5,a5,0x3
    80005754:	0d078793          	addi	a5,a5,208
    80005758:	97a6                	add	a5,a5,s1
    8000575a:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    8000575e:	fd043503          	ld	a0,-48(s0)
    80005762:	c2bfe0ef          	jal	8000438c <fileclose>
    fileclose(wf);
    80005766:	fc843503          	ld	a0,-56(s0)
    8000576a:	c23fe0ef          	jal	8000438c <fileclose>
    return -1;
    8000576e:	57fd                	li	a5,-1
}
    80005770:	853e                	mv	a0,a5
    80005772:	70e2                	ld	ra,56(sp)
    80005774:	7442                	ld	s0,48(sp)
    80005776:	74a2                	ld	s1,40(sp)
    80005778:	6121                	addi	sp,sp,64
    8000577a:	8082                	ret
    8000577c:	0000                	unimp
	...

0000000080005780 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005780:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005782:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005784:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80005786:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80005788:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000578a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000578c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000578e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005790:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005792:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005794:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005796:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005798:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    8000579a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000579c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000579e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    800057a0:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    800057a2:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    800057a4:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    800057a6:	f5dfc0ef          	jal	80002702 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    800057aa:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    800057ac:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    800057ae:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    800057b0:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    800057b2:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    800057b4:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    800057b6:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    800057b8:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    800057ba:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    800057bc:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    800057be:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    800057c0:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    800057c2:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    800057c4:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    800057c6:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    800057c8:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    800057ca:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    800057cc:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    800057ce:	10200073          	sret
    800057d2:	00000013          	nop
    800057d6:	00000013          	nop
    800057da:	00000013          	nop

00000000800057de <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800057de:	1141                	addi	sp,sp,-16
    800057e0:	e406                	sd	ra,8(sp)
    800057e2:	e022                	sd	s0,0(sp)
    800057e4:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800057e6:	0c000737          	lui	a4,0xc000
    800057ea:	4785                	li	a5,1
    800057ec:	d71c                	sw	a5,40(a4)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800057ee:	c35c                	sw	a5,4(a4)
}
    800057f0:	60a2                	ld	ra,8(sp)
    800057f2:	6402                	ld	s0,0(sp)
    800057f4:	0141                	addi	sp,sp,16
    800057f6:	8082                	ret

00000000800057f8 <plicinithart>:

void
plicinithart(void)
{
    800057f8:	1141                	addi	sp,sp,-16
    800057fa:	e406                	sd	ra,8(sp)
    800057fc:	e022                	sd	s0,0(sp)
    800057fe:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005800:	904fc0ef          	jal	80001904 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005804:	0085171b          	slliw	a4,a0,0x8
    80005808:	0c0027b7          	lui	a5,0xc002
    8000580c:	97ba                	add	a5,a5,a4
    8000580e:	40200713          	li	a4,1026
    80005812:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005816:	00d5151b          	slliw	a0,a0,0xd
    8000581a:	0c2017b7          	lui	a5,0xc201
    8000581e:	97aa                	add	a5,a5,a0
    80005820:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80005824:	60a2                	ld	ra,8(sp)
    80005826:	6402                	ld	s0,0(sp)
    80005828:	0141                	addi	sp,sp,16
    8000582a:	8082                	ret

000000008000582c <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    8000582c:	1141                	addi	sp,sp,-16
    8000582e:	e406                	sd	ra,8(sp)
    80005830:	e022                	sd	s0,0(sp)
    80005832:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005834:	8d0fc0ef          	jal	80001904 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005838:	00d5151b          	slliw	a0,a0,0xd
    8000583c:	0c2017b7          	lui	a5,0xc201
    80005840:	97aa                	add	a5,a5,a0
  return irq;
}
    80005842:	43c8                	lw	a0,4(a5)
    80005844:	60a2                	ld	ra,8(sp)
    80005846:	6402                	ld	s0,0(sp)
    80005848:	0141                	addi	sp,sp,16
    8000584a:	8082                	ret

000000008000584c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    8000584c:	1101                	addi	sp,sp,-32
    8000584e:	ec06                	sd	ra,24(sp)
    80005850:	e822                	sd	s0,16(sp)
    80005852:	e426                	sd	s1,8(sp)
    80005854:	1000                	addi	s0,sp,32
    80005856:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005858:	8acfc0ef          	jal	80001904 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000585c:	00d5179b          	slliw	a5,a0,0xd
    80005860:	0c201737          	lui	a4,0xc201
    80005864:	97ba                	add	a5,a5,a4
    80005866:	c3c4                	sw	s1,4(a5)
}
    80005868:	60e2                	ld	ra,24(sp)
    8000586a:	6442                	ld	s0,16(sp)
    8000586c:	64a2                	ld	s1,8(sp)
    8000586e:	6105                	addi	sp,sp,32
    80005870:	8082                	ret

0000000080005872 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005872:	1141                	addi	sp,sp,-16
    80005874:	e406                	sd	ra,8(sp)
    80005876:	e022                	sd	s0,0(sp)
    80005878:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000587a:	479d                	li	a5,7
    8000587c:	04a7ca63          	blt	a5,a0,800058d0 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80005880:	0001b797          	auipc	a5,0x1b
    80005884:	2c878793          	addi	a5,a5,712 # 80020b48 <disk>
    80005888:	97aa                	add	a5,a5,a0
    8000588a:	0187c783          	lbu	a5,24(a5)
    8000588e:	e7b9                	bnez	a5,800058dc <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005890:	00451693          	slli	a3,a0,0x4
    80005894:	0001b797          	auipc	a5,0x1b
    80005898:	2b478793          	addi	a5,a5,692 # 80020b48 <disk>
    8000589c:	6398                	ld	a4,0(a5)
    8000589e:	9736                	add	a4,a4,a3
    800058a0:	00073023          	sd	zero,0(a4) # c201000 <_entry-0x73dff000>
  disk.desc[i].len = 0;
    800058a4:	6398                	ld	a4,0(a5)
    800058a6:	9736                	add	a4,a4,a3
    800058a8:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    800058ac:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    800058b0:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    800058b4:	97aa                	add	a5,a5,a0
    800058b6:	4705                	li	a4,1
    800058b8:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    800058bc:	0001b517          	auipc	a0,0x1b
    800058c0:	2a450513          	addi	a0,a0,676 # 80020b60 <disk+0x18>
    800058c4:	efafc0ef          	jal	80001fbe <wakeup>
}
    800058c8:	60a2                	ld	ra,8(sp)
    800058ca:	6402                	ld	s0,0(sp)
    800058cc:	0141                	addi	sp,sp,16
    800058ce:	8082                	ret
    panic("free_desc 1");
    800058d0:	00002517          	auipc	a0,0x2
    800058d4:	d5050513          	addi	a0,a0,-688 # 80007620 <etext+0x620>
    800058d8:	f53fa0ef          	jal	8000082a <panic>
    panic("free_desc 2");
    800058dc:	00002517          	auipc	a0,0x2
    800058e0:	d5450513          	addi	a0,a0,-684 # 80007630 <etext+0x630>
    800058e4:	f47fa0ef          	jal	8000082a <panic>

00000000800058e8 <virtio_disk_init>:
{
    800058e8:	1101                	addi	sp,sp,-32
    800058ea:	ec06                	sd	ra,24(sp)
    800058ec:	e822                	sd	s0,16(sp)
    800058ee:	e426                	sd	s1,8(sp)
    800058f0:	e04a                	sd	s2,0(sp)
    800058f2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800058f4:	00002597          	auipc	a1,0x2
    800058f8:	d4c58593          	addi	a1,a1,-692 # 80007640 <etext+0x640>
    800058fc:	0001b517          	auipc	a0,0x1b
    80005900:	37450513          	addi	a0,a0,884 # 80020c70 <disk+0x128>
    80005904:	aa0fb0ef          	jal	80000ba4 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005908:	100017b7          	lui	a5,0x10001
    8000590c:	4398                	lw	a4,0(a5)
    8000590e:	2701                	sext.w	a4,a4
    80005910:	747277b7          	lui	a5,0x74727
    80005914:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005918:	14f71863          	bne	a4,a5,80005a68 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    8000591c:	100017b7          	lui	a5,0x10001
    80005920:	43dc                	lw	a5,4(a5)
    80005922:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005924:	4709                	li	a4,2
    80005926:	14e79163          	bne	a5,a4,80005a68 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000592a:	100017b7          	lui	a5,0x10001
    8000592e:	479c                	lw	a5,8(a5)
    80005930:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005932:	12e79b63          	bne	a5,a4,80005a68 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80005936:	100017b7          	lui	a5,0x10001
    8000593a:	47d8                	lw	a4,12(a5)
    8000593c:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000593e:	554d47b7          	lui	a5,0x554d4
    80005942:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005946:	12f71163          	bne	a4,a5,80005a68 <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000594a:	100017b7          	lui	a5,0x10001
    8000594e:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005952:	4705                	li	a4,1
    80005954:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005956:	470d                	li	a4,3
    80005958:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000595a:	10001737          	lui	a4,0x10001
    8000595e:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005960:	c7ffe6b7          	lui	a3,0xc7ffe
    80005964:	75f68693          	addi	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff46692aaf>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005968:	8f75                	and	a4,a4,a3
    8000596a:	100016b7          	lui	a3,0x10001
    8000596e:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005970:	472d                	li	a4,11
    80005972:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005974:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005978:	439c                	lw	a5,0(a5)
    8000597a:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    8000597e:	8ba1                	andi	a5,a5,8
    80005980:	0e078a63          	beqz	a5,80005a74 <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005984:	100017b7          	lui	a5,0x10001
    80005988:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    8000598c:	43fc                	lw	a5,68(a5)
    8000598e:	2781                	sext.w	a5,a5
    80005990:	0e079863          	bnez	a5,80005a80 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005994:	100017b7          	lui	a5,0x10001
    80005998:	5bdc                	lw	a5,52(a5)
    8000599a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000599c:	0e078863          	beqz	a5,80005a8c <virtio_disk_init+0x1a4>
  if(max < NUM)
    800059a0:	471d                	li	a4,7
    800059a2:	0ef77b63          	bgeu	a4,a5,80005a98 <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    800059a6:	9a4fb0ef          	jal	80000b4a <kalloc>
    800059aa:	0001b497          	auipc	s1,0x1b
    800059ae:	19e48493          	addi	s1,s1,414 # 80020b48 <disk>
    800059b2:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    800059b4:	996fb0ef          	jal	80000b4a <kalloc>
    800059b8:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    800059ba:	990fb0ef          	jal	80000b4a <kalloc>
    800059be:	87aa                	mv	a5,a0
    800059c0:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    800059c2:	6088                	ld	a0,0(s1)
    800059c4:	0e050063          	beqz	a0,80005aa4 <virtio_disk_init+0x1bc>
    800059c8:	0001b717          	auipc	a4,0x1b
    800059cc:	18873703          	ld	a4,392(a4) # 80020b50 <disk+0x8>
    800059d0:	cb71                	beqz	a4,80005aa4 <virtio_disk_init+0x1bc>
    800059d2:	cbe9                	beqz	a5,80005aa4 <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    800059d4:	6605                	lui	a2,0x1
    800059d6:	4581                	li	a1,0
    800059d8:	b26fb0ef          	jal	80000cfe <memset>
  memset(disk.avail, 0, PGSIZE);
    800059dc:	0001b497          	auipc	s1,0x1b
    800059e0:	16c48493          	addi	s1,s1,364 # 80020b48 <disk>
    800059e4:	6605                	lui	a2,0x1
    800059e6:	4581                	li	a1,0
    800059e8:	6488                	ld	a0,8(s1)
    800059ea:	b14fb0ef          	jal	80000cfe <memset>
  memset(disk.used, 0, PGSIZE);
    800059ee:	6605                	lui	a2,0x1
    800059f0:	4581                	li	a1,0
    800059f2:	6888                	ld	a0,16(s1)
    800059f4:	b0afb0ef          	jal	80000cfe <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800059f8:	100017b7          	lui	a5,0x10001
    800059fc:	4721                	li	a4,8
    800059fe:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005a00:	4098                	lw	a4,0(s1)
    80005a02:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005a06:	40d8                	lw	a4,4(s1)
    80005a08:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005a0c:	649c                	ld	a5,8(s1)
    80005a0e:	0007869b          	sext.w	a3,a5
    80005a12:	10001737          	lui	a4,0x10001
    80005a16:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005a1a:	9781                	srai	a5,a5,0x20
    80005a1c:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005a20:	689c                	ld	a5,16(s1)
    80005a22:	0007869b          	sext.w	a3,a5
    80005a26:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005a2a:	9781                	srai	a5,a5,0x20
    80005a2c:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005a30:	4785                	li	a5,1
    80005a32:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005a34:	00f48c23          	sb	a5,24(s1)
    80005a38:	00f48ca3          	sb	a5,25(s1)
    80005a3c:	00f48d23          	sb	a5,26(s1)
    80005a40:	00f48da3          	sb	a5,27(s1)
    80005a44:	00f48e23          	sb	a5,28(s1)
    80005a48:	00f48ea3          	sb	a5,29(s1)
    80005a4c:	00f48f23          	sb	a5,30(s1)
    80005a50:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005a54:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005a58:	07272823          	sw	s2,112(a4)
}
    80005a5c:	60e2                	ld	ra,24(sp)
    80005a5e:	6442                	ld	s0,16(sp)
    80005a60:	64a2                	ld	s1,8(sp)
    80005a62:	6902                	ld	s2,0(sp)
    80005a64:	6105                	addi	sp,sp,32
    80005a66:	8082                	ret
    panic("could not find virtio disk");
    80005a68:	00002517          	auipc	a0,0x2
    80005a6c:	be850513          	addi	a0,a0,-1048 # 80007650 <etext+0x650>
    80005a70:	dbbfa0ef          	jal	8000082a <panic>
    panic("virtio disk FEATURES_OK unset");
    80005a74:	00002517          	auipc	a0,0x2
    80005a78:	bfc50513          	addi	a0,a0,-1028 # 80007670 <etext+0x670>
    80005a7c:	daffa0ef          	jal	8000082a <panic>
    panic("virtio disk should not be ready");
    80005a80:	00002517          	auipc	a0,0x2
    80005a84:	c1050513          	addi	a0,a0,-1008 # 80007690 <etext+0x690>
    80005a88:	da3fa0ef          	jal	8000082a <panic>
    panic("virtio disk has no queue 0");
    80005a8c:	00002517          	auipc	a0,0x2
    80005a90:	c2450513          	addi	a0,a0,-988 # 800076b0 <etext+0x6b0>
    80005a94:	d97fa0ef          	jal	8000082a <panic>
    panic("virtio disk max queue too short");
    80005a98:	00002517          	auipc	a0,0x2
    80005a9c:	c3850513          	addi	a0,a0,-968 # 800076d0 <etext+0x6d0>
    80005aa0:	d8bfa0ef          	jal	8000082a <panic>
    panic("virtio disk kalloc");
    80005aa4:	00002517          	auipc	a0,0x2
    80005aa8:	c4c50513          	addi	a0,a0,-948 # 800076f0 <etext+0x6f0>
    80005aac:	d7ffa0ef          	jal	8000082a <panic>

0000000080005ab0 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005ab0:	711d                	addi	sp,sp,-96
    80005ab2:	ec86                	sd	ra,88(sp)
    80005ab4:	e8a2                	sd	s0,80(sp)
    80005ab6:	e4a6                	sd	s1,72(sp)
    80005ab8:	e0ca                	sd	s2,64(sp)
    80005aba:	fc4e                	sd	s3,56(sp)
    80005abc:	f852                	sd	s4,48(sp)
    80005abe:	f456                	sd	s5,40(sp)
    80005ac0:	f05a                	sd	s6,32(sp)
    80005ac2:	ec5e                	sd	s7,24(sp)
    80005ac4:	e862                	sd	s8,16(sp)
    80005ac6:	1080                	addi	s0,sp,96
    80005ac8:	89aa                	mv	s3,a0
    80005aca:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80005acc:	00c52b83          	lw	s7,12(a0)
    80005ad0:	001b9b9b          	slliw	s7,s7,0x1
    80005ad4:	1b82                	slli	s7,s7,0x20
    80005ad6:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80005ada:	0001b517          	auipc	a0,0x1b
    80005ade:	19650513          	addi	a0,a0,406 # 80020c70 <disk+0x128>
    80005ae2:	94cfb0ef          	jal	80000c2e <acquire>
  for(int i = 0; i < NUM; i++){
    80005ae6:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005ae8:	0001ba97          	auipc	s5,0x1b
    80005aec:	060a8a93          	addi	s5,s5,96 # 80020b48 <disk>
  for(int i = 0; i < 3; i++){
    80005af0:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80005af2:	5c7d                	li	s8,-1
    80005af4:	a095                	j	80005b58 <virtio_disk_rw+0xa8>
      disk.free[i] = 0;
    80005af6:	00fa8733          	add	a4,s5,a5
    80005afa:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80005afe:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    80005b00:	0207c563          	bltz	a5,80005b2a <virtio_disk_rw+0x7a>
  for(int i = 0; i < 3; i++){
    80005b04:	2905                	addiw	s2,s2,1
    80005b06:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005b08:	05490c63          	beq	s2,s4,80005b60 <virtio_disk_rw+0xb0>
    idx[i] = alloc_desc();
    80005b0c:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80005b0e:	0001b717          	auipc	a4,0x1b
    80005b12:	03a70713          	addi	a4,a4,58 # 80020b48 <disk>
    80005b16:	4781                	li	a5,0
    if(disk.free[i]){
    80005b18:	01874683          	lbu	a3,24(a4)
    80005b1c:	fee9                	bnez	a3,80005af6 <virtio_disk_rw+0x46>
  for(int i = 0; i < NUM; i++){
    80005b1e:	2785                	addiw	a5,a5,1
    80005b20:	0705                	addi	a4,a4,1
    80005b22:	fe979be3          	bne	a5,s1,80005b18 <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80005b26:	0185a023          	sw	s8,0(a1)
      for(int j = 0; j < i; j++)
    80005b2a:	01205d63          	blez	s2,80005b44 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005b2e:	fa042503          	lw	a0,-96(s0)
    80005b32:	d41ff0ef          	jal	80005872 <free_desc>
      for(int j = 0; j < i; j++)
    80005b36:	4785                	li	a5,1
    80005b38:	0127d663          	bge	a5,s2,80005b44 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005b3c:	fa442503          	lw	a0,-92(s0)
    80005b40:	d33ff0ef          	jal	80005872 <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005b44:	0001b597          	auipc	a1,0x1b
    80005b48:	12c58593          	addi	a1,a1,300 # 80020c70 <disk+0x128>
    80005b4c:	0001b517          	auipc	a0,0x1b
    80005b50:	01450513          	addi	a0,a0,20 # 80020b60 <disk+0x18>
    80005b54:	c1efc0ef          	jal	80001f72 <sleep>
  for(int i = 0; i < 3; i++){
    80005b58:	fa040613          	addi	a2,s0,-96
    80005b5c:	4901                	li	s2,0
    80005b5e:	b77d                	j	80005b0c <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005b60:	fa042503          	lw	a0,-96(s0)
    80005b64:	00451693          	slli	a3,a0,0x4

  if(write)
    80005b68:	0001b797          	auipc	a5,0x1b
    80005b6c:	fe078793          	addi	a5,a5,-32 # 80020b48 <disk>
    80005b70:	00451713          	slli	a4,a0,0x4
    80005b74:	0a070713          	addi	a4,a4,160
    80005b78:	973e                	add	a4,a4,a5
    80005b7a:	01603633          	snez	a2,s6
    80005b7e:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005b80:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005b84:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80005b88:	6398                	ld	a4,0(a5)
    80005b8a:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005b8c:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80005b90:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005b92:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005b94:	6390                	ld	a2,0(a5)
    80005b96:	00d60833          	add	a6,a2,a3
    80005b9a:	4741                	li	a4,16
    80005b9c:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005ba0:	4585                	li	a1,1
    80005ba2:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80005ba6:	fa442703          	lw	a4,-92(s0)
    80005baa:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80005bae:	0712                	slli	a4,a4,0x4
    80005bb0:	963a                	add	a2,a2,a4
    80005bb2:	05898813          	addi	a6,s3,88
    80005bb6:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005bba:	0007b883          	ld	a7,0(a5)
    80005bbe:	9746                	add	a4,a4,a7
    80005bc0:	40000613          	li	a2,1024
    80005bc4:	c710                	sw	a2,8(a4)
  if(write)
    80005bc6:	001b3613          	seqz	a2,s6
    80005bca:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005bce:	8e4d                	or	a2,a2,a1
    80005bd0:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005bd4:	fa842603          	lw	a2,-88(s0)
    80005bd8:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005bdc:	00451813          	slli	a6,a0,0x4
    80005be0:	02080813          	addi	a6,a6,32
    80005be4:	983e                	add	a6,a6,a5
    80005be6:	577d                	li	a4,-1
    80005be8:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80005bec:	0612                	slli	a2,a2,0x4
    80005bee:	98b2                	add	a7,a7,a2
    80005bf0:	03068713          	addi	a4,a3,48
    80005bf4:	973e                	add	a4,a4,a5
    80005bf6:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005bfa:	6398                	ld	a4,0(a5)
    80005bfc:	9732                	add	a4,a4,a2
    80005bfe:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005c00:	4689                	li	a3,2
    80005c02:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005c06:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005c0a:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80005c0e:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005c12:	6794                	ld	a3,8(a5)
    80005c14:	0026d703          	lhu	a4,2(a3)
    80005c18:	8b1d                	andi	a4,a4,7
    80005c1a:	0706                	slli	a4,a4,0x1
    80005c1c:	96ba                	add	a3,a3,a4
    80005c1e:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005c22:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005c26:	6798                	ld	a4,8(a5)
    80005c28:	00275783          	lhu	a5,2(a4)
    80005c2c:	2785                	addiw	a5,a5,1
    80005c2e:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005c32:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005c36:	100017b7          	lui	a5,0x10001
    80005c3a:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80005c3e:	0049a783          	lw	a5,4(s3)
    sleep(b, &disk.vdisk_lock);
    80005c42:	0001b917          	auipc	s2,0x1b
    80005c46:	02e90913          	addi	s2,s2,46 # 80020c70 <disk+0x128>
  while(b->disk == 1) {
    80005c4a:	84ae                	mv	s1,a1
    80005c4c:	00b79a63          	bne	a5,a1,80005c60 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80005c50:	85ca                	mv	a1,s2
    80005c52:	854e                	mv	a0,s3
    80005c54:	b1efc0ef          	jal	80001f72 <sleep>
  while(b->disk == 1) {
    80005c58:	0049a783          	lw	a5,4(s3)
    80005c5c:	fe978ae3          	beq	a5,s1,80005c50 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80005c60:	fa042903          	lw	s2,-96(s0)
    80005c64:	00491713          	slli	a4,s2,0x4
    80005c68:	02070713          	addi	a4,a4,32
    80005c6c:	0001b797          	auipc	a5,0x1b
    80005c70:	edc78793          	addi	a5,a5,-292 # 80020b48 <disk>
    80005c74:	97ba                	add	a5,a5,a4
    80005c76:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005c7a:	0001b997          	auipc	s3,0x1b
    80005c7e:	ece98993          	addi	s3,s3,-306 # 80020b48 <disk>
    80005c82:	00491713          	slli	a4,s2,0x4
    80005c86:	0009b783          	ld	a5,0(s3)
    80005c8a:	97ba                	add	a5,a5,a4
    80005c8c:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005c90:	854a                	mv	a0,s2
    80005c92:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005c96:	bddff0ef          	jal	80005872 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005c9a:	8885                	andi	s1,s1,1
    80005c9c:	f0fd                	bnez	s1,80005c82 <virtio_disk_rw+0x1d2>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005c9e:	0001b517          	auipc	a0,0x1b
    80005ca2:	fd250513          	addi	a0,a0,-46 # 80020c70 <disk+0x128>
    80005ca6:	81cfb0ef          	jal	80000cc2 <release>
}
    80005caa:	60e6                	ld	ra,88(sp)
    80005cac:	6446                	ld	s0,80(sp)
    80005cae:	64a6                	ld	s1,72(sp)
    80005cb0:	6906                	ld	s2,64(sp)
    80005cb2:	79e2                	ld	s3,56(sp)
    80005cb4:	7a42                	ld	s4,48(sp)
    80005cb6:	7aa2                	ld	s5,40(sp)
    80005cb8:	7b02                	ld	s6,32(sp)
    80005cba:	6be2                	ld	s7,24(sp)
    80005cbc:	6c42                	ld	s8,16(sp)
    80005cbe:	6125                	addi	sp,sp,96
    80005cc0:	8082                	ret

0000000080005cc2 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005cc2:	1101                	addi	sp,sp,-32
    80005cc4:	ec06                	sd	ra,24(sp)
    80005cc6:	e822                	sd	s0,16(sp)
    80005cc8:	e426                	sd	s1,8(sp)
    80005cca:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005ccc:	0001b497          	auipc	s1,0x1b
    80005cd0:	e7c48493          	addi	s1,s1,-388 # 80020b48 <disk>
    80005cd4:	0001b517          	auipc	a0,0x1b
    80005cd8:	f9c50513          	addi	a0,a0,-100 # 80020c70 <disk+0x128>
    80005cdc:	f53fa0ef          	jal	80000c2e <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005ce0:	100017b7          	lui	a5,0x10001
    80005ce4:	53bc                	lw	a5,96(a5)
    80005ce6:	8b8d                	andi	a5,a5,3
    80005ce8:	10001737          	lui	a4,0x10001
    80005cec:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    80005cee:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005cf2:	689c                	ld	a5,16(s1)
    80005cf4:	0204d703          	lhu	a4,32(s1)
    80005cf8:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005cfc:	04f70863          	beq	a4,a5,80005d4c <virtio_disk_intr+0x8a>
    __sync_synchronize();
    80005d00:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005d04:	6898                	ld	a4,16(s1)
    80005d06:	0204d783          	lhu	a5,32(s1)
    80005d0a:	8b9d                	andi	a5,a5,7
    80005d0c:	078e                	slli	a5,a5,0x3
    80005d0e:	97ba                	add	a5,a5,a4
    80005d10:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005d12:	00479713          	slli	a4,a5,0x4
    80005d16:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    80005d1a:	9726                	add	a4,a4,s1
    80005d1c:	01074703          	lbu	a4,16(a4)
    80005d20:	e329                	bnez	a4,80005d62 <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005d22:	0792                	slli	a5,a5,0x4
    80005d24:	02078793          	addi	a5,a5,32
    80005d28:	97a6                	add	a5,a5,s1
    80005d2a:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005d2c:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005d30:	a8efc0ef          	jal	80001fbe <wakeup>

    disk.used_idx += 1;
    80005d34:	0204d783          	lhu	a5,32(s1)
    80005d38:	2785                	addiw	a5,a5,1
    80005d3a:	17c2                	slli	a5,a5,0x30
    80005d3c:	93c1                	srli	a5,a5,0x30
    80005d3e:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80005d42:	6898                	ld	a4,16(s1)
    80005d44:	00275703          	lhu	a4,2(a4)
    80005d48:	faf71ce3          	bne	a4,a5,80005d00 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005d4c:	0001b517          	auipc	a0,0x1b
    80005d50:	f2450513          	addi	a0,a0,-220 # 80020c70 <disk+0x128>
    80005d54:	f6ffa0ef          	jal	80000cc2 <release>
}
    80005d58:	60e2                	ld	ra,24(sp)
    80005d5a:	6442                	ld	s0,16(sp)
    80005d5c:	64a2                	ld	s1,8(sp)
    80005d5e:	6105                	addi	sp,sp,32
    80005d60:	8082                	ret
      panic("virtio_disk_intr status");
    80005d62:	00002517          	auipc	a0,0x2
    80005d66:	9a650513          	addi	a0,a0,-1626 # 80007708 <etext+0x708>
    80005d6a:	ac1fa0ef          	jal	8000082a <panic>

0000000080005d6e <event_table_init>:
#include "event_table.h"

struct event_table event_table;
int event_table_enabled = 0;

void event_table_init(void) {
    80005d6e:	1141                	addi	sp,sp,-16
    80005d70:	e406                	sd	ra,8(sp)
    80005d72:	e022                	sd	s0,0(sp)
    80005d74:	0800                	addi	s0,sp,16
    initlock(&event_table.lock, "event_table_lock");
    80005d76:	00002597          	auipc	a1,0x2
    80005d7a:	9aa58593          	addi	a1,a1,-1622 # 80007720 <etext+0x720>
    80005d7e:	0001b517          	auipc	a0,0x1b
    80005d82:	f0a50513          	addi	a0,a0,-246 # 80020c88 <event_table>
    80005d86:	e1ffa0ef          	jal	80000ba4 <initlock>
    event_table.fork_count = 0;
    80005d8a:	01966797          	auipc	a5,0x1966
    80005d8e:	efe78793          	addi	a5,a5,-258 # 8196bc88 <event_table+0x194b000>
    80005d92:	0007ac23          	sw	zero,24(a5)
    event_table.ctx_count = 0;
    80005d96:	0007ae23          	sw	zero,28(a5)
    event_table.syscall_count = 0;
    80005d9a:	0207a023          	sw	zero,32(a5)
}
    80005d9e:	60a2                	ld	ra,8(sp)
    80005da0:	6402                	ld	s0,0(sp)
    80005da2:	0141                	addi	sp,sp,16
    80005da4:	8082                	ret

0000000080005da6 <event_table_clear>:

void event_table_clear(void) {
    80005da6:	1141                	addi	sp,sp,-16
    80005da8:	e406                	sd	ra,8(sp)
    80005daa:	e022                	sd	s0,0(sp)
    80005dac:	0800                	addi	s0,sp,16
    acquire(&event_table.lock);
    80005dae:	0001b517          	auipc	a0,0x1b
    80005db2:	eda50513          	addi	a0,a0,-294 # 80020c88 <event_table>
    80005db6:	e79fa0ef          	jal	80000c2e <acquire>
    event_table.fork_count = 0;
    80005dba:	01966797          	auipc	a5,0x1966
    80005dbe:	ece78793          	addi	a5,a5,-306 # 8196bc88 <event_table+0x194b000>
    80005dc2:	0007ac23          	sw	zero,24(a5)
    event_table.ctx_count = 0;
    80005dc6:	0007ae23          	sw	zero,28(a5)
    event_table.syscall_count = 0;
    80005dca:	0207a023          	sw	zero,32(a5)
    release(&event_table.lock);
    80005dce:	0001b517          	auipc	a0,0x1b
    80005dd2:	eba50513          	addi	a0,a0,-326 # 80020c88 <event_table>
    80005dd6:	eedfa0ef          	jal	80000cc2 <release>
}
    80005dda:	60a2                	ld	ra,8(sp)
    80005ddc:	6402                	ld	s0,0(sp)
    80005dde:	0141                	addi	sp,sp,16
    80005de0:	8082                	ret

0000000080005de2 <log_fork>:

void log_fork(int parent_pid, char *parent_name, int child_pid, char *child_name, uint64 cycle) {
    if (!event_table_enabled) return;
    80005de2:	00002797          	auipc	a5,0x2
    80005de6:	b5e7a783          	lw	a5,-1186(a5) # 80007940 <event_table_enabled>
    80005dea:	e391                	bnez	a5,80005dee <log_fork+0xc>
    80005dec:	8082                	ret
void log_fork(int parent_pid, char *parent_name, int child_pid, char *child_name, uint64 cycle) {
    80005dee:	7139                	addi	sp,sp,-64
    80005df0:	fc06                	sd	ra,56(sp)
    80005df2:	f822                	sd	s0,48(sp)
    80005df4:	f426                	sd	s1,40(sp)
    80005df6:	f04a                	sd	s2,32(sp)
    80005df8:	ec4e                	sd	s3,24(sp)
    80005dfa:	e852                	sd	s4,16(sp)
    80005dfc:	e456                	sd	s5,8(sp)
    80005dfe:	0080                	addi	s0,sp,64
    80005e00:	84aa                	mv	s1,a0
    80005e02:	8aae                	mv	s5,a1
    80005e04:	8932                	mv	s2,a2
    80005e06:	8a36                	mv	s4,a3
    80005e08:	89ba                	mv	s3,a4

    acquire(&event_table.lock);
    80005e0a:	0001b517          	auipc	a0,0x1b
    80005e0e:	e7e50513          	addi	a0,a0,-386 # 80020c88 <event_table>
    80005e12:	e1dfa0ef          	jal	80000c2e <acquire>
    if (event_table.fork_count < MAX_EVENT_LOG) {
    80005e16:	01966717          	auipc	a4,0x1966
    80005e1a:	e8a72703          	lw	a4,-374(a4) # 8196bca0 <event_table+0x194b018>
    80005e1e:	6789                	lui	a5,0x2
    80005e20:	8ff78793          	addi	a5,a5,-1793 # 18ff <_entry-0x7fffe701>
    80005e24:	06e7c863          	blt	a5,a4,80005e94 <log_fork+0xb2>
        struct fork_event *e = &event_table.fork_entries[event_table.fork_count++];
    80005e28:	0017079b          	addiw	a5,a4,1
    80005e2c:	01966697          	auipc	a3,0x1966
    80005e30:	e6f6aa23          	sw	a5,-396(a3) # 8196bca0 <event_table+0x194b018>
        e->parent_pid = parent_pid;
    80005e34:	00171793          	slli	a5,a4,0x1
    80005e38:	00e786b3          	add	a3,a5,a4
    80005e3c:	0692                	slli	a3,a3,0x4
    80005e3e:	0001b817          	auipc	a6,0x1b
    80005e42:	e4a80813          	addi	a6,a6,-438 # 80020c88 <event_table>
    80005e46:	96c2                	add	a3,a3,a6
    80005e48:	d284                	sw	s1,32(a3)
        e->child_pid = child_pid;
    80005e4a:	0326aa23          	sw	s2,52(a3)
        e->cycle = cycle;
    80005e4e:	0136bc23          	sd	s3,24(a3)
        safestrcpy(e->parent_name, parent_name, sizeof(e->parent_name));
    80005e52:	97ba                	add	a5,a5,a4
    80005e54:	00479913          	slli	s2,a5,0x4
    80005e58:	02490513          	addi	a0,s2,36
    80005e5c:	4641                	li	a2,16
    80005e5e:	85d6                	mv	a1,s5
    80005e60:	84c2                	mv	s1,a6
    80005e62:	9542                	add	a0,a0,a6
    80005e64:	feffa0ef          	jal	80000e52 <safestrcpy>
        safestrcpy(e->child_name, child_name, sizeof(e->child_name));
    80005e68:	03890513          	addi	a0,s2,56
    80005e6c:	4641                	li	a2,16
    80005e6e:	85d2                	mv	a1,s4
    80005e70:	9526                	add	a0,a0,s1
    80005e72:	fe1fa0ef          	jal	80000e52 <safestrcpy>
    } else {
        // Optionally, could log that we dropped an event
        printf("Event table full, dropping fork event\n");
    }
    release(&event_table.lock);
    80005e76:	0001b517          	auipc	a0,0x1b
    80005e7a:	e1250513          	addi	a0,a0,-494 # 80020c88 <event_table>
    80005e7e:	e45fa0ef          	jal	80000cc2 <release>
}
    80005e82:	70e2                	ld	ra,56(sp)
    80005e84:	7442                	ld	s0,48(sp)
    80005e86:	74a2                	ld	s1,40(sp)
    80005e88:	7902                	ld	s2,32(sp)
    80005e8a:	69e2                	ld	s3,24(sp)
    80005e8c:	6a42                	ld	s4,16(sp)
    80005e8e:	6aa2                	ld	s5,8(sp)
    80005e90:	6121                	addi	sp,sp,64
    80005e92:	8082                	ret
        printf("Event table full, dropping fork event\n");
    80005e94:	00002517          	auipc	a0,0x2
    80005e98:	8a450513          	addi	a0,a0,-1884 # 80007738 <etext+0x738>
    80005e9c:	e64fa0ef          	jal	80000500 <printf>
    80005ea0:	bfd9                	j	80005e76 <log_fork+0x94>

0000000080005ea2 <log_ctx>:

void log_ctx(int cpu_pid, int to_pid, char *to_name, uint64 cycle) {
  if (!event_table_enabled) return;
    80005ea2:	00002797          	auipc	a5,0x2
    80005ea6:	a9e7a783          	lw	a5,-1378(a5) # 80007940 <event_table_enabled>
    80005eaa:	e391                	bnez	a5,80005eae <log_ctx+0xc>
    80005eac:	8082                	ret
void log_ctx(int cpu_pid, int to_pid, char *to_name, uint64 cycle) {
    80005eae:	7179                	addi	sp,sp,-48
    80005eb0:	f406                	sd	ra,40(sp)
    80005eb2:	f022                	sd	s0,32(sp)
    80005eb4:	ec26                	sd	s1,24(sp)
    80005eb6:	e84a                	sd	s2,16(sp)
    80005eb8:	e44e                	sd	s3,8(sp)
    80005eba:	e052                	sd	s4,0(sp)
    80005ebc:	1800                	addi	s0,sp,48
    80005ebe:	84aa                	mv	s1,a0
    80005ec0:	892e                	mv	s2,a1
    80005ec2:	8a32                	mv	s4,a2
    80005ec4:	89b6                	mv	s3,a3

  acquire(&event_table.lock);
    80005ec6:	0001b517          	auipc	a0,0x1b
    80005eca:	dc250513          	addi	a0,a0,-574 # 80020c88 <event_table>
    80005ece:	d61fa0ef          	jal	80000c2e <acquire>
  if (event_table.ctx_count < MAX_EVENT_LOG * 64) {
    80005ed2:	01966797          	auipc	a5,0x1966
    80005ed6:	dd27a783          	lw	a5,-558(a5) # 8196bca4 <event_table+0x194b01c>
    80005eda:	00064737          	lui	a4,0x64
    80005ede:	04e7df63          	bge	a5,a4,80005f3c <log_ctx+0x9a>
    struct ctx_event *e = &event_table.ctx_entries[event_table.ctx_count++];
    80005ee2:	0001b517          	auipc	a0,0x1b
    80005ee6:	da650513          	addi	a0,a0,-602 # 80020c88 <event_table>
    80005eea:	0017871b          	addiw	a4,a5,1
    80005eee:	01966697          	auipc	a3,0x1966
    80005ef2:	dae6ab23          	sw	a4,-586(a3) # 8196bca4 <event_table+0x194b01c>
    e->cpu_id = cpu_pid;
    80005ef6:	00579693          	slli	a3,a5,0x5
    80005efa:	96aa                	add	a3,a3,a0
    80005efc:	0004b737          	lui	a4,0x4b
    80005f00:	9736                	add	a4,a4,a3
    80005f02:	cf04                	sw	s1,24(a4)
    e->to_pid   = to_pid;
    80005f04:	01272e23          	sw	s2,28(a4) # 4b01c <_entry-0x7ffb4fe4>
    e->cycle = cycle;
    80005f08:	6709                	lui	a4,0x2
    80005f0a:	58170713          	addi	a4,a4,1409 # 2581 <_entry-0x7fffda7f>
    80005f0e:	97ba                	add	a5,a5,a4
    80005f10:	0796                	slli	a5,a5,0x5
    80005f12:	953e                	add	a0,a0,a5
    80005f14:	01353823          	sd	s3,16(a0)
    safestrcpy(e->to_name, to_name, sizeof(e->to_name));
    80005f18:	4641                	li	a2,16
    80005f1a:	85d2                	mv	a1,s4
    80005f1c:	f37fa0ef          	jal	80000e52 <safestrcpy>
  } else {
    // Optionally, could log that we dropped an event
    printf("Event table full, dropping ctx event\n");
  }
  release(&event_table.lock);
    80005f20:	0001b517          	auipc	a0,0x1b
    80005f24:	d6850513          	addi	a0,a0,-664 # 80020c88 <event_table>
    80005f28:	d9bfa0ef          	jal	80000cc2 <release>
}
    80005f2c:	70a2                	ld	ra,40(sp)
    80005f2e:	7402                	ld	s0,32(sp)
    80005f30:	64e2                	ld	s1,24(sp)
    80005f32:	6942                	ld	s2,16(sp)
    80005f34:	69a2                	ld	s3,8(sp)
    80005f36:	6a02                	ld	s4,0(sp)
    80005f38:	6145                	addi	sp,sp,48
    80005f3a:	8082                	ret
    printf("Event table full, dropping ctx event\n");
    80005f3c:	00002517          	auipc	a0,0x2
    80005f40:	82450513          	addi	a0,a0,-2012 # 80007760 <etext+0x760>
    80005f44:	dbcfa0ef          	jal	80000500 <printf>
    80005f48:	bfe1                	j	80005f20 <log_ctx+0x7e>

0000000080005f4a <log_syscall>:

void log_syscall(int pid, char *proc_name, int sysnum, uint64 cycle) {
  if (!event_table_enabled) return;
    80005f4a:	00002797          	auipc	a5,0x2
    80005f4e:	9f67a783          	lw	a5,-1546(a5) # 80007940 <event_table_enabled>
    80005f52:	e391                	bnez	a5,80005f56 <log_syscall+0xc>
    80005f54:	8082                	ret
void log_syscall(int pid, char *proc_name, int sysnum, uint64 cycle) {
    80005f56:	7179                	addi	sp,sp,-48
    80005f58:	f406                	sd	ra,40(sp)
    80005f5a:	f022                	sd	s0,32(sp)
    80005f5c:	ec26                	sd	s1,24(sp)
    80005f5e:	e84a                	sd	s2,16(sp)
    80005f60:	e44e                	sd	s3,8(sp)
    80005f62:	e052                	sd	s4,0(sp)
    80005f64:	1800                	addi	s0,sp,48
    80005f66:	84aa                	mv	s1,a0
    80005f68:	8a2e                	mv	s4,a1
    80005f6a:	8932                	mv	s2,a2
    80005f6c:	89b6                	mv	s3,a3

  acquire(&event_table.lock);
    80005f6e:	0001b517          	auipc	a0,0x1b
    80005f72:	d1a50513          	addi	a0,a0,-742 # 80020c88 <event_table>
    80005f76:	cb9fa0ef          	jal	80000c2e <acquire>
  if (event_table.syscall_count < MAX_EVENT_LOG * 64) {
    80005f7a:	01966797          	auipc	a5,0x1966
    80005f7e:	d2e7a783          	lw	a5,-722(a5) # 8196bca8 <event_table+0x194b020>
    80005f82:	00064737          	lui	a4,0x64
    80005f86:	06e7d663          	bge	a5,a4,80005ff2 <log_syscall+0xa8>
    struct syscall_event *e = &event_table.syscall_entries[event_table.syscall_count++];
    80005f8a:	0001b517          	auipc	a0,0x1b
    80005f8e:	cfe50513          	addi	a0,a0,-770 # 80020c88 <event_table>
    80005f92:	0017871b          	addiw	a4,a5,1
    80005f96:	01966697          	auipc	a3,0x1966
    80005f9a:	d0e6a923          	sw	a4,-750(a3) # 8196bca8 <event_table+0x194b020>
    e->pid = pid;
    80005f9e:	00579713          	slli	a4,a5,0x5
    80005fa2:	00e50633          	add	a2,a0,a4
    80005fa6:	00ccb6b7          	lui	a3,0xccb
    80005faa:	96b2                	add	a3,a3,a2
    80005fac:	ce84                	sw	s1,24(a3)
    e->sysnum = sysnum;
    80005fae:	000666b7          	lui	a3,0x66
    80005fb2:	58168693          	addi	a3,a3,1409 # 66581 <_entry-0x7ff99a7f>
    80005fb6:	97b6                	add	a5,a5,a3
    80005fb8:	0796                	slli	a5,a5,0x5
    80005fba:	97aa                	add	a5,a5,a0
    80005fbc:	0127a623          	sw	s2,12(a5)
    e->cycle = cycle;
    80005fc0:	0137b823          	sd	s3,16(a5)
    safestrcpy(e->proc_name, proc_name, sizeof(e->proc_name));
    80005fc4:	00ccb7b7          	lui	a5,0xccb
    80005fc8:	07f1                	addi	a5,a5,28 # ccb01c <_entry-0x7f334fe4>
    80005fca:	973e                	add	a4,a4,a5
    80005fcc:	4641                	li	a2,16
    80005fce:	85d2                	mv	a1,s4
    80005fd0:	953a                	add	a0,a0,a4
    80005fd2:	e81fa0ef          	jal	80000e52 <safestrcpy>
  } else {
    // Optionally, could log that we dropped an event
    printf("Event table full, dropping syscall event\n");
  }
  release(&event_table.lock);
    80005fd6:	0001b517          	auipc	a0,0x1b
    80005fda:	cb250513          	addi	a0,a0,-846 # 80020c88 <event_table>
    80005fde:	ce5fa0ef          	jal	80000cc2 <release>
}
    80005fe2:	70a2                	ld	ra,40(sp)
    80005fe4:	7402                	ld	s0,32(sp)
    80005fe6:	64e2                	ld	s1,24(sp)
    80005fe8:	6942                	ld	s2,16(sp)
    80005fea:	69a2                	ld	s3,8(sp)
    80005fec:	6a02                	ld	s4,0(sp)
    80005fee:	6145                	addi	sp,sp,48
    80005ff0:	8082                	ret
    printf("Event table full, dropping syscall event\n");
    80005ff2:	00001517          	auipc	a0,0x1
    80005ff6:	79650513          	addi	a0,a0,1942 # 80007788 <etext+0x788>
    80005ffa:	d06fa0ef          	jal	80000500 <printf>
    80005ffe:	bfe1                	j	80005fd6 <log_syscall+0x8c>

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	12000073          	sfence.vma
    800060a0:	18051073          	csrw	satp,a0
    800060a4:	12000073          	sfence.vma
    800060a8:	02000537          	lui	a0,0x2000
    800060ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060ae:	0536                	slli	a0,a0,0xd
    800060b0:	02853083          	ld	ra,40(a0)
    800060b4:	03053103          	ld	sp,48(a0)
    800060b8:	03853183          	ld	gp,56(a0)
    800060bc:	04053203          	ld	tp,64(a0)
    800060c0:	04853283          	ld	t0,72(a0)
    800060c4:	05053303          	ld	t1,80(a0)
    800060c8:	05853383          	ld	t2,88(a0)
    800060cc:	7120                	ld	s0,96(a0)
    800060ce:	7524                	ld	s1,104(a0)
    800060d0:	7d2c                	ld	a1,120(a0)
    800060d2:	6150                	ld	a2,128(a0)
    800060d4:	6554                	ld	a3,136(a0)
    800060d6:	6958                	ld	a4,144(a0)
    800060d8:	6d5c                	ld	a5,152(a0)
    800060da:	0a053803          	ld	a6,160(a0)
    800060de:	0a853883          	ld	a7,168(a0)
    800060e2:	0b053903          	ld	s2,176(a0)
    800060e6:	0b853983          	ld	s3,184(a0)
    800060ea:	0c053a03          	ld	s4,192(a0)
    800060ee:	0c853a83          	ld	s5,200(a0)
    800060f2:	0d053b03          	ld	s6,208(a0)
    800060f6:	0d853b83          	ld	s7,216(a0)
    800060fa:	0e053c03          	ld	s8,224(a0)
    800060fe:	0e853c83          	ld	s9,232(a0)
    80006102:	0f053d03          	ld	s10,240(a0)
    80006106:	0f853d83          	ld	s11,248(a0)
    8000610a:	10053e03          	ld	t3,256(a0)
    8000610e:	10853e83          	ld	t4,264(a0)
    80006112:	11053f03          	ld	t5,272(a0)
    80006116:	11853f83          	ld	t6,280(a0)
    8000611a:	7928                	ld	a0,112(a0)
    8000611c:	10200073          	sret
	...


user/_probe:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <split_args>:
    int ctx_count[3];
    int sys_count[29];
};

// Split a string by spaces in-place, returns number of tokens
int split_args(char *str, char *args[], int max_args) {
       0:	1141                	addi	sp,sp,-16
       2:	e406                	sd	ra,8(sp)
       4:	e022                	sd	s0,0(sp)
       6:	0800                	addi	s0,sp,16
    int count = 0;
    char *p = str;
    while (*p && count < max_args) {
       8:	00054703          	lbu	a4,0(a0)
       c:	cf29                	beqz	a4,66 <split_args+0x66>
       e:	87aa                	mv	a5,a0
      10:	04c05b63          	blez	a2,66 <split_args+0x66>
    int count = 0;
      14:	4501                	li	a0,0
        while (*p == ' ') p++;        // skip spaces
      16:	02000813          	li	a6,32
      1a:	a039                	j	28 <split_args+0x28>
    while (*p && count < max_args) {
      1c:	05a1                	addi	a1,a1,8
      1e:	0007c703          	lbu	a4,0(a5)
      22:	c339                	beqz	a4,68 <split_args+0x68>
      24:	04c8d263          	bge	a7,a2,68 <split_args+0x68>
        while (*p == ' ') p++;        // skip spaces
      28:	0007c703          	lbu	a4,0(a5)
      2c:	01071763          	bne	a4,a6,3a <split_args+0x3a>
      30:	0785                	addi	a5,a5,1
      32:	0007c703          	lbu	a4,0(a5)
      36:	ff070de3          	beq	a4,a6,30 <split_args+0x30>
        if (*p == 0) break;
      3a:	c71d                	beqz	a4,68 <split_args+0x68>
        args[count++] = p;
      3c:	0015089b          	addiw	a7,a0,1
      40:	8546                	mv	a0,a7
      42:	e19c                	sd	a5,0(a1)
        while (*p && *p != ' ') p++;  // find next space
      44:	0007c703          	lbu	a4,0(a5)
      48:	0df77693          	andi	a3,a4,223
      4c:	c699                	beqz	a3,5a <split_args+0x5a>
      4e:	0785                	addi	a5,a5,1
      50:	0007c703          	lbu	a4,0(a5)
      54:	0df77693          	andi	a3,a4,223
      58:	fafd                	bnez	a3,4e <split_args+0x4e>
        if (*p == ' ') *p++ = 0;      // terminate token
      5a:	fd0711e3          	bne	a4,a6,1c <split_args+0x1c>
      5e:	00078023          	sb	zero,0(a5)
      62:	0785                	addi	a5,a5,1
      64:	bf65                	j	1c <split_args+0x1c>
    int count = 0;
      66:	4501                	li	a0,0
    }
    return count;
}
      68:	60a2                	ld	ra,8(sp)
      6a:	6402                	ld	s0,0(sp)
      6c:	0141                	addi	sp,sp,16
      6e:	8082                	ret

0000000000000070 <ultoa>:

// convert unsigned long to string in decimal
void ultoa(uint64 val, char *buf) {
    char tmp[20];
    int i = 0;
    if (val == 0) {
      70:	c149                	beqz	a0,f2 <ultoa+0x82>
void ultoa(uint64 val, char *buf) {
      72:	7179                	addi	sp,sp,-48
      74:	f406                	sd	ra,40(sp)
      76:	f022                	sd	s0,32(sp)
      78:	1800                	addi	s0,sp,48
      7a:	fd840613          	addi	a2,s0,-40
      7e:	86b2                	mv	a3,a2
        buf[0] = '0';
        buf[1] = 0;
        return;
    }
    while (val > 0) {
        tmp[i++] = '0' + (val % 10);
      80:	ccccd7b7          	lui	a5,0xccccd
      84:	ccd78793          	addi	a5,a5,-819 # ffffffffcccccccd <base+0xffffffffcccc9cad>
      88:	02079893          	slli	a7,a5,0x20
      8c:	98be                	add	a7,a7,a5
    while (val > 0) {
      8e:	4325                	li	t1,9
        tmp[i++] = '0' + (val % 10);
      90:	03153733          	mulhu	a4,a0,a7
      94:	830d                	srli	a4,a4,0x3
      96:	00271793          	slli	a5,a4,0x2
      9a:	97ba                	add	a5,a5,a4
      9c:	0786                	slli	a5,a5,0x1
      9e:	40f507b3          	sub	a5,a0,a5
      a2:	0307879b          	addiw	a5,a5,48
      a6:	00f68023          	sb	a5,0(a3)
        val /= 10;
      aa:	882a                	mv	a6,a0
      ac:	853a                	mv	a0,a4
    while (val > 0) {
      ae:	87b6                	mv	a5,a3
      b0:	0685                	addi	a3,a3,1
      b2:	fd036fe3          	bltu	t1,a6,90 <ultoa+0x20>
      b6:	9f91                	subw	a5,a5,a2
      b8:	2785                	addiw	a5,a5,1
        tmp[i++] = '0' + (val % 10);
      ba:	853e                	mv	a0,a5
    }
    // reverse
    int j = 0;
    while (i > 0) buf[j++] = tmp[--i];
      bc:	04f05263          	blez	a5,100 <ultoa+0x90>
      c0:	fff7869b          	addiw	a3,a5,-1
      c4:	00d60733          	add	a4,a2,a3
      c8:	87ae                	mv	a5,a1
      ca:	00158613          	addi	a2,a1,1
      ce:	1682                	slli	a3,a3,0x20
      d0:	9281                	srli	a3,a3,0x20
      d2:	9636                	add	a2,a2,a3
      d4:	00074683          	lbu	a3,0(a4)
      d8:	00d78023          	sb	a3,0(a5)
      dc:	177d                	addi	a4,a4,-1
      de:	0785                	addi	a5,a5,1
      e0:	fec79ae3          	bne	a5,a2,d4 <ultoa+0x64>
    buf[j] = 0;
      e4:	95aa                	add	a1,a1,a0
      e6:	00058023          	sb	zero,0(a1)
}
      ea:	70a2                	ld	ra,40(sp)
      ec:	7402                	ld	s0,32(sp)
      ee:	6145                	addi	sp,sp,48
      f0:	8082                	ret
        buf[0] = '0';
      f2:	03000793          	li	a5,48
      f6:	00f58023          	sb	a5,0(a1)
        buf[1] = 0;
      fa:	000580a3          	sb	zero,1(a1)
        return;
      fe:	8082                	ret
    int j = 0;
     100:	4501                	li	a0,0
     102:	b7cd                	j	e4 <ultoa+0x74>

0000000000000104 <main>:


int main(int argc, char *argv[]) {
     104:	7159                	addi	sp,sp,-112
     106:	f486                	sd	ra,104(sp)
     108:	f0a2                	sd	s0,96(sp)
     10a:	eca6                	sd	s1,88(sp)
     10c:	e8ca                	sd	s2,80(sp)
     10e:	e4ce                	sd	s3,72(sp)
     110:	e0d2                	sd	s4,64(sp)
     112:	fc56                	sd	s5,56(sp)
     114:	f85a                	sd	s6,48(sp)
     116:	f45e                	sd	s7,40(sp)
     118:	f062                	sd	s8,32(sp)
     11a:	ec66                	sd	s9,24(sp)
     11c:	e86a                	sd	s10,16(sp)
     11e:	e46e                	sd	s11,8(sp)
     120:	1880                	addi	s0,sp,112
     122:	72f9                	lui	t0,0xffffe
     124:	86028293          	addi	t0,t0,-1952 # ffffffffffffd860 <base+0xffffffffffffa840>
     128:	9116                	add	sp,sp,t0

    if (argc < 2) {
     12a:	4785                	li	a5,1
     12c:	02a7da63          	bge	a5,a0,160 <main+0x5c>
     130:	882e                	mv	a6,a1
     132:	00858613          	addi	a2,a1,8
        printf("Usage: probe [-a] [-s] [-c] [-f] <commands>\n");
        exit(1);
    }

    // Parse flags
    int argi = 1;
     136:	8ebe                	mv	t4,a5
    while (argi < argc && argv[argi][0] == '-') {
     138:	02d00e13          	li	t3,45
        char *p = argv[argi] + 1;
        while (*p) {
            switch (*p) {
     13c:	06600713          	li	a4,102
     140:	07300313          	li	t1,115
     144:	06100693          	li	a3,97
     148:	06300893          	li	a7,99
    while (argi < argc && argv[argi][0] == '-') {
     14c:	621c                	ld	a5,0(a2)
     14e:	0007c583          	lbu	a1,0(a5)
     152:	0bc59063          	bne	a1,t3,1f2 <main+0xee>
        while (*p) {
     156:	0017c583          	lbu	a1,1(a5)
     15a:	c9b5                	beqz	a1,1ce <main+0xca>
        char *p = argv[argi] + 1;
     15c:	0785                	addi	a5,a5,1
     15e:	a81d                	j	194 <main+0x90>
        printf("Usage: probe [-a] [-s] [-c] [-f] <commands>\n");
     160:	00002517          	auipc	a0,0x2
     164:	8b850513          	addi	a0,a0,-1864 # 1a18 <malloc+0x100>
     168:	6f8010ef          	jal	1860 <printf>
        exit(1);
     16c:	4505                	li	a0,1
     16e:	274010ef          	jal	13e2 <exit>
            switch (*p) {
     172:	04659563          	bne	a1,t1,1bc <main+0xb8>
            case 'a': flag_all = 1; break;
            case 's': flag_sys = 1; break;
     176:	4585                	li	a1,1
     178:	00003f17          	auipc	t5,0x3
     17c:	e8bf2823          	sw	a1,-368(t5) # 3008 <flag_sys>
     180:	a031                	j	18c <main+0x88>
            case 'a': flag_all = 1; break;
     182:	4585                	li	a1,1
     184:	00003f17          	auipc	t5,0x3
     188:	e8bf2423          	sw	a1,-376(t5) # 300c <flag_all>
            case 'f': flag_fork = 1; break;
            default:
                printf("Unknown flag: -%c\n", *p);
                exit(1);
            }
            p++;
     18c:	0785                	addi	a5,a5,1
        while (*p) {
     18e:	0007c583          	lbu	a1,0(a5)
     192:	cd95                	beqz	a1,1ce <main+0xca>
            switch (*p) {
     194:	00e58e63          	beq	a1,a4,1b0 <main+0xac>
     198:	fcb76de3          	bltu	a4,a1,172 <main+0x6e>
     19c:	fed583e3          	beq	a1,a3,182 <main+0x7e>
     1a0:	01159e63          	bne	a1,a7,1bc <main+0xb8>
            case 'c': flag_ctx = 1; break;
     1a4:	4585                	li	a1,1
     1a6:	00003f17          	auipc	t5,0x3
     1aa:	e4bf2f23          	sw	a1,-418(t5) # 3004 <flag_ctx>
     1ae:	bff9                	j	18c <main+0x88>
            case 'f': flag_fork = 1; break;
     1b0:	4585                	li	a1,1
     1b2:	00003f17          	auipc	t5,0x3
     1b6:	e4bf2723          	sw	a1,-434(t5) # 3000 <flag_fork>
     1ba:	bfc9                	j	18c <main+0x88>
                printf("Unknown flag: -%c\n", *p);
     1bc:	00002517          	auipc	a0,0x2
     1c0:	88c50513          	addi	a0,a0,-1908 # 1a48 <malloc+0x130>
     1c4:	69c010ef          	jal	1860 <printf>
                exit(1);
     1c8:	4505                	li	a0,1
     1ca:	218010ef          	jal	13e2 <exit>
        }
        argi++;
     1ce:	2e85                	addiw	t4,t4,1
    while (argi < argc && argv[argi][0] == '-') {
     1d0:	0621                	addi	a2,a2,8
     1d2:	f7d51de3          	bne	a0,t4,14c <main+0x48>
    }

    // If -a is set, enable all individual flags
    if (flag_all) {
     1d6:	00003797          	auipc	a5,0x3
     1da:	e367a783          	lw	a5,-458(a5) # 300c <flag_all>
     1de:	e385                	bnez	a5,1fe <main+0xfa>
        flag_sys = flag_ctx = flag_fork = 1;
    }

    if (argi >= argc) {
        printf("No commands provided.\n");
     1e0:	00002517          	auipc	a0,0x2
     1e4:	88050513          	addi	a0,a0,-1920 # 1a60 <malloc+0x148>
     1e8:	678010ef          	jal	1860 <printf>
        exit(1);
     1ec:	4505                	li	a0,1
     1ee:	1f4010ef          	jal	13e2 <exit>
    if (flag_all) {
     1f2:	00003797          	auipc	a5,0x3
     1f6:	e1a7a783          	lw	a5,-486(a5) # 300c <flag_all>
     1fa:	c385                	beqz	a5,21a <main+0x116>
     1fc:	a011                	j	200 <main+0xfc>
     1fe:	8eaa                	mv	t4,a0
        flag_sys = flag_ctx = flag_fork = 1;
     200:	4785                	li	a5,1
     202:	00003717          	auipc	a4,0x3
     206:	def72f23          	sw	a5,-514(a4) # 3000 <flag_fork>
     20a:	00003717          	auipc	a4,0x3
     20e:	def72d23          	sw	a5,-518(a4) # 3004 <flag_ctx>
     212:	00003717          	auipc	a4,0x3
     216:	def72b23          	sw	a5,-522(a4) # 3008 <flag_sys>
    if (argi >= argc) {
     21a:	fcaed3e3          	bge	t4,a0,1e0 <main+0xdc>
    }

    char *commands_str = argv[argi];
     21e:	003e9793          	slli	a5,t4,0x3
     222:	97c2                	add	a5,a5,a6
     224:	0007b903          	ld	s2,0(a5)
    char *cmds[MAX_CMDS];
    int cmd_count = 0;

    int start = 0;
    int len = 0;
    while (commands_str[len]) len++;
     228:	4781                	li	a5,0
     22a:	86be                	mv	a3,a5
     22c:	0785                	addi	a5,a5,1
     22e:	00f90733          	add	a4,s2,a5
     232:	fff74703          	lbu	a4,-1(a4)
     236:	fb75                	bnez	a4,22a <main+0x126>
     238:	0006879b          	sext.w	a5,a3
     23c:	8b3e                	mv	s6,a5

    // Split commands by ',' and replace '--' with spaces
    for (int i = 0; i <= len; i++) {
     23e:	0e07cb63          	bltz	a5,334 <main+0x230>
     242:	4481                	li	s1,0
    int start = 0;
     244:	4a81                	li	s5,0
    int cmd_count = 0;
     246:	4b81                	li	s7,0
            }

            int j = 0;
            int k = start;
            while (k < i && j < MAX_CMD_LEN - 1) {
                if (commands_str[k] == '-' && commands_str[k + 1] == '-') {
     248:	02d00993          	li	s3,45
                    cmd[j++] = ' ';
     24c:	02000a13          	li	s4,32
     250:	a859                	j	2e6 <main+0x1e2>
                printf("malloc failed\n");
     252:	00002517          	auipc	a0,0x2
     256:	82650513          	addi	a0,a0,-2010 # 1a78 <malloc+0x160>
     25a:	606010ef          	jal	1860 <printf>
                exit(1);
     25e:	4505                	li	a0,1
     260:	182010ef          	jal	13e2 <exit>
                    k += 2;
                } else {
                    cmd[j++] = commands_str[k++];
     264:	2a85                	addiw	s5,s5,1
     266:	863e                	mv	a2,a5
     268:	00d70023          	sb	a3,0(a4)
            while (k < i && j < MAX_CMD_LEN - 1) {
     26c:	2785                	addiw	a5,a5,1
     26e:	0705                	addi	a4,a4,1
     270:	02bad663          	bge	s5,a1,29c <main+0x198>
     274:	07f62693          	slti	a3,a2,127
     278:	c295                	beqz	a3,29c <main+0x198>
                if (commands_str[k] == '-' && commands_str[k + 1] == '-') {
     27a:	015906b3          	add	a3,s2,s5
     27e:	0006c683          	lbu	a3,0(a3)
     282:	ff3691e3          	bne	a3,s3,264 <main+0x160>
     286:	01590633          	add	a2,s2,s5
     28a:	00164603          	lbu	a2,1(a2)
     28e:	fd361be3          	bne	a2,s3,264 <main+0x160>
                    cmd[j++] = ' ';
     292:	863e                	mv	a2,a5
     294:	01470023          	sb	s4,0(a4)
                    k += 2;
     298:	2a89                	addiw	s5,s5,2
     29a:	bfc9                	j	26c <main+0x168>
                }
            }
            cmd[j] = 0;
     29c:	962a                	add	a2,a2,a0
     29e:	00060023          	sb	zero,0(a2)

            // Trim leading spaces
            int t = 0;
            while (cmd[t] == ' ') t++;
     2a2:	00054783          	lbu	a5,0(a0)
     2a6:	01479d63          	bne	a5,s4,2c0 <main+0x1bc>
     2aa:	00150793          	addi	a5,a0,1
     2ae:	86be                	mv	a3,a5
     2b0:	0785                	addi	a5,a5,1
     2b2:	fff7c703          	lbu	a4,-1(a5)
     2b6:	ff470ce3          	beq	a4,s4,2ae <main+0x1aa>
     2ba:	9e89                	subw	a3,a3,a0
            if (t > 0) {
     2bc:	06d04a63          	bgtz	a3,330 <main+0x22c>
                int s = 0;
                while (cmd[t]) cmd[s++] = cmd[t++];
                cmd[s] = 0;
            }

            cmds[cmd_count++] = cmd;
     2c0:	003b9793          	slli	a5,s7,0x3
     2c4:	fc078793          	addi	a5,a5,-64
     2c8:	fd040693          	addi	a3,s0,-48
     2cc:	97b6                	add	a5,a5,a3
     2ce:	f8a7b023          	sd	a0,-128(a5)
            start = i + 1;
     2d2:	00148a9b          	addiw	s5,s1,1
            cmds[cmd_count++] = cmd;
     2d6:	001b879b          	addiw	a5,s7,1
     2da:	8bbe                	mv	s7,a5
    for (int i = 0; i <= len; i++) {
     2dc:	0485                	addi	s1,s1,1
     2de:	0004879b          	sext.w	a5,s1
     2e2:	04fb4a63          	blt	s6,a5,336 <main+0x232>
        if (commands_str[i] == ',' || commands_str[i] == '\0') {
     2e6:	009907b3          	add	a5,s2,s1
     2ea:	0007c783          	lbu	a5,0(a5)
     2ee:	fd478713          	addi	a4,a5,-44
     2f2:	c311                	beqz	a4,2f6 <main+0x1f2>
     2f4:	f7e5                	bnez	a5,2dc <main+0x1d8>
            char *cmd = malloc(MAX_CMD_LEN);
     2f6:	08000513          	li	a0,128
     2fa:	61e010ef          	jal	1918 <malloc>
            if (!cmd) {
     2fe:	d931                	beqz	a0,252 <main+0x14e>
            while (k < i && j < MAX_CMD_LEN - 1) {
     300:	0004859b          	sext.w	a1,s1
     304:	872a                	mv	a4,a0
     306:	4785                	li	a5,1
            int j = 0;
     308:	4601                	li	a2,0
            while (k < i && j < MAX_CMD_LEN - 1) {
     30a:	f6bac8e3          	blt	s5,a1,27a <main+0x176>
     30e:	b779                	j	29c <main+0x198>
                while (cmd[t]) cmd[s++] = cmd[t++];
     310:	00f50633          	add	a2,a0,a5
     314:	00e60023          	sb	a4,0(a2)
     318:	0785                	addi	a5,a5,1
     31a:	00f68733          	add	a4,a3,a5
     31e:	972a                	add	a4,a4,a0
     320:	00074703          	lbu	a4,0(a4)
     324:	f775                	bnez	a4,310 <main+0x20c>
                cmd[s] = 0;
     326:	2781                	sext.w	a5,a5
     328:	97aa                	add	a5,a5,a0
     32a:	00078023          	sb	zero,0(a5)
     32e:	bf49                	j	2c0 <main+0x1bc>
     330:	4781                	li	a5,0
     332:	b7e5                	j	31a <main+0x216>
    int cmd_count = 0;
     334:	4b81                	li	s7,0
        }
    }

    logset(1); // Enable event logging
     336:	4505                	li	a0,1
     338:	152010ef          	jal	148a <logset>

    // Read counters before running the targetted commands
    uint64 c0 = pmuread(0);  // cycles
     33c:	4501                	li	a0,0
     33e:	144010ef          	jal	1482 <pmuread>
     342:	8c2a                	mv	s8,a0
    uint64 i0 = pmuread(1);  // instret
     344:	4505                	li	a0,1
     346:	13c010ef          	jal	1482 <pmuread>
     34a:	8caa                	mv	s9,a0

    // Execute each command
    for (int i = 0; i < cmd_count; i++) {
     34c:	4481                	li	s1,0
     34e:	895e                	mv	s2,s7
     350:	0924db63          	bge	s1,s2,3e6 <main+0x2e2>
        int pid = fork();
     354:	086010ef          	jal	13da <fork>
        if (pid < 0) {
     358:	00054863          	bltz	a0,368 <main+0x264>
            printf("fork failed for command %d: %s\n", i, cmds[i]);
            exit(1);
        } else if (pid == 0) {
     35c:	c90d                	beqz	a0,38e <main+0x28a>
            exec(args[0], args);
            // If exec returns, error occurred
            printf("exec failed for command %d: %s\n", i, cmds[i]);
            exit(1);
        } else {
            wait(0); // Parent waits for child        
     35e:	4501                	li	a0,0
     360:	08a010ef          	jal	13ea <wait>
    for (int i = 0; i < cmd_count; i++) {
     364:	2485                	addiw	s1,s1,1
     366:	b7ed                	j	350 <main+0x24c>
            printf("fork failed for command %d: %s\n", i, cmds[i]);
     368:	00349793          	slli	a5,s1,0x3
     36c:	fc078793          	addi	a5,a5,-64
     370:	fd040713          	addi	a4,s0,-48
     374:	97ba                	add	a5,a5,a4
     376:	f807b603          	ld	a2,-128(a5)
     37a:	85a6                	mv	a1,s1
     37c:	00001517          	auipc	a0,0x1
     380:	70c50513          	addi	a0,a0,1804 # 1a88 <malloc+0x170>
     384:	4dc010ef          	jal	1860 <printf>
            exit(1);
     388:	4505                	li	a0,1
     38a:	058010ef          	jal	13e2 <exit>
            int arg_count = split_args(cmds[i], args, MAX_CMDS);
     38e:	00349793          	slli	a5,s1,0x3
     392:	fc078793          	addi	a5,a5,-64
     396:	fd040713          	addi	a4,s0,-48
     39a:	97ba                	add	a5,a5,a4
     39c:	f807b983          	ld	s3,-128(a5)
     3a0:	7a79                	lui	s4,0xffffe
     3a2:	860a0793          	addi	a5,s4,-1952 # ffffffffffffd860 <base+0xffffffffffffa840>
     3a6:	00878933          	add	s2,a5,s0
     3aa:	4641                	li	a2,16
     3ac:	85ca                	mv	a1,s2
     3ae:	854e                	mv	a0,s3
     3b0:	c51ff0ef          	jal	0 <split_args>
            args[arg_count] = 0; // Null-terminate
     3b4:	f90a0793          	addi	a5,s4,-112
     3b8:	00878733          	add	a4,a5,s0
     3bc:	00351793          	slli	a5,a0,0x3
     3c0:	97ba                	add	a5,a5,a4
     3c2:	8c07b823          	sd	zero,-1840(a5)
            exec(args[0], args);
     3c6:	85ca                	mv	a1,s2
     3c8:	8d073503          	ld	a0,-1840(a4)
     3cc:	04e010ef          	jal	141a <exec>
            printf("exec failed for command %d: %s\n", i, cmds[i]);
     3d0:	864e                	mv	a2,s3
     3d2:	85a6                	mv	a1,s1
     3d4:	00001517          	auipc	a0,0x1
     3d8:	6d450513          	addi	a0,a0,1748 # 1aa8 <malloc+0x190>
     3dc:	484010ef          	jal	1860 <printf>
            exit(1);
     3e0:	4505                	li	a0,1
     3e2:	000010ef          	jal	13e2 <exit>
        }
    }

    // Read counters after running the targetted commands
    uint64 c1 = pmuread(0);  // cycles
     3e6:	4501                	li	a0,0
     3e8:	09a010ef          	jal	1482 <pmuread>
     3ec:	77f9                	lui	a5,0xffffe
     3ee:	82078793          	addi	a5,a5,-2016 # ffffffffffffd820 <base+0xffffffffffffa800>
     3f2:	97a2                	add	a5,a5,s0
     3f4:	e388                	sd	a0,0(a5)
    uint64 i1 = pmuread(1);  // instret
     3f6:	4505                	li	a0,1
     3f8:	08a010ef          	jal	1482 <pmuread>
     3fc:	77f9                	lui	a5,0xffffe
     3fe:	81878793          	addi	a5,a5,-2024 # ffffffffffffd818 <base+0xffffffffffffa7f8>
     402:	97a2                	add	a5,a5,s0
     404:	e388                	sd	a0,0(a5)

    logset(0); // Disable event logging
     406:	4501                	li	a0,0
     408:	082010ef          	jal	148a <logset>

    // Free memory
    for (int i = 0; i < cmd_count; i++)
     40c:	f1040913          	addi	s2,s0,-240
     410:	4481                	li	s1,0
     412:	89de                	mv	s3,s7
     414:	a039                	j	422 <main+0x31e>
        free(cmds[i]);
     416:	00093503          	ld	a0,0(s2)
     41a:	478010ef          	jal	1892 <free>
    for (int i = 0; i < cmd_count; i++)
     41e:	2485                	addiw	s1,s1,1
     420:	0921                	addi	s2,s2,8
     422:	ff34cae3          	blt	s1,s3,416 <main+0x312>

    // Allocate user-space arrays on heap
    struct fork_event *ufork = malloc(MAX_EVENT_LOG * sizeof(struct fork_event));
     426:	0004b537          	lui	a0,0x4b
     42a:	4ee010ef          	jal	1918 <malloc>
     42e:	84aa                	mv	s1,a0
     430:	8daa                	mv	s11,a0
    struct ctx_event *uctx = malloc(MAX_EVENT_LOG * 64 * sizeof(struct ctx_event));
     432:	00c80537          	lui	a0,0xc80
     436:	4e2010ef          	jal	1918 <malloc>
     43a:	892a                	mv	s2,a0
     43c:	77f9                	lui	a5,0xffffe
     43e:	85878793          	addi	a5,a5,-1960 # ffffffffffffd858 <base+0xffffffffffffa838>
     442:	97a2                	add	a5,a5,s0
     444:	e388                	sd	a0,0(a5)
    struct syscall_event *usys = malloc(MAX_EVENT_LOG * 64 * sizeof(struct syscall_event));
     446:	00c80537          	lui	a0,0xc80
     44a:	4ce010ef          	jal	1918 <malloc>
     44e:	89aa                	mv	s3,a0
     450:	8d2a                	mv	s10,a0

    int *nf_ptr = malloc(sizeof(int));
     452:	4511                	li	a0,4
     454:	4c4010ef          	jal	1918 <malloc>
     458:	8a2a                	mv	s4,a0
     45a:	77f9                	lui	a5,0xffffe
     45c:	84078793          	addi	a5,a5,-1984 # ffffffffffffd840 <base+0xffffffffffffa820>
     460:	97a2                	add	a5,a5,s0
     462:	e388                	sd	a0,0(a5)
    int *nc_ptr = malloc(sizeof(int));
     464:	4511                	li	a0,4
     466:	4b2010ef          	jal	1918 <malloc>
     46a:	8aaa                	mv	s5,a0
     46c:	77f9                	lui	a5,0xffffe
     46e:	83878793          	addi	a5,a5,-1992 # ffffffffffffd838 <base+0xffffffffffffa818>
     472:	97a2                	add	a5,a5,s0
     474:	e388                	sd	a0,0(a5)
    int *ns_ptr = malloc(sizeof(int));
     476:	4511                	li	a0,4
     478:	4a0010ef          	jal	1918 <malloc>
     47c:	77f9                	lui	a5,0xffffe
     47e:	83078793          	addi	a5,a5,-2000 # ffffffffffffd830 <base+0xffffffffffffa810>
     482:	97a2                	add	a5,a5,s0
     484:	e388                	sd	a0,0(a5)

    if (!ufork || !uctx || !usys || !nf_ptr || !nc_ptr || !ns_ptr) {
     486:	c891                	beqz	s1,49a <main+0x396>
     488:	00090963          	beqz	s2,49a <main+0x396>
     48c:	00098763          	beqz	s3,49a <main+0x396>
     490:	000a0563          	beqz	s4,49a <main+0x396>
     494:	000a8363          	beqz	s5,49a <main+0x396>
     498:	e911                	bnez	a0,4ac <main+0x3a8>
        printf("Malloc failed!\n");
     49a:	00001517          	auipc	a0,0x1
     49e:	62e50513          	addi	a0,a0,1582 # 1ac8 <malloc+0x1b0>
     4a2:	3be010ef          	jal	1860 <printf>
        exit(1);
     4a6:	4505                	li	a0,1
     4a8:	73b000ef          	jal	13e2 <exit>
    }

    *nf_ptr = *nc_ptr = *ns_ptr = 0;
     4ac:	77f9                	lui	a5,0xffffe
     4ae:	83078793          	addi	a5,a5,-2000 # ffffffffffffd830 <base+0xffffffffffffa810>
     4b2:	97a2                	add	a5,a5,s0
     4b4:	639c                	ld	a5,0(a5)
     4b6:	0007a023          	sw	zero,0(a5)
     4ba:	7779                	lui	a4,0xffffe
     4bc:	83870713          	addi	a4,a4,-1992 # ffffffffffffd838 <base+0xffffffffffffa818>
     4c0:	9722                	add	a4,a4,s0
     4c2:	6314                	ld	a3,0(a4)
     4c4:	0006a023          	sw	zero,0(a3)
     4c8:	7779                	lui	a4,0xffffe
     4ca:	84070713          	addi	a4,a4,-1984 # ffffffffffffd840 <base+0xffffffffffffa820>
     4ce:	9722                	add	a4,a4,s0
     4d0:	630c                	ld	a1,0(a4)
     4d2:	0005a023          	sw	zero,0(a1)

    // Retrieve kernel events
    if (logr(ufork, nf_ptr, uctx, nc_ptr, usys, ns_ptr) != 0) {
     4d6:	874e                	mv	a4,s3
     4d8:	7679                	lui	a2,0xffffe
     4da:	85860613          	addi	a2,a2,-1960 # ffffffffffffd858 <base+0xffffffffffffa838>
     4de:	9622                	add	a2,a2,s0
     4e0:	6210                	ld	a2,0(a2)
     4e2:	8526                	mv	a0,s1
     4e4:	7af000ef          	jal	1492 <logr>
     4e8:	8b2a                	mv	s6,a0
     4ea:	e151                	bnez	a0,56e <main+0x46a>
        printf("Error retrieving logs\n");
        exit(1);
    }

    int total_events = 0;
    if (flag_fork) total_events += *nf_ptr;
     4ec:	00003797          	auipc	a5,0x3
     4f0:	b147a783          	lw	a5,-1260(a5) # 3000 <flag_fork>
     4f4:	8bbe                	mv	s7,a5
     4f6:	cb81                	beqz	a5,506 <main+0x402>
     4f8:	77f9                	lui	a5,0xffffe
     4fa:	84078793          	addi	a5,a5,-1984 # ffffffffffffd840 <base+0xffffffffffffa820>
     4fe:	97a2                	add	a5,a5,s0
     500:	639c                	ld	a5,0(a5)
     502:	439c                	lw	a5,0(a5)
     504:	8bbe                	mv	s7,a5
    if (flag_ctx) total_events += *nc_ptr;
     506:	00003797          	auipc	a5,0x3
     50a:	afe7a783          	lw	a5,-1282(a5) # 3004 <flag_ctx>
     50e:	cb91                	beqz	a5,522 <main+0x41e>
     510:	77f9                	lui	a5,0xffffe
     512:	83878793          	addi	a5,a5,-1992 # ffffffffffffd838 <base+0xffffffffffffa818>
     516:	97a2                	add	a5,a5,s0
     518:	639c                	ld	a5,0(a5)
     51a:	439c                	lw	a5,0(a5)
     51c:	017787bb          	addw	a5,a5,s7
     520:	8bbe                	mv	s7,a5
    if (flag_sys) total_events += *ns_ptr;
     522:	00003797          	auipc	a5,0x3
     526:	ae67a783          	lw	a5,-1306(a5) # 3008 <flag_sys>
     52a:	cb91                	beqz	a5,53e <main+0x43a>
     52c:	77f9                	lui	a5,0xffffe
     52e:	83078793          	addi	a5,a5,-2000 # ffffffffffffd830 <base+0xffffffffffffa810>
     532:	97a2                	add	a5,a5,s0
     534:	639c                	ld	a5,0(a5)
     536:	439c                	lw	a5,0(a5)
     538:	017787bb          	addw	a5,a5,s7
     53c:	8bbe                	mv	s7,a5

    struct generic_event *events = malloc(total_events * sizeof(struct generic_event));
     53e:	84de                	mv	s1,s7
     540:	004b951b          	slliw	a0,s7,0x4
     544:	3d4010ef          	jal	1918 <malloc>
     548:	7779                	lui	a4,0xffffe
     54a:	85070713          	addi	a4,a4,-1968 # ffffffffffffd850 <base+0xffffffffffffa830>
     54e:	9722                	add	a4,a4,s0
     550:	e308                	sd	a0,0(a4)
    if (!events) {
     552:	c51d                	beqz	a0,580 <main+0x47c>
        printf("Malloc failed for generic events!\n");
        exit(1);
    }

    int idx = 0;
    if (flag_fork) {
     554:	00003797          	auipc	a5,0x3
     558:	aac7a783          	lw	a5,-1364(a5) # 3000 <flag_fork>
     55c:	c3a5                	beqz	a5,5bc <main+0x4b8>
     55e:	86ee                	mv	a3,s11
     560:	77f9                	lui	a5,0xffffe
     562:	85078793          	addi	a5,a5,-1968 # ffffffffffffd850 <base+0xffffffffffffa830>
     566:	97a2                	add	a5,a5,s0
     568:	6398                	ld	a4,0(a5)
    int idx = 0;
     56a:	87da                	mv	a5,s6
     56c:	a081                	j	5ac <main+0x4a8>
        printf("Error retrieving logs\n");
     56e:	00001517          	auipc	a0,0x1
     572:	56a50513          	addi	a0,a0,1386 # 1ad8 <malloc+0x1c0>
     576:	2ea010ef          	jal	1860 <printf>
        exit(1);
     57a:	4505                	li	a0,1
     57c:	667000ef          	jal	13e2 <exit>
        printf("Malloc failed for generic events!\n");
     580:	00001517          	auipc	a0,0x1
     584:	57050513          	addi	a0,a0,1392 # 1af0 <malloc+0x1d8>
     588:	2d8010ef          	jal	1860 <printf>
        exit(1);
     58c:	4505                	li	a0,1
     58e:	655000ef          	jal	13e2 <exit>
        for (int i = 0; i < *nf_ptr; i++) {
            events[idx].cycle = ufork[i].cycle;
     592:	6290                	ld	a2,0(a3)
     594:	e310                	sd	a2,0(a4)
            if (ufork[i].parent_pid == ufork[i].child_pid) {
     596:	4690                	lw	a2,8(a3)
     598:	4ecc                	lw	a1,28(a3)
     59a:	8e0d                	sub	a2,a2,a1
     59c:	00163613          	seqz	a2,a2
     5a0:	c710                	sw	a2,8(a4)
                events[idx].type = 1; // exec
            } else {
                events[idx].type = 0; // fork
            }
            events[idx].index = i;
     5a2:	c75c                	sw	a5,12(a4)
            idx++;
     5a4:	2785                	addiw	a5,a5,1
        for (int i = 0; i < *nf_ptr; i++) {
     5a6:	03068693          	addi	a3,a3,48
     5aa:	0741                	addi	a4,a4,16
     5ac:	7679                	lui	a2,0xffffe
     5ae:	84060613          	addi	a2,a2,-1984 # ffffffffffffd840 <base+0xffffffffffffa820>
     5b2:	9622                	add	a2,a2,s0
     5b4:	6210                	ld	a2,0(a2)
     5b6:	4210                	lw	a2,0(a2)
     5b8:	fcc7cde3          	blt	a5,a2,592 <main+0x48e>
        }
    }

    if (flag_ctx) {
     5bc:	00003717          	auipc	a4,0x3
     5c0:	a4872703          	lw	a4,-1464(a4) # 3004 <flag_ctx>
     5c4:	c721                	beqz	a4,60c <main+0x508>
     5c6:	7779                	lui	a4,0xffffe
     5c8:	85870713          	addi	a4,a4,-1960 # ffffffffffffd858 <base+0xffffffffffffa838>
     5cc:	9722                	add	a4,a4,s0
     5ce:	6318                	ld	a4,0(a4)
     5d0:	01870613          	addi	a2,a4,24
     5d4:	00479713          	slli	a4,a5,0x4
     5d8:	76f9                	lui	a3,0xffffe
     5da:	85068693          	addi	a3,a3,-1968 # ffffffffffffd850 <base+0xffffffffffffa830>
     5de:	96a2                	add	a3,a3,s0
     5e0:	6294                	ld	a3,0(a3)
     5e2:	9736                	add	a4,a4,a3
        for (int i = 0; i < *nc_ptr; i++) {
     5e4:	86da                	mv	a3,s6
            events[idx].cycle = uctx[i].cycle;
            events[idx].type = 2; // ctx
     5e6:	4589                	li	a1,2
     5e8:	a809                	j	5fa <main+0x4f6>
            events[idx].cycle = uctx[i].cycle;
     5ea:	6208                	ld	a0,0(a2)
     5ec:	e308                	sd	a0,0(a4)
            events[idx].type = 2; // ctx
     5ee:	c70c                	sw	a1,8(a4)
            events[idx].index = i;
     5f0:	c754                	sw	a3,12(a4)
        for (int i = 0; i < *nc_ptr; i++) {
     5f2:	2685                	addiw	a3,a3,1
     5f4:	02060613          	addi	a2,a2,32
     5f8:	0741                	addi	a4,a4,16
     5fa:	7579                	lui	a0,0xffffe
     5fc:	83850513          	addi	a0,a0,-1992 # ffffffffffffd838 <base+0xffffffffffffa818>
     600:	9522                	add	a0,a0,s0
     602:	6108                	ld	a0,0(a0)
     604:	4108                	lw	a0,0(a0)
     606:	fea6c2e3          	blt	a3,a0,5ea <main+0x4e6>
     60a:	9fb5                	addw	a5,a5,a3
            idx++;
        }
    }

    if (flag_sys) {
     60c:	00003717          	auipc	a4,0x3
     610:	9fc72703          	lw	a4,-1540(a4) # 3008 <flag_sys>
     614:	cf0d                	beqz	a4,64e <main+0x54a>
     616:	018d0693          	addi	a3,s10,24
     61a:	0792                	slli	a5,a5,0x4
     61c:	7779                	lui	a4,0xffffe
     61e:	85070713          	addi	a4,a4,-1968 # ffffffffffffd850 <base+0xffffffffffffa830>
     622:	9722                	add	a4,a4,s0
     624:	6318                	ld	a4,0(a4)
     626:	97ba                	add	a5,a5,a4
        for (int i = 0; i < *ns_ptr; i++) {
     628:	875a                	mv	a4,s6
            events[idx].cycle = usys[i].cycle;
            events[idx].type = 3; // sys
     62a:	460d                	li	a2,3
     62c:	a809                	j	63e <main+0x53a>
            events[idx].cycle = usys[i].cycle;
     62e:	628c                	ld	a1,0(a3)
     630:	e38c                	sd	a1,0(a5)
            events[idx].type = 3; // sys
     632:	c790                	sw	a2,8(a5)
            events[idx].index = i;
     634:	c7d8                	sw	a4,12(a5)
        for (int i = 0; i < *ns_ptr; i++) {
     636:	2705                	addiw	a4,a4,1
     638:	02068693          	addi	a3,a3,32
     63c:	07c1                	addi	a5,a5,16
     63e:	75f9                	lui	a1,0xffffe
     640:	83058593          	addi	a1,a1,-2000 # ffffffffffffd830 <base+0xffffffffffffa810>
     644:	95a2                	add	a1,a1,s0
     646:	618c                	ld	a1,0(a1)
     648:	418c                	lw	a1,0(a1)
     64a:	feb742e3          	blt	a4,a1,62e <main+0x52a>
            idx++;
        }
    }
    // Sort events by cycle
    for (int i = 0; i < total_events - 1; i++) {
        for (int j = 0; j < total_events - i - 1; j++) {
     64e:	88da                	mv	a7,s6
    for (int i = 0; i < total_events - 1; i++) {
     650:	fffb8e1b          	addiw	t3,s7,-1
        for (int j = 0; j < total_events - i - 1; j++) {
     654:	fff4831b          	addiw	t1,s1,-1
     658:	a805                	j	688 <main+0x584>
     65a:	2705                	addiw	a4,a4,1
     65c:	07c1                	addi	a5,a5,16
     65e:	02b75463          	bge	a4,a1,686 <main+0x582>
            if (events[j].cycle > events[j + 1].cycle) {
     662:	6394                	ld	a3,0(a5)
     664:	6b90                	ld	a2,16(a5)
     666:	fed67ae3          	bgeu	a2,a3,65a <main+0x556>
                struct generic_event temp = events[j];
     66a:	4788                	lw	a0,8(a5)
     66c:	47d0                	lw	a2,12(a5)
                events[j] = events[j + 1];
     66e:	0107b803          	ld	a6,16(a5)
     672:	0107b023          	sd	a6,0(a5)
     676:	0187b803          	ld	a6,24(a5)
     67a:	0107b423          	sd	a6,8(a5)
                events[j + 1] = temp;
     67e:	eb94                	sd	a3,16(a5)
     680:	cf88                	sw	a0,24(a5)
     682:	cfd0                	sw	a2,28(a5)
     684:	bfd9                	j	65a <main+0x556>
    for (int i = 0; i < total_events - 1; i++) {
     686:	2885                	addiw	a7,a7,1
     688:	01c8db63          	bge	a7,t3,69e <main+0x59a>
     68c:	77f9                	lui	a5,0xffffe
     68e:	85078793          	addi	a5,a5,-1968 # ffffffffffffd850 <base+0xffffffffffffa830>
     692:	97a2                	add	a5,a5,s0
     694:	639c                	ld	a5,0(a5)
        for (int j = 0; j < total_events - i - 1; j++) {
     696:	875a                	mv	a4,s6
     698:	411305bb          	subw	a1,t1,a7
     69c:	b7c9                	j	65e <main+0x55a>
     69e:	77f9                	lui	a5,0xffffe
     6a0:	85078793          	addi	a5,a5,-1968 # ffffffffffffd850 <base+0xffffffffffffa830>
     6a4:	97a2                	add	a5,a5,s0
     6a6:	639c                	ld	a5,0(a5)
     6a8:	7779                	lui	a4,0xffffe
     6aa:	81070713          	addi	a4,a4,-2032 # ffffffffffffd810 <base+0xffffffffffffa7f0>
     6ae:	9722                	add	a4,a4,s0
     6b0:	e31c                	sd	a5,0(a4)
     6b2:	07a1                	addi	a5,a5,8
     6b4:	7779                	lui	a4,0xffffe
     6b6:	80870713          	addi	a4,a4,-2040 # ffffffffffffd808 <base+0xffffffffffffa7e8>
     6ba:	9722                	add	a4,a4,s0
     6bc:	e31c                	sd	a5,0(a4)
    }

    struct process_summary procs[64];
    int proc_count = 0;

    for (int i = 0; i < total_events; i++) {
     6be:	8ada                	mv	s5,s6
     6c0:	77f9                	lui	a5,0xffffe
     6c2:	82878793          	addi	a5,a5,-2008 # ffffffffffffd828 <base+0xffffffffffffa808>
     6c6:	97a2                	add	a5,a5,s0
     6c8:	0167b023          	sd	s6,0(a5)
     6cc:	77f9                	lui	a5,0xffffe
     6ce:	91078793          	addi	a5,a5,-1776 # ffffffffffffd910 <base+0xffffffffffffa8f0>
     6d2:	97a2                	add	a5,a5,s0
     6d4:	7779                	lui	a4,0xffffe
     6d6:	80070713          	addi	a4,a4,-2048 # ffffffffffffd800 <base+0xffffffffffffa7e0>
     6da:	9722                	add	a4,a4,s0
     6dc:	e31c                	sd	a5,0(a4)
     6de:	aa65                	j	896 <main+0x792>
        struct generic_event ev = events[i];
        int pid = -1;
        char *pname = "";
        if (ev.type == 0) { // fork or exec
            pid = ufork[ev.index].child_pid;
     6e0:	03000593          	li	a1,48
     6e4:	631c                	ld	a5,0(a4)
     6e6:	02b785b3          	mul	a1,a5,a1
     6ea:	95ee                	add	a1,a1,s11
     6ec:	01c5a983          	lw	s3,28(a1)
            pname = ufork[ev.index].child_name;
     6f0:	02058593          	addi	a1,a1,32
            pid = usys[ev.index].pid;
            pname = usys[ev.index].proc_name;
        }
        // Find or add process summary
        int found = 0;
        for (int j = 0; j < proc_count; j++) {
     6f4:	77f9                	lui	a5,0xffffe
     6f6:	80078793          	addi	a5,a5,-2048 # ffffffffffffd800 <base+0xffffffffffffa7e0>
     6fa:	97a2                	add	a5,a5,s0
     6fc:	0007b903          	ld	s2,0(a5)
     700:	84da                	mv	s1,s6
     702:	77f5                	lui	a5,0xffffd
     704:	7f878793          	addi	a5,a5,2040 # ffffffffffffd7f8 <base+0xffffffffffffa7d8>
     708:	97a2                	add	a5,a5,s0
     70a:	0147b023          	sd	s4,0(a5)
     70e:	8a2e                	mv	s4,a1
     710:	a201                	j	810 <main+0x70c>
            pid = uctx[ev.index].to_pid;
     712:	77f9                	lui	a5,0xffffe
     714:	84878793          	addi	a5,a5,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     718:	97a2                	add	a5,a5,s0
     71a:	639c                	ld	a5,0(a5)
     71c:	00579593          	slli	a1,a5,0x5
     720:	77f9                	lui	a5,0xffffe
     722:	85878793          	addi	a5,a5,-1960 # ffffffffffffd858 <base+0xffffffffffffa838>
     726:	97a2                	add	a5,a5,s0
     728:	639c                	ld	a5,0(a5)
     72a:	95be                	add	a1,a1,a5
     72c:	0045a983          	lw	s3,4(a1)
            pname = uctx[ev.index].to_name;
     730:	05a1                	addi	a1,a1,8
     732:	b7c9                	j	6f4 <main+0x5f0>
            pid = usys[ev.index].pid;
     734:	77f9                	lui	a5,0xffffe
     736:	84878793          	addi	a5,a5,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     73a:	97a2                	add	a5,a5,s0
     73c:	639c                	ld	a5,0(a5)
     73e:	00579593          	slli	a1,a5,0x5
     742:	95ea                	add	a1,a1,s10
     744:	0005a983          	lw	s3,0(a1)
            pname = usys[ev.index].proc_name;
     748:	0591                	addi	a1,a1,4
     74a:	b76d                	j	6f4 <main+0x5f0>
            if (procs[j].pid == pid && strcmp(procs[j].name, pname) == 0) {
                found = 1;
                // Update counts
                if (ev.type == 0) {
                    procs[j].fork_count++;
                } else if (ev.type == 2) {
     74c:	4789                	li	a5,2
     74e:	04fa0063          	beq	s4,a5,78e <main+0x68a>
                    } else if (uctx[ev.index].cpu_id == 1) {
                        procs[j].ctx_count[1]++;
                    } else {
                        procs[j].ctx_count[2]++;
                    }
                } else if (ev.type == 3) {
     752:	478d                	li	a5,3
     754:	10fa1b63          	bne	s4,a5,86a <main+0x766>
                    procs[j].sys_count[usys[ev.index].sysnum]++;  
     758:	77f9                	lui	a5,0xffffe
     75a:	84878793          	addi	a5,a5,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     75e:	97a2                	add	a5,a5,s0
     760:	639c                	ld	a5,0(a5)
     762:	0796                	slli	a5,a5,0x5
     764:	97ea                	add	a5,a5,s10
     766:	4bd4                	lw	a3,20(a5)
     768:	02600793          	li	a5,38
     76c:	02f487b3          	mul	a5,s1,a5
     770:	97b6                	add	a5,a5,a3
     772:	078a                	slli	a5,a5,0x2
     774:	02078793          	addi	a5,a5,32
     778:	7779                	lui	a4,0xffffe
     77a:	f9070713          	addi	a4,a4,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     77e:	9722                	add	a4,a4,s0
     780:	97ba                	add	a5,a5,a4
     782:	9847a703          	lw	a4,-1660(a5)
     786:	2705                	addiw	a4,a4,1
     788:	98e7a223          	sw	a4,-1660(a5)
     78c:	a8f9                	j	86a <main+0x766>
                    if (uctx[ev.index].cpu_id == 0) {
     78e:	77f9                	lui	a5,0xffffe
     790:	84878793          	addi	a5,a5,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     794:	97a2                	add	a5,a5,s0
     796:	639c                	ld	a5,0(a5)
     798:	0796                	slli	a5,a5,0x5
     79a:	7779                	lui	a4,0xffffe
     79c:	85870713          	addi	a4,a4,-1960 # ffffffffffffd858 <base+0xffffffffffffa838>
     7a0:	9722                	add	a4,a4,s0
     7a2:	6318                	ld	a4,0(a4)
     7a4:	97ba                	add	a5,a5,a4
     7a6:	439c                	lw	a5,0(a5)
     7a8:	e385                	bnez	a5,7c8 <main+0x6c4>
                        procs[j].ctx_count[0]++;
     7aa:	09800713          	li	a4,152
     7ae:	02e48733          	mul	a4,s1,a4
     7b2:	77f9                	lui	a5,0xffffe
     7b4:	f9078793          	addi	a5,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     7b8:	97a2                	add	a5,a5,s0
     7ba:	97ba                	add	a5,a5,a4
     7bc:	9987a703          	lw	a4,-1640(a5)
     7c0:	2705                	addiw	a4,a4,1
     7c2:	98e7ac23          	sw	a4,-1640(a5)
     7c6:	a055                	j	86a <main+0x766>
                    } else if (uctx[ev.index].cpu_id == 1) {
     7c8:	4705                	li	a4,1
     7ca:	02e78163          	beq	a5,a4,7ec <main+0x6e8>
                        procs[j].ctx_count[2]++;
     7ce:	09800713          	li	a4,152
     7d2:	02e48733          	mul	a4,s1,a4
     7d6:	77f9                	lui	a5,0xffffe
     7d8:	f9078793          	addi	a5,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     7dc:	97a2                	add	a5,a5,s0
     7de:	97ba                	add	a5,a5,a4
     7e0:	9a07a703          	lw	a4,-1632(a5)
     7e4:	2705                	addiw	a4,a4,1
     7e6:	9ae7a023          	sw	a4,-1632(a5)
     7ea:	a041                	j	86a <main+0x766>
                        procs[j].ctx_count[1]++;
     7ec:	09800713          	li	a4,152
     7f0:	02e48733          	mul	a4,s1,a4
     7f4:	77f9                	lui	a5,0xffffe
     7f6:	f9078793          	addi	a5,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     7fa:	97a2                	add	a5,a5,s0
     7fc:	97ba                	add	a5,a5,a4
     7fe:	99c7a703          	lw	a4,-1636(a5)
     802:	2705                	addiw	a4,a4,1
     804:	98e7ae23          	sw	a4,-1636(a5)
     808:	a08d                	j	86a <main+0x766>
        for (int j = 0; j < proc_count; j++) {
     80a:	2485                	addiw	s1,s1,1
     80c:	09890913          	addi	s2,s2,152
     810:	0554d263          	bge	s1,s5,854 <main+0x750>
            if (procs[j].pid == pid && strcmp(procs[j].name, pname) == 0) {
     814:	01092783          	lw	a5,16(s2)
     818:	ff3799e3          	bne	a5,s3,80a <main+0x706>
     81c:	85d2                	mv	a1,s4
     81e:	854a                	mv	a0,s2
     820:	13d000ef          	jal	115c <strcmp>
     824:	f17d                	bnez	a0,80a <main+0x706>
                if (ev.type == 0) {
     826:	77f5                	lui	a5,0xffffd
     828:	7f878793          	addi	a5,a5,2040 # ffffffffffffd7f8 <base+0xffffffffffffa7d8>
     82c:	97a2                	add	a5,a5,s0
     82e:	0007ba03          	ld	s4,0(a5)
     832:	f00a1de3          	bnez	s4,74c <main+0x648>
                    procs[j].fork_count++;
     836:	09800713          	li	a4,152
     83a:	02e48733          	mul	a4,s1,a4
     83e:	77f9                	lui	a5,0xffffe
     840:	f9078793          	addi	a5,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     844:	97a2                	add	a5,a5,s0
     846:	97ba                	add	a5,a5,a4
     848:	9947a703          	lw	a4,-1644(a5)
     84c:	2705                	addiw	a4,a4,1
     84e:	98e7aa23          	sw	a4,-1644(a5)
     852:	a821                	j	86a <main+0x766>
                }
                break;
            }
        }
        if (!found && proc_count < 64) {
     854:	85d2                	mv	a1,s4
     856:	77f5                	lui	a5,0xffffd
     858:	7f878793          	addi	a5,a5,2040 # ffffffffffffd7f8 <base+0xffffffffffffa7d8>
     85c:	97a2                	add	a5,a5,s0
     85e:	0007ba03          	ld	s4,0(a5)
     862:	03f00793          	li	a5,63
     866:	0757dd63          	bge	a5,s5,8e0 <main+0x7dc>
    for (int i = 0; i < total_events; i++) {
     86a:	77f9                	lui	a5,0xffffe
     86c:	82878793          	addi	a5,a5,-2008 # ffffffffffffd828 <base+0xffffffffffffa808>
     870:	97a2                	add	a5,a5,s0
     872:	639c                	ld	a5,0(a5)
     874:	2785                	addiw	a5,a5,1
     876:	7779                	lui	a4,0xffffe
     878:	82870713          	addi	a4,a4,-2008 # ffffffffffffd828 <base+0xffffffffffffa808>
     87c:	9722                	add	a4,a4,s0
     87e:	e31c                	sd	a5,0(a4)
     880:	77f9                	lui	a5,0xffffe
     882:	80878793          	addi	a5,a5,-2040 # ffffffffffffd808 <base+0xffffffffffffa7e8>
     886:	97a2                	add	a5,a5,s0
     888:	639c                	ld	a5,0(a5)
     88a:	07c1                	addi	a5,a5,16
     88c:	7779                	lui	a4,0xffffe
     88e:	80870713          	addi	a4,a4,-2040 # ffffffffffffd808 <base+0xffffffffffffa7e8>
     892:	9722                	add	a4,a4,s0
     894:	e31c                	sd	a5,0(a4)
     896:	7779                	lui	a4,0xffffe
     898:	82870713          	addi	a4,a4,-2008 # ffffffffffffd828 <base+0xffffffffffffa808>
     89c:	9722                	add	a4,a4,s0
     89e:	6318                	ld	a4,0(a4)
     8a0:	17775063          	bge	a4,s7,a00 <main+0x8fc>
        struct generic_event ev = events[i];
     8a4:	77f9                	lui	a5,0xffffe
     8a6:	80878793          	addi	a5,a5,-2040 # ffffffffffffd808 <base+0xffffffffffffa7e8>
     8aa:	97a2                	add	a5,a5,s0
     8ac:	639c                	ld	a5,0(a5)
     8ae:	0007aa03          	lw	s4,0(a5)
     8b2:	43dc                	lw	a5,4(a5)
     8b4:	7779                	lui	a4,0xffffe
     8b6:	84870713          	addi	a4,a4,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     8ba:	9722                	add	a4,a4,s0
     8bc:	e31c                	sd	a5,0(a4)
        if (ev.type == 0) { // fork or exec
     8be:	e20a01e3          	beqz	s4,6e0 <main+0x5dc>
        } else if (ev.type == 1) { // exec
     8c2:	4785                	li	a5,1
     8c4:	fafa03e3          	beq	s4,a5,86a <main+0x766>
        else if (ev.type == 2) { // ctx
     8c8:	4789                	li	a5,2
     8ca:	e4fa04e3          	beq	s4,a5,712 <main+0x60e>
        } else if (ev.type == 3) { // sys
     8ce:	478d                	li	a5,3
     8d0:	e6fa02e3          	beq	s4,a5,734 <main+0x630>
        char *pname = "";
     8d4:	00001597          	auipc	a1,0x1
     8d8:	55458593          	addi	a1,a1,1364 # 1e28 <malloc+0x510>
        int pid = -1;
     8dc:	59fd                	li	s3,-1
     8de:	bd19                	j	6f4 <main+0x5f0>
            procs[proc_count].pid = pid;
     8e0:	09800493          	li	s1,152
     8e4:	029a84b3          	mul	s1,s5,s1
     8e8:	77f9                	lui	a5,0xffffe
     8ea:	f9078713          	addi	a4,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     8ee:	00870933          	add	s2,a4,s0
     8f2:	9926                	add	s2,s2,s1
     8f4:	99392823          	sw	s3,-1648(s2)
            strcpy(procs[proc_count].name, pname);
     8f8:	91078793          	addi	a5,a5,-1776
     8fc:	00878533          	add	a0,a5,s0
     900:	9526                	add	a0,a0,s1
     902:	03b000ef          	jal	113c <strcpy>
            procs[proc_count].fork_count = 0;
     906:	98092a23          	sw	zero,-1644(s2)
            for (int k = 0; k < 3; k++) procs[proc_count].ctx_count[k] = 0;
     90a:	98092c23          	sw	zero,-1640(s2)
     90e:	98092e23          	sw	zero,-1636(s2)
     912:	9a092023          	sw	zero,-1632(s2)
     916:	77f9                	lui	a5,0xffffe
     918:	80078793          	addi	a5,a5,-2048 # ffffffffffffd800 <base+0xffffffffffffa7e0>
     91c:	97a2                	add	a5,a5,s0
     91e:	639c                	ld	a5,0(a5)
     920:	94be                	add	s1,s1,a5
            for (int k = 0; k < 26; k++) procs[proc_count].sys_count[k] = 0;
     922:	87da                	mv	a5,s6
     924:	4769                	li	a4,26
     926:	0204a223          	sw	zero,36(s1)
     92a:	2785                	addiw	a5,a5,1
     92c:	0491                	addi	s1,s1,4
     92e:	fee79ce3          	bne	a5,a4,926 <main+0x822>
            // Update counts
            if (ev.type == 0) {
     932:	020a1063          	bnez	s4,952 <main+0x84e>
                procs[proc_count].fork_count = 1;
     936:	09800713          	li	a4,152
     93a:	02ea8733          	mul	a4,s5,a4
     93e:	77f9                	lui	a5,0xffffe
     940:	f9078793          	addi	a5,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     944:	97a2                	add	a5,a5,s0
     946:	97ba                	add	a5,a5,a4
     948:	4705                	li	a4,1
     94a:	98e7aa23          	sw	a4,-1644(a5)
                    procs[proc_count].ctx_count[2] = 1;
                }
            } else if (ev.type == 3) {
                procs[proc_count].sys_count[usys[ev.index].sysnum] = 1;  
            }
            proc_count++;
     94e:	2a85                	addiw	s5,s5,1
     950:	bf29                	j	86a <main+0x766>
            } else if (ev.type == 2) {
     952:	4789                	li	a5,2
     954:	02fa0e63          	beq	s4,a5,990 <main+0x88c>
            } else if (ev.type == 3) {
     958:	478d                	li	a5,3
     95a:	fefa1ae3          	bne	s4,a5,94e <main+0x84a>
                procs[proc_count].sys_count[usys[ev.index].sysnum] = 1;  
     95e:	77f9                	lui	a5,0xffffe
     960:	84878793          	addi	a5,a5,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     964:	97a2                	add	a5,a5,s0
     966:	639c                	ld	a5,0(a5)
     968:	0796                	slli	a5,a5,0x5
     96a:	97ea                	add	a5,a5,s10
     96c:	4bd4                	lw	a3,20(a5)
     96e:	02600793          	li	a5,38
     972:	02fa87b3          	mul	a5,s5,a5
     976:	97b6                	add	a5,a5,a3
     978:	078a                	slli	a5,a5,0x2
     97a:	02078793          	addi	a5,a5,32
     97e:	7779                	lui	a4,0xffffe
     980:	f9070713          	addi	a4,a4,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     984:	9722                	add	a4,a4,s0
     986:	97ba                	add	a5,a5,a4
     988:	4705                	li	a4,1
     98a:	98e7a223          	sw	a4,-1660(a5)
     98e:	b7c1                	j	94e <main+0x84a>
                if (uctx[ev.index].cpu_id == 0) {
     990:	77f9                	lui	a5,0xffffe
     992:	84878793          	addi	a5,a5,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     996:	97a2                	add	a5,a5,s0
     998:	639c                	ld	a5,0(a5)
     99a:	0796                	slli	a5,a5,0x5
     99c:	7779                	lui	a4,0xffffe
     99e:	85870713          	addi	a4,a4,-1960 # ffffffffffffd858 <base+0xffffffffffffa838>
     9a2:	9722                	add	a4,a4,s0
     9a4:	6318                	ld	a4,0(a4)
     9a6:	97ba                	add	a5,a5,a4
     9a8:	439c                	lw	a5,0(a5)
     9aa:	ef91                	bnez	a5,9c6 <main+0x8c2>
                    procs[proc_count].ctx_count[0] = 1;
     9ac:	09800713          	li	a4,152
     9b0:	02ea8733          	mul	a4,s5,a4
     9b4:	77f9                	lui	a5,0xffffe
     9b6:	f9078793          	addi	a5,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     9ba:	97a2                	add	a5,a5,s0
     9bc:	97ba                	add	a5,a5,a4
     9be:	4705                	li	a4,1
     9c0:	98e7ac23          	sw	a4,-1640(a5)
     9c4:	b769                	j	94e <main+0x84a>
                } else if (uctx[ev.index].cpu_id == 1) {
     9c6:	4705                	li	a4,1
     9c8:	00e78f63          	beq	a5,a4,9e6 <main+0x8e2>
                    procs[proc_count].ctx_count[2] = 1;
     9cc:	09800713          	li	a4,152
     9d0:	02ea8733          	mul	a4,s5,a4
     9d4:	77f9                	lui	a5,0xffffe
     9d6:	f9078793          	addi	a5,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     9da:	97a2                	add	a5,a5,s0
     9dc:	97ba                	add	a5,a5,a4
     9de:	4705                	li	a4,1
     9e0:	9ae7a023          	sw	a4,-1632(a5)
     9e4:	b7ad                	j	94e <main+0x84a>
                    procs[proc_count].ctx_count[1] = 1;
     9e6:	09800713          	li	a4,152
     9ea:	02ea8733          	mul	a4,s5,a4
     9ee:	77f9                	lui	a5,0xffffe
     9f0:	f9078793          	addi	a5,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     9f4:	97a2                	add	a5,a5,s0
     9f6:	97ba                	add	a5,a5,a4
     9f8:	4705                	li	a4,1
     9fa:	98e7ae23          	sw	a4,-1636(a5)
     9fe:	bf81                	j	94e <main+0x84a>
        }
    }

    // sort procs by pid
    for (int i = 0; i < proc_count - 1; i++) {
     a00:	875a                	mv	a4,s6
     a02:	fffa881b          	addiw	a6,s5,-1
     a06:	86c2                	mv	a3,a6
        for (int j = 0; j < proc_count - i - 1; j++) {
            if (procs[j].pid > procs[j + 1].pid) {
                struct process_summary temp = procs[j];
     a08:	77f9                	lui	a5,0xffffe
     a0a:	f9078793          	addi	a5,a5,-112 # ffffffffffffdf90 <base+0xffffffffffffaf70>
     a0e:	00878333          	add	t1,a5,s0
                procs[j] = procs[j + 1];
                procs[j + 1] = temp;
     a12:	96030e93          	addi	t4,t1,-1696
     a16:	a0f5                	j	b02 <main+0x9fe>
     a18:	09878793          	addi	a5,a5,152
        for (int j = 0; j < proc_count - i - 1; j++) {
     a1c:	0fc55263          	bge	a0,t3,b00 <main+0x9fc>
            if (procs[j].pid > procs[j + 1].pid) {
     a20:	88be                	mv	a7,a5
     a22:	2505                	addiw	a0,a0,1
     a24:	4b8c                	lw	a1,16(a5)
     a26:	0a87a603          	lw	a2,168(a5)
     a2a:	feb657e3          	bge	a2,a1,a18 <main+0x914>
                struct process_summary temp = procs[j];
     a2e:	863e                	mv	a2,a5
     a30:	8d030593          	addi	a1,t1,-1840
     a34:	09078f13          	addi	t5,a5,144
     a38:	00063983          	ld	s3,0(a2)
     a3c:	00863903          	ld	s2,8(a2)
     a40:	6a04                	ld	s1,16(a2)
     a42:	01863383          	ld	t2,24(a2)
     a46:	02063f83          	ld	t6,32(a2)
     a4a:	0135b023          	sd	s3,0(a1)
     a4e:	0125b423          	sd	s2,8(a1)
     a52:	e984                	sd	s1,16(a1)
     a54:	0075bc23          	sd	t2,24(a1)
     a58:	03f5b023          	sd	t6,32(a1)
     a5c:	02863f83          	ld	t6,40(a2)
     a60:	03f5b423          	sd	t6,40(a1)
     a64:	03060613          	addi	a2,a2,48
     a68:	03058593          	addi	a1,a1,48
     a6c:	fde616e3          	bne	a2,t5,a38 <main+0x934>
     a70:	6210                	ld	a2,0(a2)
     a72:	e190                	sd	a2,0(a1)
                procs[j] = procs[j + 1];
     a74:	09888613          	addi	a2,a7,152
     a78:	85c6                	mv	a1,a7
     a7a:	12888f13          	addi	t5,a7,296
     a7e:	00063983          	ld	s3,0(a2)
     a82:	00863903          	ld	s2,8(a2)
     a86:	6a04                	ld	s1,16(a2)
     a88:	01863383          	ld	t2,24(a2)
     a8c:	02063f83          	ld	t6,32(a2)
     a90:	0135b023          	sd	s3,0(a1)
     a94:	0125b423          	sd	s2,8(a1)
     a98:	e984                	sd	s1,16(a1)
     a9a:	0075bc23          	sd	t2,24(a1)
     a9e:	03f5b023          	sd	t6,32(a1)
     aa2:	02863f83          	ld	t6,40(a2)
     aa6:	03f5b423          	sd	t6,40(a1)
     aaa:	03060613          	addi	a2,a2,48
     aae:	03058593          	addi	a1,a1,48
     ab2:	fde616e3          	bne	a2,t5,a7e <main+0x97a>
     ab6:	6210                	ld	a2,0(a2)
     ab8:	e190                	sd	a2,0(a1)
                procs[j + 1] = temp;
     aba:	8d030613          	addi	a2,t1,-1840
     abe:	09888893          	addi	a7,a7,152
     ac2:	6204                	ld	s1,0(a2)
     ac4:	00863383          	ld	t2,8(a2)
     ac8:	01063f83          	ld	t6,16(a2)
     acc:	01863f03          	ld	t5,24(a2)
     ad0:	720c                	ld	a1,32(a2)
     ad2:	0098b023          	sd	s1,0(a7)
     ad6:	0078b423          	sd	t2,8(a7)
     ada:	01f8b823          	sd	t6,16(a7)
     ade:	01e8bc23          	sd	t5,24(a7)
     ae2:	02b8b023          	sd	a1,32(a7)
     ae6:	760c                	ld	a1,40(a2)
     ae8:	02b8b423          	sd	a1,40(a7)
     aec:	03060613          	addi	a2,a2,48
     af0:	03088893          	addi	a7,a7,48
     af4:	fdd617e3          	bne	a2,t4,ac2 <main+0x9be>
     af8:	6210                	ld	a2,0(a2)
     afa:	00c8b023          	sd	a2,0(a7)
     afe:	bf29                	j	a18 <main+0x914>
    for (int i = 0; i < proc_count - 1; i++) {
     b00:	2705                	addiw	a4,a4,1
     b02:	00d75a63          	bge	a4,a3,b16 <main+0xa12>
     b06:	77f9                	lui	a5,0xffffe
     b08:	91078793          	addi	a5,a5,-1776 # ffffffffffffd910 <base+0xffffffffffffa8f0>
     b0c:	97a2                	add	a5,a5,s0
        for (int j = 0; j < proc_count - i - 1; j++) {
     b0e:	855a                	mv	a0,s6
     b10:	40e80e3b          	subw	t3,a6,a4
     b14:	b721                	j	a1c <main+0x918>
            }
        }
    }

    printf("\n====Trace Report====\n");
     b16:	00001517          	auipc	a0,0x1
     b1a:	00250513          	addi	a0,a0,2 # 1b18 <malloc+0x200>
     b1e:	543000ef          	jal	1860 <printf>

    if (flag_ctx || flag_fork || flag_sys) {
     b22:	00002797          	auipc	a5,0x2
     b26:	4e27a783          	lw	a5,1250(a5) # 3004 <flag_ctx>
     b2a:	00002717          	auipc	a4,0x2
     b2e:	4d672703          	lw	a4,1238(a4) # 3000 <flag_fork>
     b32:	8fd9                	or	a5,a5,a4
     b34:	00002717          	auipc	a4,0x2
     b38:	4d472703          	lw	a4,1236(a4) # 3008 <flag_sys>
     b3c:	8fd9                	or	a5,a5,a4
     b3e:	14078663          	beqz	a5,c8a <main+0xb86>
        printf("\n*Process Summary*\n");
     b42:	00001517          	auipc	a0,0x1
     b46:	fee50513          	addi	a0,a0,-18 # 1b30 <malloc+0x218>
     b4a:	517000ef          	jal	1860 <printf>
        for (int i = 0; i < proc_count; i++) {
     b4e:	77f9                	lui	a5,0xffffe
     b50:	91078793          	addi	a5,a5,-1776 # ffffffffffffd910 <base+0xffffffffffffa8f0>
     b54:	008784b3          	add	s1,a5,s0
     b58:	8926                	mv	s2,s1
     b5a:	89da                	mv	s3,s6
     b5c:	0159df63          	bge	s3,s5,b7a <main+0xa76>
            printf("PID %d -- %s\n", procs[i].pid, procs[i].name);
     b60:	864a                	mv	a2,s2
     b62:	01092583          	lw	a1,16(s2)
     b66:	00001517          	auipc	a0,0x1
     b6a:	fe250513          	addi	a0,a0,-30 # 1b48 <malloc+0x230>
     b6e:	4f3000ef          	jal	1860 <printf>
        for (int i = 0; i < proc_count; i++) {
     b72:	2985                	addiw	s3,s3,1
     b74:	09890913          	addi	s2,s2,152
     b78:	b7d5                	j	b5c <main+0xa58>
        }
    }

    if (flag_fork) {
     b7a:	00002797          	auipc	a5,0x2
     b7e:	4867a783          	lw	a5,1158(a5) # 3000 <flag_fork>
     b82:	e7a9                	bnez	a5,bcc <main+0xac8>
                printf("PID %d -- %s: %d forks\n", procs[i].pid, procs[i].name, procs[i].fork_count);
            }
        }
    }

    if (flag_sys) {
     b84:	00002797          	auipc	a5,0x2
     b88:	4847a783          	lw	a5,1156(a5) # 3008 <flag_sys>
     b8c:	0e078f63          	beqz	a5,c8a <main+0xb86>
        printf("\n*Syscall Summary*\n");
     b90:	00001517          	auipc	a0,0x1
     b94:	ff050513          	addi	a0,a0,-16 # 1b80 <malloc+0x268>
     b98:	4c9000ef          	jal	1860 <printf>
        for (int i = 0; i < proc_count; i++) {
     b9c:	77f9                	lui	a5,0xffffe
     b9e:	91078793          	addi	a5,a5,-1776 # ffffffffffffd910 <base+0xffffffffffffa8f0>
     ba2:	97a2                	add	a5,a5,s0
     ba4:	7779                	lui	a4,0xffffe
     ba6:	82870713          	addi	a4,a4,-2008 # ffffffffffffd828 <base+0xffffffffffffa808>
     baa:	9722                	add	a4,a4,s0
     bac:	e31c                	sd	a5,0(a4)
     bae:	7779                	lui	a4,0xffffe
     bb0:	84870713          	addi	a4,a4,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     bb4:	9722                	add	a4,a4,s0
     bb6:	01673023          	sd	s6,0(a4)
     bba:	00001497          	auipc	s1,0x1
     bbe:	48648493          	addi	s1,s1,1158 # 2040 <syscall_names+0xe0>
            printf("PID %d -- %s:\n", procs[i].pid, procs[i].name);
            for (int j = 1; j < 29; j++) {
                if (procs[i].sys_count[j] > 0) {
                    printf("    %s: %d\n", syscall_names[j] ? syscall_names[j] : "unknown", procs[i].sys_count[j]);
     bc2:	00001a17          	auipc	s4,0x1
     bc6:	e4ea0a13          	addi	s4,s4,-434 # 1a10 <malloc+0xf8>
        for (int i = 0; i < proc_count; i++) {
     bca:	a069                	j	c54 <main+0xb50>
        printf("\n*Fork Events*\n");
     bcc:	00001517          	auipc	a0,0x1
     bd0:	f8c50513          	addi	a0,a0,-116 # 1b58 <malloc+0x240>
     bd4:	48d000ef          	jal	1860 <printf>
        for (int i = 0; i < proc_count; i++) {
     bd8:	89da                	mv	s3,s6
                printf("PID %d -- %s: %d forks\n", procs[i].pid, procs[i].name, procs[i].fork_count);
     bda:	00001917          	auipc	s2,0x1
     bde:	f8e90913          	addi	s2,s2,-114 # 1b68 <malloc+0x250>
        for (int i = 0; i < proc_count; i++) {
     be2:	a021                	j	bea <main+0xae6>
     be4:	2985                	addiw	s3,s3,1
     be6:	09848493          	addi	s1,s1,152
     bea:	f959dde3          	bge	s3,s5,b84 <main+0xa80>
            if (procs[i].fork_count > 0) {
     bee:	48d4                	lw	a3,20(s1)
     bf0:	fed05ae3          	blez	a3,be4 <main+0xae0>
                printf("PID %d -- %s: %d forks\n", procs[i].pid, procs[i].name, procs[i].fork_count);
     bf4:	8626                	mv	a2,s1
     bf6:	488c                	lw	a1,16(s1)
     bf8:	854a                	mv	a0,s2
     bfa:	467000ef          	jal	1860 <printf>
     bfe:	b7dd                	j	be4 <main+0xae0>
                    printf("    %s: %d\n", syscall_names[j] ? syscall_names[j] : "unknown", procs[i].sys_count[j]);
     c00:	00001517          	auipc	a0,0x1
     c04:	fa850513          	addi	a0,a0,-88 # 1ba8 <malloc+0x290>
     c08:	459000ef          	jal	1860 <printf>
            for (int j = 1; j < 29; j++) {
     c0c:	0991                	addi	s3,s3,4
     c0e:	0921                	addi	s2,s2,8
     c10:	00990b63          	beq	s2,s1,c26 <main+0xb22>
                if (procs[i].sys_count[j] > 0) {
     c14:	0289a603          	lw	a2,40(s3)
     c18:	fec05ae3          	blez	a2,c0c <main+0xb08>
                    printf("    %s: %d\n", syscall_names[j] ? syscall_names[j] : "unknown", procs[i].sys_count[j]);
     c1c:	00893583          	ld	a1,8(s2)
     c20:	f1e5                	bnez	a1,c00 <main+0xafc>
     c22:	85d2                	mv	a1,s4
     c24:	bff1                	j	c00 <main+0xafc>
        for (int i = 0; i < proc_count; i++) {
     c26:	77f9                	lui	a5,0xffffe
     c28:	84878793          	addi	a5,a5,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     c2c:	97a2                	add	a5,a5,s0
     c2e:	639c                	ld	a5,0(a5)
     c30:	2785                	addiw	a5,a5,1
     c32:	7779                	lui	a4,0xffffe
     c34:	84870713          	addi	a4,a4,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     c38:	9722                	add	a4,a4,s0
     c3a:	e31c                	sd	a5,0(a4)
     c3c:	77f9                	lui	a5,0xffffe
     c3e:	82878793          	addi	a5,a5,-2008 # ffffffffffffd828 <base+0xffffffffffffa808>
     c42:	97a2                	add	a5,a5,s0
     c44:	639c                	ld	a5,0(a5)
     c46:	09878793          	addi	a5,a5,152
     c4a:	7779                	lui	a4,0xffffe
     c4c:	82870713          	addi	a4,a4,-2008 # ffffffffffffd828 <base+0xffffffffffffa808>
     c50:	9722                	add	a4,a4,s0
     c52:	e31c                	sd	a5,0(a4)
     c54:	77f9                	lui	a5,0xffffe
     c56:	84878793          	addi	a5,a5,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     c5a:	97a2                	add	a5,a5,s0
     c5c:	639c                	ld	a5,0(a5)
     c5e:	0357d663          	bge	a5,s5,c8a <main+0xb86>
            printf("PID %d -- %s:\n", procs[i].pid, procs[i].name);
     c62:	77f9                	lui	a5,0xffffe
     c64:	82878793          	addi	a5,a5,-2008 # ffffffffffffd828 <base+0xffffffffffffa808>
     c68:	97a2                	add	a5,a5,s0
     c6a:	0007b983          	ld	s3,0(a5)
     c6e:	864e                	mv	a2,s3
     c70:	0109a583          	lw	a1,16(s3)
     c74:	00001517          	auipc	a0,0x1
     c78:	f2450513          	addi	a0,a0,-220 # 1b98 <malloc+0x280>
     c7c:	3e5000ef          	jal	1860 <printf>
            for (int j = 1; j < 29; j++) {
     c80:	00001917          	auipc	s2,0x1
     c84:	2e090913          	addi	s2,s2,736 # 1f60 <syscall_names>
     c88:	b771                	j	c14 <main+0xb10>
                }
            }
        }
    }

    if (flag_ctx) {
     c8a:	00002797          	auipc	a5,0x2
     c8e:	37a7a783          	lw	a5,890(a5) # 3004 <flag_ctx>
     c92:	0e079a63          	bnez	a5,d86 <main+0xc82>
            }
        }
    }

    // Print PMU results
    printf("\n*PMU Summary*\n");
     c96:	00001517          	auipc	a0,0x1
     c9a:	f8a50513          	addi	a0,a0,-118 # 1c20 <malloc+0x308>
     c9e:	3c3000ef          	jal	1860 <printf>
    printf("Total Cycles: %lu\n", c1 - c0);
     ca2:	77f9                	lui	a5,0xffffe
     ca4:	82078793          	addi	a5,a5,-2016 # ffffffffffffd820 <base+0xffffffffffffa800>
     ca8:	97a2                	add	a5,a5,s0
     caa:	639c                	ld	a5,0(a5)
     cac:	41878933          	sub	s2,a5,s8
     cb0:	85ca                	mv	a1,s2
     cb2:	00001517          	auipc	a0,0x1
     cb6:	f7e50513          	addi	a0,a0,-130 # 1c30 <malloc+0x318>
     cba:	3a7000ef          	jal	1860 <printf>
    printf("Total Instructions Retired: %lu\n", i1 - i0);
     cbe:	77f9                	lui	a5,0xffffe
     cc0:	81878793          	addi	a5,a5,-2024 # ffffffffffffd818 <base+0xffffffffffffa7f8>
     cc4:	97a2                	add	a5,a5,s0
     cc6:	639c                	ld	a5,0(a5)
     cc8:	419784b3          	sub	s1,a5,s9
     ccc:	85a6                	mv	a1,s1
     cce:	00001517          	auipc	a0,0x1
     cd2:	f7a50513          	addi	a0,a0,-134 # 1c48 <malloc+0x330>
     cd6:	38b000ef          	jal	1860 <printf>
    uint64 cycles = c1 - c0;
    uint64 instrs = i1 - i0;

    if (instrs > 0) {
     cda:	12048963          	beqz	s1,e0c <main+0xd08>
    uint64 cpi_times_100 = (cycles * 100) / instrs;  // CPI * 100
     cde:	06400593          	li	a1,100
     ce2:	02b907b3          	mul	a5,s2,a1
     ce6:	0297d7b3          	divu	a5,a5,s1
    uint64 integer_part = cpi_times_100 / 100;
    uint64 fractional_part = cpi_times_100 % 100;
     cea:	02b7f4b3          	remu	s1,a5,a1

    printf("CPI: %lu.", integer_part);
     cee:	02b7d5b3          	divu	a1,a5,a1
     cf2:	00001517          	auipc	a0,0x1
     cf6:	f7e50513          	addi	a0,a0,-130 # 1c70 <malloc+0x358>
     cfa:	367000ef          	jal	1860 <printf>
    if (fractional_part < 10) {
     cfe:	47a5                	li	a5,9
     d00:	0e97ff63          	bgeu	a5,s1,dfe <main+0xcfa>
        printf("0");
    }
    printf("%lu\n", fractional_part);
     d04:	85a6                	mv	a1,s1
     d06:	00001517          	auipc	a0,0x1
     d0a:	f8250513          	addi	a0,a0,-126 # 1c88 <malloc+0x370>
     d0e:	353000ef          	jal	1860 <printf>
    } else {
        printf("CPI: N/A (no instructions retired)\n");
    }


    int fd = open("probe.out", 0x001 | 0x200 | 0x400);  // O_WRONLY | O_CREATE | O_TRUNC
     d12:	60100593          	li	a1,1537
     d16:	00001517          	auipc	a0,0x1
     d1a:	fa250513          	addi	a0,a0,-94 # 1cb8 <malloc+0x3a0>
     d1e:	704000ef          	jal	1422 <open>
     d22:	84aa                	mv	s1,a0
    if (fd < 0) {
     d24:	0e054b63          	bltz	a0,e1a <main+0xd16>
        printf("Failed to open probe.out\n");
        exit(1);
    }

    // Print events in order
    if (flag_ctx || flag_fork || flag_sys) {
     d28:	00002797          	auipc	a5,0x2
     d2c:	2dc7a783          	lw	a5,732(a5) # 3004 <flag_ctx>
     d30:	00002717          	auipc	a4,0x2
     d34:	2d072703          	lw	a4,720(a4) # 3000 <flag_fork>
     d38:	8fd9                	or	a5,a5,a4
     d3a:	00002717          	auipc	a4,0x2
     d3e:	2ce72703          	lw	a4,718(a4) # 3008 <flag_sys>
     d42:	8fd9                	or	a5,a5,a4
     d44:	0e078463          	beqz	a5,e2c <main+0xd28>
        printf("\nLogged events in order:\n");
     d48:	00001517          	auipc	a0,0x1
     d4c:	fa050513          	addi	a0,a0,-96 # 1ce8 <malloc+0x3d0>
     d50:	311000ef          	jal	1860 <printf>
        fprintf(fd, "Logged events in order:\n");
     d54:	00001597          	auipc	a1,0x1
     d58:	fb458593          	addi	a1,a1,-76 # 1d08 <malloc+0x3f0>
     d5c:	8526                	mv	a0,s1
     d5e:	2d9000ef          	jal	1836 <fprintf>
    } else {
        printf("\nNo event logging flags set, no events to display.\n");
    }

    uint64 start_cycle = 0;
    struct generic_event start_event = events[0];
     d62:	77f9                	lui	a5,0xffffe
     d64:	85078793          	addi	a5,a5,-1968 # ffffffffffffd850 <base+0xffffffffffffa830>
     d68:	97a2                	add	a5,a5,s0
     d6a:	639c                	ld	a5,0(a5)
     d6c:	639c                	ld	a5,0(a5)
     d6e:	7779                	lui	a4,0xffffe
     d70:	84870713          	addi	a4,a4,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     d74:	9722                	add	a4,a4,s0
     d76:	e31c                	sd	a5,0(a4)
    start_cycle = start_event.cycle;

    char ts[20];   // timestamp string

    for (int i = 0; i < total_events; i++) {
     d78:	8ada                	mv	s5,s6
        if (ev.type == 3 && usys[ev.index].sysnum == 1 && flag_fork == 1) { continue; }
        if (ev.type == 3 && usys[ev.index].sysnum == 7 && flag_fork == 1) { continue; }

        uint64 t = 0;
        t = ev.cycle - start_cycle;
        ultoa(t, ts);
     d7a:	77f9                	lui	a5,0xffffe
     d7c:	8f878793          	addi	a5,a5,-1800 # ffffffffffffd8f8 <base+0xffffffffffffa8d8>
     d80:	97a2                	add	a5,a5,s0
     d82:	8cbe                	mv	s9,a5
    for (int i = 0; i < total_events; i++) {
     d84:	aa61                	j	f1c <main+0xe18>
        printf("\n*Context Switch Summary*\n");
     d86:	00001517          	auipc	a0,0x1
     d8a:	e3250513          	addi	a0,a0,-462 # 1bb8 <malloc+0x2a0>
     d8e:	2d3000ef          	jal	1860 <printf>
        for (int i = 0; i < proc_count; i++) {
     d92:	77f9                	lui	a5,0xffffe
     d94:	91078793          	addi	a5,a5,-1776 # ffffffffffffd910 <base+0xffffffffffffa8f0>
     d98:	008784b3          	add	s1,a5,s0
     d9c:	8a5a                	mv	s4,s6
                printf("    CPU 2 switches: %d\n", procs[i].ctx_count[2]);
     d9e:	00001917          	auipc	s2,0x1
     da2:	e6a90913          	addi	s2,s2,-406 # 1c08 <malloc+0x2f0>
        for (int i = 0; i < proc_count; i++) {
     da6:	a015                	j	dca <main+0xcc6>
                printf("    CPU 0 switches: %d\n", procs[i].ctx_count[0]);
     da8:	00001517          	auipc	a0,0x1
     dac:	e3050513          	addi	a0,a0,-464 # 1bd8 <malloc+0x2c0>
     db0:	2b1000ef          	jal	1860 <printf>
     db4:	a80d                	j	de6 <main+0xce2>
                printf("    CPU 1 switches: %d\n", procs[i].ctx_count[1]);
     db6:	00001517          	auipc	a0,0x1
     dba:	e3a50513          	addi	a0,a0,-454 # 1bf0 <malloc+0x2d8>
     dbe:	2a3000ef          	jal	1860 <printf>
     dc2:	a035                	j	dee <main+0xcea>
        for (int i = 0; i < proc_count; i++) {
     dc4:	2a05                	addiw	s4,s4,1
     dc6:	09848493          	addi	s1,s1,152
     dca:	ed5a56e3          	bge	s4,s5,c96 <main+0xb92>
            printf("PID %d -- %s:\n", procs[i].pid, procs[i].name);
     dce:	89a6                	mv	s3,s1
     dd0:	8626                	mv	a2,s1
     dd2:	488c                	lw	a1,16(s1)
     dd4:	00001517          	auipc	a0,0x1
     dd8:	dc450513          	addi	a0,a0,-572 # 1b98 <malloc+0x280>
     ddc:	285000ef          	jal	1860 <printf>
            if (procs[i].ctx_count[0] > 0) {
     de0:	4c8c                	lw	a1,24(s1)
     de2:	fcb043e3          	bgtz	a1,da8 <main+0xca4>
            if (procs[i].ctx_count[1] > 0) {
     de6:	01c9a583          	lw	a1,28(s3)
     dea:	fcb046e3          	bgtz	a1,db6 <main+0xcb2>
            if (procs[i].ctx_count[2] > 0) {
     dee:	0209a583          	lw	a1,32(s3)
     df2:	fcb059e3          	blez	a1,dc4 <main+0xcc0>
                printf("    CPU 2 switches: %d\n", procs[i].ctx_count[2]);
     df6:	854a                	mv	a0,s2
     df8:	269000ef          	jal	1860 <printf>
     dfc:	b7e1                	j	dc4 <main+0xcc0>
        printf("0");
     dfe:	00001517          	auipc	a0,0x1
     e02:	e8250513          	addi	a0,a0,-382 # 1c80 <malloc+0x368>
     e06:	25b000ef          	jal	1860 <printf>
     e0a:	bded                	j	d04 <main+0xc00>
        printf("CPI: N/A (no instructions retired)\n");
     e0c:	00001517          	auipc	a0,0x1
     e10:	e8450513          	addi	a0,a0,-380 # 1c90 <malloc+0x378>
     e14:	24d000ef          	jal	1860 <printf>
     e18:	bded                	j	d12 <main+0xc0e>
        printf("Failed to open probe.out\n");
     e1a:	00001517          	auipc	a0,0x1
     e1e:	eae50513          	addi	a0,a0,-338 # 1cc8 <malloc+0x3b0>
     e22:	23f000ef          	jal	1860 <printf>
        exit(1);
     e26:	4505                	li	a0,1
     e28:	5ba000ef          	jal	13e2 <exit>
        printf("\nNo event logging flags set, no events to display.\n");
     e2c:	00001517          	auipc	a0,0x1
     e30:	efc50513          	addi	a0,a0,-260 # 1d28 <malloc+0x410>
     e34:	22d000ef          	jal	1860 <printf>
     e38:	b72d                	j	d62 <main+0xc5e>
        if (ev.type == 3 && usys[ev.index].sysnum == 1 && flag_fork == 1) { continue; }
     e3a:	00599793          	slli	a5,s3,0x5
     e3e:	97ea                	add	a5,a5,s10
     e40:	4bdc                	lw	a5,20(a5)
     e42:	4685                	li	a3,1
     e44:	00d78d63          	beq	a5,a3,e5e <main+0xd5a>
        if (ev.type == 3 && usys[ev.index].sysnum == 7 && flag_fork == 1) { continue; }
     e48:	469d                	li	a3,7
     e4a:	0ed79863          	bne	a5,a3,f3a <main+0xe36>
     e4e:	00002697          	auipc	a3,0x2
     e52:	1b26a683          	lw	a3,434(a3) # 3000 <flag_fork>
     e56:	4785                	li	a5,1
     e58:	0ef69163          	bne	a3,a5,f3a <main+0xe36>
     e5c:	a065                	j	f04 <main+0xe00>
        if (ev.type == 3 && usys[ev.index].sysnum == 1 && flag_fork == 1) { continue; }
     e5e:	00002697          	auipc	a3,0x2
     e62:	1a26a683          	lw	a3,418(a3) # 3000 <flag_fork>
     e66:	0cf69a63          	bne	a3,a5,f3a <main+0xe36>
     e6a:	a869                	j	f04 <main+0xe00>

        // print with brackets manually
        int pad = 8 - strlen(ts);  // desired width
        if (i < 25) {
            printf("[");
     e6c:	00001517          	auipc	a0,0x1
     e70:	ef450513          	addi	a0,a0,-268 # 1d60 <malloc+0x448>
     e74:	1ed000ef          	jal	1860 <printf>
            for (int k = 0; k < pad; k++) printf(" ");
     e78:	895a                	mv	s2,s6
     e7a:	a801                	j	e8a <main+0xd86>
     e7c:	00001517          	auipc	a0,0x1
     e80:	eec50513          	addi	a0,a0,-276 # 1d68 <malloc+0x450>
     e84:	1dd000ef          	jal	1860 <printf>
     e88:	2905                	addiw	s2,s2,1
     e8a:	ff4949e3          	blt	s2,s4,e7c <main+0xd78>
            printf("%s] ", ts);
     e8e:	77f9                	lui	a5,0xffffe
     e90:	8f878793          	addi	a5,a5,-1800 # ffffffffffffd8f8 <base+0xffffffffffffa8d8>
     e94:	008785b3          	add	a1,a5,s0
     e98:	00001517          	auipc	a0,0x1
     e9c:	ed850513          	addi	a0,a0,-296 # 1d70 <malloc+0x458>
     ea0:	1c1000ef          	jal	1860 <printf>
        }

        // Print "..." after 25 events
        if (i == 25) {
     ea4:	a0c9                	j	f66 <main+0xe62>
            printf("\nWriting output to <probe.out>... please wait.\n");
     ea6:	00001517          	auipc	a0,0x1
     eaa:	ed250513          	addi	a0,a0,-302 # 1d78 <malloc+0x460>
     eae:	1b3000ef          	jal	1860 <printf>
     eb2:	a855                	j	f66 <main+0xe62>
        }

        fprintf(fd, "[");
        for (int k = 0; k < pad; k++) fprintf(fd, " ");
     eb4:	00001597          	auipc	a1,0x1
     eb8:	eb458593          	addi	a1,a1,-332 # 1d68 <malloc+0x450>
     ebc:	8526                	mv	a0,s1
     ebe:	179000ef          	jal	1836 <fprintf>
     ec2:	2905                	addiw	s2,s2,1
     ec4:	ff4948e3          	blt	s2,s4,eb4 <main+0xdb0>
        fprintf(fd, "%s] ", ts);
     ec8:	8666                	mv	a2,s9
     eca:	00001597          	auipc	a1,0x1
     ece:	ea658593          	addi	a1,a1,-346 # 1d70 <malloc+0x458>
     ed2:	8526                	mv	a0,s1
     ed4:	163000ef          	jal	1836 <fprintf>

        if (ev.type == 0) { // fork
     ed8:	0c0c1163          	bnez	s8,f9a <main+0xe96>
            int idx = ev.index;
            if (i < 25) {
     edc:	47e1                	li	a5,24
     ede:	0957dd63          	bge	a5,s5,f78 <main+0xe74>
                printf("fork: %s (pid %d) -> %s (pid %d)\n",
                ufork[idx].parent_name, ufork[idx].parent_pid,
                ufork[idx].child_name, ufork[idx].child_pid);
            }
            fprintf(fd, "fork: %s (pid %d) -> %s (pid %d)\n",
                ufork[idx].parent_name, ufork[idx].parent_pid,
     ee2:	03000613          	li	a2,48
     ee6:	02c98633          	mul	a2,s3,a2
     eea:	966e                	add	a2,a2,s11
            fprintf(fd, "fork: %s (pid %d) -> %s (pid %d)\n",
     eec:	4e5c                	lw	a5,28(a2)
     eee:	02060713          	addi	a4,a2,32
     ef2:	4614                	lw	a3,8(a2)
     ef4:	0631                	addi	a2,a2,12
     ef6:	00001597          	auipc	a1,0x1
     efa:	eb258593          	addi	a1,a1,-334 # 1da8 <malloc+0x490>
     efe:	8526                	mv	a0,s1
     f00:	137000ef          	jal	1836 <fprintf>
    for (int i = 0; i < total_events; i++) {
     f04:	2a85                	addiw	s5,s5,1
     f06:	77f9                	lui	a5,0xffffe
     f08:	81078793          	addi	a5,a5,-2032 # ffffffffffffd810 <base+0xffffffffffffa7f0>
     f0c:	97a2                	add	a5,a5,s0
     f0e:	639c                	ld	a5,0(a5)
     f10:	07c1                	addi	a5,a5,16
     f12:	7779                	lui	a4,0xffffe
     f14:	81070713          	addi	a4,a4,-2032 # ffffffffffffd810 <base+0xffffffffffffa7f0>
     f18:	9722                	add	a4,a4,s0
     f1a:	e31c                	sd	a5,0(a4)
     f1c:	197adf63          	bge	s5,s7,10ba <main+0xfb6>
        struct generic_event ev = events[i];
     f20:	77f9                	lui	a5,0xffffe
     f22:	81078793          	addi	a5,a5,-2032 # ffffffffffffd810 <base+0xffffffffffffa7f0>
     f26:	97a2                	add	a5,a5,s0
     f28:	639c                	ld	a5,0(a5)
     f2a:	873e                	mv	a4,a5
     f2c:	4794                	lw	a3,8(a5)
     f2e:	8c36                	mv	s8,a3
     f30:	00c7a983          	lw	s3,12(a5)
        if (ev.type == 3 && usys[ev.index].sysnum == 1 && flag_fork == 1) { continue; }
     f34:	478d                	li	a5,3
     f36:	f0f682e3          	beq	a3,a5,e3a <main+0xd36>
        t = ev.cycle - start_cycle;
     f3a:	6308                	ld	a0,0(a4)
        ultoa(t, ts);
     f3c:	85e6                	mv	a1,s9
     f3e:	77f9                	lui	a5,0xffffe
     f40:	84878793          	addi	a5,a5,-1976 # ffffffffffffd848 <base+0xffffffffffffa828>
     f44:	97a2                	add	a5,a5,s0
     f46:	639c                	ld	a5,0(a5)
     f48:	8d1d                	sub	a0,a0,a5
     f4a:	926ff0ef          	jal	70 <ultoa>
        int pad = 8 - strlen(ts);  // desired width
     f4e:	8566                	mv	a0,s9
     f50:	23c000ef          	jal	118c <strlen>
     f54:	47a1                	li	a5,8
     f56:	40a78a3b          	subw	s4,a5,a0
        if (i < 25) {
     f5a:	47e1                	li	a5,24
     f5c:	f157d8e3          	bge	a5,s5,e6c <main+0xd68>
        if (i == 25) {
     f60:	47e5                	li	a5,25
     f62:	f4fa82e3          	beq	s5,a5,ea6 <main+0xda2>
        fprintf(fd, "[");
     f66:	00001597          	auipc	a1,0x1
     f6a:	dfa58593          	addi	a1,a1,-518 # 1d60 <malloc+0x448>
     f6e:	8526                	mv	a0,s1
     f70:	0c7000ef          	jal	1836 <fprintf>
        for (int k = 0; k < pad; k++) fprintf(fd, " ");
     f74:	895a                	mv	s2,s6
     f76:	b7b9                	j	ec4 <main+0xdc0>
                ufork[idx].parent_name, ufork[idx].parent_pid,
     f78:	03000593          	li	a1,48
     f7c:	02b985b3          	mul	a1,s3,a1
     f80:	95ee                	add	a1,a1,s11
                printf("fork: %s (pid %d) -> %s (pid %d)\n",
     f82:	4dd8                	lw	a4,28(a1)
     f84:	02058693          	addi	a3,a1,32
     f88:	4590                	lw	a2,8(a1)
     f8a:	05b1                	addi	a1,a1,12
     f8c:	00001517          	auipc	a0,0x1
     f90:	e1c50513          	addi	a0,a0,-484 # 1da8 <malloc+0x490>
     f94:	0cd000ef          	jal	1860 <printf>
     f98:	b7a9                	j	ee2 <main+0xdde>
                ufork[idx].child_name, ufork[idx].child_pid);
        } else if (ev.type == 1) { // exec
     f9a:	4785                	li	a5,1
     f9c:	04fc0263          	beq	s8,a5,fe0 <main+0xedc>
                printf("exec: %s (pid %d) -> %s\n",
                ufork[idx].parent_name, ufork[idx].child_pid, ufork[idx].child_name);
            }
            fprintf(fd, "exec: %s (pid %d) -> %s\n",
                ufork[idx].parent_name, ufork[idx].child_pid, ufork[idx].child_name);
        } else if (ev.type == 2) { // ctx
     fa0:	4789                	li	a5,2
     fa2:	08fc0363          	beq	s8,a5,1028 <main+0xf24>
                uctx[idx].to_name, uctx[idx].to_pid);
            }
            fprintf(fd, "ctx switch: CPU %d -> %s (pid %d)\n",
                uctx[idx].cpu_id,
                uctx[idx].to_name, uctx[idx].to_pid);
        } else if (ev.type == 3) { // sys
     fa6:	470d                	li	a4,3
     fa8:	f4ec1ee3          	bne	s8,a4,f04 <main+0xe00>
            int idx = ev.index;
            if (i < 25) {
     fac:	47e1                	li	a5,24
     fae:	0d57d763          	bge	a5,s5,107c <main+0xf78>
                syscall_names[usys[idx].sysnum] ? syscall_names[usys[idx].sysnum] : "unknown",
                usys[idx].proc_name,
                usys[idx].pid);
            } 
            fprintf(fd, "%s: %s (pid %d)\n",
                syscall_names[usys[idx].sysnum] ? syscall_names[usys[idx].sysnum] : "unknown",
     fb2:	00599693          	slli	a3,s3,0x5
     fb6:	96ea                	add	a3,a3,s10
     fb8:	4ad8                	lw	a4,20(a3)
     fba:	070e                	slli	a4,a4,0x3
     fbc:	00001797          	auipc	a5,0x1
     fc0:	fa478793          	addi	a5,a5,-92 # 1f60 <syscall_names>
     fc4:	97ba                	add	a5,a5,a4
     fc6:	6390                	ld	a2,0(a5)
            fprintf(fd, "%s: %s (pid %d)\n",
     fc8:	0e060463          	beqz	a2,10b0 <main+0xfac>
     fcc:	4298                	lw	a4,0(a3)
     fce:	0691                	addi	a3,a3,4
     fd0:	00001597          	auipc	a1,0x1
     fd4:	e4858593          	addi	a1,a1,-440 # 1e18 <malloc+0x500>
     fd8:	8526                	mv	a0,s1
     fda:	05d000ef          	jal	1836 <fprintf>
     fde:	b71d                	j	f04 <main+0xe00>
            if (i < 25) {
     fe0:	47e1                	li	a5,24
     fe2:	0357d363          	bge	a5,s5,1008 <main+0xf04>
                ufork[idx].parent_name, ufork[idx].child_pid, ufork[idx].child_name);
     fe6:	03000613          	li	a2,48
     fea:	02c98633          	mul	a2,s3,a2
     fee:	966e                	add	a2,a2,s11
            fprintf(fd, "exec: %s (pid %d) -> %s\n",
     ff0:	02060713          	addi	a4,a2,32
     ff4:	4e54                	lw	a3,28(a2)
     ff6:	0631                	addi	a2,a2,12
     ff8:	00001597          	auipc	a1,0x1
     ffc:	dd858593          	addi	a1,a1,-552 # 1dd0 <malloc+0x4b8>
    1000:	8526                	mv	a0,s1
    1002:	035000ef          	jal	1836 <fprintf>
    1006:	bdfd                	j	f04 <main+0xe00>
                ufork[idx].parent_name, ufork[idx].child_pid, ufork[idx].child_name);
    1008:	03000593          	li	a1,48
    100c:	02b985b3          	mul	a1,s3,a1
    1010:	95ee                	add	a1,a1,s11
                printf("exec: %s (pid %d) -> %s\n",
    1012:	02058693          	addi	a3,a1,32
    1016:	4dd0                	lw	a2,28(a1)
    1018:	05b1                	addi	a1,a1,12
    101a:	00001517          	auipc	a0,0x1
    101e:	db650513          	addi	a0,a0,-586 # 1dd0 <malloc+0x4b8>
    1022:	03f000ef          	jal	1860 <printf>
    1026:	b7c1                	j	fe6 <main+0xee2>
            if (i < 25) {
    1028:	47e1                	li	a5,24
    102a:	0357d663          	bge	a5,s5,1056 <main+0xf52>
                uctx[idx].cpu_id,
    102e:	00599793          	slli	a5,s3,0x5
    1032:	7779                	lui	a4,0xffffe
    1034:	85870713          	addi	a4,a4,-1960 # ffffffffffffd858 <base+0xffffffffffffa838>
    1038:	9722                	add	a4,a4,s0
    103a:	6318                	ld	a4,0(a4)
    103c:	97ba                	add	a5,a5,a4
            fprintf(fd, "ctx switch: CPU %d -> %s (pid %d)\n",
    103e:	43d8                	lw	a4,4(a5)
    1040:	00878693          	addi	a3,a5,8
    1044:	4390                	lw	a2,0(a5)
    1046:	00001597          	auipc	a1,0x1
    104a:	daa58593          	addi	a1,a1,-598 # 1df0 <malloc+0x4d8>
    104e:	8526                	mv	a0,s1
    1050:	7e6000ef          	jal	1836 <fprintf>
    1054:	bd45                	j	f04 <main+0xe00>
                uctx[idx].cpu_id,
    1056:	00599793          	slli	a5,s3,0x5
    105a:	7779                	lui	a4,0xffffe
    105c:	85870713          	addi	a4,a4,-1960 # ffffffffffffd858 <base+0xffffffffffffa838>
    1060:	9722                	add	a4,a4,s0
    1062:	6318                	ld	a4,0(a4)
    1064:	97ba                	add	a5,a5,a4
            printf("ctx switch: CPU %d -> %s (pid %d)\n",
    1066:	43d4                	lw	a3,4(a5)
    1068:	00878613          	addi	a2,a5,8
    106c:	438c                	lw	a1,0(a5)
    106e:	00001517          	auipc	a0,0x1
    1072:	d8250513          	addi	a0,a0,-638 # 1df0 <malloc+0x4d8>
    1076:	7ea000ef          	jal	1860 <printf>
    107a:	bf55                	j	102e <main+0xf2a>
                syscall_names[usys[idx].sysnum] ? syscall_names[usys[idx].sysnum] : "unknown",
    107c:	00599613          	slli	a2,s3,0x5
    1080:	966a                	add	a2,a2,s10
    1082:	4a58                	lw	a4,20(a2)
    1084:	070e                	slli	a4,a4,0x3
    1086:	00001797          	auipc	a5,0x1
    108a:	eda78793          	addi	a5,a5,-294 # 1f60 <syscall_names>
    108e:	97ba                	add	a5,a5,a4
    1090:	638c                	ld	a1,0(a5)
            printf("%s: %s (pid %d)\n",
    1092:	c991                	beqz	a1,10a6 <main+0xfa2>
    1094:	4214                	lw	a3,0(a2)
    1096:	0611                	addi	a2,a2,4
    1098:	00001517          	auipc	a0,0x1
    109c:	d8050513          	addi	a0,a0,-640 # 1e18 <malloc+0x500>
    10a0:	7c0000ef          	jal	1860 <printf>
    10a4:	b739                	j	fb2 <main+0xeae>
    10a6:	00001597          	auipc	a1,0x1
    10aa:	96a58593          	addi	a1,a1,-1686 # 1a10 <malloc+0xf8>
    10ae:	b7dd                	j	1094 <main+0xf90>
            fprintf(fd, "%s: %s (pid %d)\n",
    10b0:	00001617          	auipc	a2,0x1
    10b4:	96060613          	addi	a2,a2,-1696 # 1a10 <malloc+0xf8>
    10b8:	bf11                	j	fcc <main+0xec8>
                usys[idx].proc_name,
                usys[idx].pid);  
        }
    }

    if (total_events > 25) {
    10ba:	47e5                	li	a5,25
    10bc:	0777c163          	blt	a5,s7,111e <main+0x101a>
        printf("See the log file <probe.out> for more details.\n");
    }

    // Free memory
    free(ufork);
    10c0:	856e                	mv	a0,s11
    10c2:	7d0000ef          	jal	1892 <free>
    free(uctx);
    10c6:	77f9                	lui	a5,0xffffe
    10c8:	85878793          	addi	a5,a5,-1960 # ffffffffffffd858 <base+0xffffffffffffa838>
    10cc:	97a2                	add	a5,a5,s0
    10ce:	6388                	ld	a0,0(a5)
    10d0:	7c2000ef          	jal	1892 <free>
    free(usys);
    10d4:	856a                	mv	a0,s10
    10d6:	7bc000ef          	jal	1892 <free>
    free(nf_ptr);
    10da:	77f9                	lui	a5,0xffffe
    10dc:	84078793          	addi	a5,a5,-1984 # ffffffffffffd840 <base+0xffffffffffffa820>
    10e0:	97a2                	add	a5,a5,s0
    10e2:	6388                	ld	a0,0(a5)
    10e4:	7ae000ef          	jal	1892 <free>
    free(nc_ptr);
    10e8:	77f9                	lui	a5,0xffffe
    10ea:	83878793          	addi	a5,a5,-1992 # ffffffffffffd838 <base+0xffffffffffffa818>
    10ee:	97a2                	add	a5,a5,s0
    10f0:	6388                	ld	a0,0(a5)
    10f2:	7a0000ef          	jal	1892 <free>
    free(ns_ptr);
    10f6:	77f9                	lui	a5,0xffffe
    10f8:	83078793          	addi	a5,a5,-2000 # ffffffffffffd830 <base+0xffffffffffffa810>
    10fc:	97a2                	add	a5,a5,s0
    10fe:	6388                	ld	a0,0(a5)
    1100:	792000ef          	jal	1892 <free>
    free(events);
    1104:	77f9                	lui	a5,0xffffe
    1106:	85078793          	addi	a5,a5,-1968 # ffffffffffffd850 <base+0xffffffffffffa830>
    110a:	97a2                	add	a5,a5,s0
    110c:	6388                	ld	a0,0(a5)
    110e:	784000ef          	jal	1892 <free>

    close(fd);
    1112:	8526                	mv	a0,s1
    1114:	2f6000ef          	jal	140a <close>

    exit(0);
    1118:	4501                	li	a0,0
    111a:	2c8000ef          	jal	13e2 <exit>
        printf("See the log file <probe.out> for more details.\n");
    111e:	00001517          	auipc	a0,0x1
    1122:	d1250513          	addi	a0,a0,-750 # 1e30 <malloc+0x518>
    1126:	73a000ef          	jal	1860 <printf>
    112a:	bf59                	j	10c0 <main+0xfbc>

000000000000112c <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    112c:	1141                	addi	sp,sp,-16
    112e:	e406                	sd	ra,8(sp)
    1130:	e022                	sd	s0,0(sp)
    1132:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    1134:	fd1fe0ef          	jal	104 <main>
  exit(r);
    1138:	2aa000ef          	jal	13e2 <exit>

000000000000113c <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
    113c:	1141                	addi	sp,sp,-16
    113e:	e406                	sd	ra,8(sp)
    1140:	e022                	sd	s0,0(sp)
    1142:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
    1144:	87aa                	mv	a5,a0
    1146:	0585                	addi	a1,a1,1
    1148:	0785                	addi	a5,a5,1
    114a:	fff5c703          	lbu	a4,-1(a1)
    114e:	fee78fa3          	sb	a4,-1(a5)
    1152:	fb75                	bnez	a4,1146 <strcpy+0xa>
    ;
  return os;
}
    1154:	60a2                	ld	ra,8(sp)
    1156:	6402                	ld	s0,0(sp)
    1158:	0141                	addi	sp,sp,16
    115a:	8082                	ret

000000000000115c <strcmp>:

int
strcmp(const char *p, const char *q)
{
    115c:	1141                	addi	sp,sp,-16
    115e:	e406                	sd	ra,8(sp)
    1160:	e022                	sd	s0,0(sp)
    1162:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
    1164:	00054783          	lbu	a5,0(a0)
    1168:	cb91                	beqz	a5,117c <strcmp+0x20>
    116a:	0005c703          	lbu	a4,0(a1)
    116e:	00f71763          	bne	a4,a5,117c <strcmp+0x20>
    p++, q++;
    1172:	0505                	addi	a0,a0,1
    1174:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
    1176:	00054783          	lbu	a5,0(a0)
    117a:	fbe5                	bnez	a5,116a <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
    117c:	0005c503          	lbu	a0,0(a1)
}
    1180:	40a7853b          	subw	a0,a5,a0
    1184:	60a2                	ld	ra,8(sp)
    1186:	6402                	ld	s0,0(sp)
    1188:	0141                	addi	sp,sp,16
    118a:	8082                	ret

000000000000118c <strlen>:

uint
strlen(const char *s)
{
    118c:	1141                	addi	sp,sp,-16
    118e:	e406                	sd	ra,8(sp)
    1190:	e022                	sd	s0,0(sp)
    1192:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    1194:	00054783          	lbu	a5,0(a0)
    1198:	cf91                	beqz	a5,11b4 <strlen+0x28>
    119a:	00150793          	addi	a5,a0,1
    119e:	86be                	mv	a3,a5
    11a0:	0785                	addi	a5,a5,1
    11a2:	fff7c703          	lbu	a4,-1(a5)
    11a6:	ff65                	bnez	a4,119e <strlen+0x12>
    11a8:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    11ac:	60a2                	ld	ra,8(sp)
    11ae:	6402                	ld	s0,0(sp)
    11b0:	0141                	addi	sp,sp,16
    11b2:	8082                	ret
  for(n = 0; s[n]; n++)
    11b4:	4501                	li	a0,0
    11b6:	bfdd                	j	11ac <strlen+0x20>

00000000000011b8 <memset>:

void*
memset(void *dst, int c, uint n)
{
    11b8:	1141                	addi	sp,sp,-16
    11ba:	e406                	sd	ra,8(sp)
    11bc:	e022                	sd	s0,0(sp)
    11be:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    11c0:	ca19                	beqz	a2,11d6 <memset+0x1e>
    11c2:	87aa                	mv	a5,a0
    11c4:	1602                	slli	a2,a2,0x20
    11c6:	9201                	srli	a2,a2,0x20
    11c8:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    11cc:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    11d0:	0785                	addi	a5,a5,1
    11d2:	fee79de3          	bne	a5,a4,11cc <memset+0x14>
  }
  return dst;
}
    11d6:	60a2                	ld	ra,8(sp)
    11d8:	6402                	ld	s0,0(sp)
    11da:	0141                	addi	sp,sp,16
    11dc:	8082                	ret

00000000000011de <strchr>:

char*
strchr(const char *s, char c)
{
    11de:	1141                	addi	sp,sp,-16
    11e0:	e406                	sd	ra,8(sp)
    11e2:	e022                	sd	s0,0(sp)
    11e4:	0800                	addi	s0,sp,16
  for(; *s; s++)
    11e6:	00054783          	lbu	a5,0(a0)
    11ea:	cf81                	beqz	a5,1202 <strchr+0x24>
    if(*s == c)
    11ec:	00f58763          	beq	a1,a5,11fa <strchr+0x1c>
  for(; *s; s++)
    11f0:	0505                	addi	a0,a0,1
    11f2:	00054783          	lbu	a5,0(a0)
    11f6:	fbfd                	bnez	a5,11ec <strchr+0xe>
      return (char*)s;
  return 0;
    11f8:	4501                	li	a0,0
}
    11fa:	60a2                	ld	ra,8(sp)
    11fc:	6402                	ld	s0,0(sp)
    11fe:	0141                	addi	sp,sp,16
    1200:	8082                	ret
  return 0;
    1202:	4501                	li	a0,0
    1204:	bfdd                	j	11fa <strchr+0x1c>

0000000000001206 <gets>:

char*
gets(char *buf, int max)
{
    1206:	711d                	addi	sp,sp,-96
    1208:	ec86                	sd	ra,88(sp)
    120a:	e8a2                	sd	s0,80(sp)
    120c:	e4a6                	sd	s1,72(sp)
    120e:	e0ca                	sd	s2,64(sp)
    1210:	fc4e                	sd	s3,56(sp)
    1212:	f852                	sd	s4,48(sp)
    1214:	f456                	sd	s5,40(sp)
    1216:	f05a                	sd	s6,32(sp)
    1218:	ec5e                	sd	s7,24(sp)
    121a:	e862                	sd	s8,16(sp)
    121c:	1080                	addi	s0,sp,96
    121e:	8baa                	mv	s7,a0
    1220:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
    1222:	892a                	mv	s2,a0
    1224:	4481                	li	s1,0
    cc = read(0, &c, 1);
    1226:	faf40b13          	addi	s6,s0,-81
    122a:	4a85                	li	s5,1
  for(i=0; i+1 < max; ){
    122c:	8c26                	mv	s8,s1
    122e:	0014899b          	addiw	s3,s1,1
    1232:	84ce                	mv	s1,s3
    1234:	0349d463          	bge	s3,s4,125c <gets+0x56>
    cc = read(0, &c, 1);
    1238:	8656                	mv	a2,s5
    123a:	85da                	mv	a1,s6
    123c:	4501                	li	a0,0
    123e:	1bc000ef          	jal	13fa <read>
    if(cc < 1)
    1242:	00a05d63          	blez	a0,125c <gets+0x56>
      break;
    buf[i++] = c;
    1246:	faf44783          	lbu	a5,-81(s0)
    124a:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
    124e:	0905                	addi	s2,s2,1
    1250:	ff678713          	addi	a4,a5,-10
    1254:	c319                	beqz	a4,125a <gets+0x54>
    1256:	17cd                	addi	a5,a5,-13
    1258:	fbf1                	bnez	a5,122c <gets+0x26>
    buf[i++] = c;
    125a:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
    125c:	9c5e                	add	s8,s8,s7
    125e:	000c0023          	sb	zero,0(s8)
  return buf;
}
    1262:	855e                	mv	a0,s7
    1264:	60e6                	ld	ra,88(sp)
    1266:	6446                	ld	s0,80(sp)
    1268:	64a6                	ld	s1,72(sp)
    126a:	6906                	ld	s2,64(sp)
    126c:	79e2                	ld	s3,56(sp)
    126e:	7a42                	ld	s4,48(sp)
    1270:	7aa2                	ld	s5,40(sp)
    1272:	7b02                	ld	s6,32(sp)
    1274:	6be2                	ld	s7,24(sp)
    1276:	6c42                	ld	s8,16(sp)
    1278:	6125                	addi	sp,sp,96
    127a:	8082                	ret

000000000000127c <stat>:

int
stat(const char *n, struct stat *st)
{
    127c:	1101                	addi	sp,sp,-32
    127e:	ec06                	sd	ra,24(sp)
    1280:	e822                	sd	s0,16(sp)
    1282:	e04a                	sd	s2,0(sp)
    1284:	1000                	addi	s0,sp,32
    1286:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    1288:	4581                	li	a1,0
    128a:	198000ef          	jal	1422 <open>
  if(fd < 0)
    128e:	02054263          	bltz	a0,12b2 <stat+0x36>
    1292:	e426                	sd	s1,8(sp)
    1294:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    1296:	85ca                	mv	a1,s2
    1298:	1a2000ef          	jal	143a <fstat>
    129c:	892a                	mv	s2,a0
  close(fd);
    129e:	8526                	mv	a0,s1
    12a0:	16a000ef          	jal	140a <close>
  return r;
    12a4:	64a2                	ld	s1,8(sp)
}
    12a6:	854a                	mv	a0,s2
    12a8:	60e2                	ld	ra,24(sp)
    12aa:	6442                	ld	s0,16(sp)
    12ac:	6902                	ld	s2,0(sp)
    12ae:	6105                	addi	sp,sp,32
    12b0:	8082                	ret
    return -1;
    12b2:	57fd                	li	a5,-1
    12b4:	893e                	mv	s2,a5
    12b6:	bfc5                	j	12a6 <stat+0x2a>

00000000000012b8 <atoi>:

int
atoi(const char *s)
{
    12b8:	1141                	addi	sp,sp,-16
    12ba:	e406                	sd	ra,8(sp)
    12bc:	e022                	sd	s0,0(sp)
    12be:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
    12c0:	00054683          	lbu	a3,0(a0)
    12c4:	fd06879b          	addiw	a5,a3,-48
    12c8:	0ff7f793          	zext.b	a5,a5
    12cc:	4625                	li	a2,9
    12ce:	02f66963          	bltu	a2,a5,1300 <atoi+0x48>
    12d2:	872a                	mv	a4,a0
  n = 0;
    12d4:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
    12d6:	0705                	addi	a4,a4,1
    12d8:	0025179b          	slliw	a5,a0,0x2
    12dc:	9fa9                	addw	a5,a5,a0
    12de:	0017979b          	slliw	a5,a5,0x1
    12e2:	9fb5                	addw	a5,a5,a3
    12e4:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
    12e8:	00074683          	lbu	a3,0(a4)
    12ec:	fd06879b          	addiw	a5,a3,-48
    12f0:	0ff7f793          	zext.b	a5,a5
    12f4:	fef671e3          	bgeu	a2,a5,12d6 <atoi+0x1e>
  return n;
}
    12f8:	60a2                	ld	ra,8(sp)
    12fa:	6402                	ld	s0,0(sp)
    12fc:	0141                	addi	sp,sp,16
    12fe:	8082                	ret
  n = 0;
    1300:	4501                	li	a0,0
    1302:	bfdd                	j	12f8 <atoi+0x40>

0000000000001304 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
    1304:	1141                	addi	sp,sp,-16
    1306:	e406                	sd	ra,8(sp)
    1308:	e022                	sd	s0,0(sp)
    130a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    130c:	02b57563          	bgeu	a0,a1,1336 <memmove+0x32>
    while(n-- > 0)
    1310:	00c05f63          	blez	a2,132e <memmove+0x2a>
    1314:	1602                	slli	a2,a2,0x20
    1316:	9201                	srli	a2,a2,0x20
    1318:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    131c:	872a                	mv	a4,a0
      *dst++ = *src++;
    131e:	0585                	addi	a1,a1,1
    1320:	0705                	addi	a4,a4,1
    1322:	fff5c683          	lbu	a3,-1(a1)
    1326:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    132a:	fee79ae3          	bne	a5,a4,131e <memmove+0x1a>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    132e:	60a2                	ld	ra,8(sp)
    1330:	6402                	ld	s0,0(sp)
    1332:	0141                	addi	sp,sp,16
    1334:	8082                	ret
    while(n-- > 0)
    1336:	fec05ce3          	blez	a2,132e <memmove+0x2a>
    dst += n;
    133a:	00c50733          	add	a4,a0,a2
    src += n;
    133e:	95b2                	add	a1,a1,a2
    1340:	fff6079b          	addiw	a5,a2,-1
    1344:	1782                	slli	a5,a5,0x20
    1346:	9381                	srli	a5,a5,0x20
    1348:	fff7c793          	not	a5,a5
    134c:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    134e:	15fd                	addi	a1,a1,-1
    1350:	177d                	addi	a4,a4,-1
    1352:	0005c683          	lbu	a3,0(a1)
    1356:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
    135a:	fef71ae3          	bne	a4,a5,134e <memmove+0x4a>
    135e:	bfc1                	j	132e <memmove+0x2a>

0000000000001360 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    1360:	1141                	addi	sp,sp,-16
    1362:	e406                	sd	ra,8(sp)
    1364:	e022                	sd	s0,0(sp)
    1366:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    1368:	c61d                	beqz	a2,1396 <memcmp+0x36>
    136a:	1602                	slli	a2,a2,0x20
    136c:	9201                	srli	a2,a2,0x20
    136e:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
    1372:	00054783          	lbu	a5,0(a0)
    1376:	0005c703          	lbu	a4,0(a1)
    137a:	00e79863          	bne	a5,a4,138a <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
    137e:	0505                	addi	a0,a0,1
    p2++;
    1380:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    1382:	fed518e3          	bne	a0,a3,1372 <memcmp+0x12>
  }
  return 0;
    1386:	4501                	li	a0,0
    1388:	a019                	j	138e <memcmp+0x2e>
      return *p1 - *p2;
    138a:	40e7853b          	subw	a0,a5,a4
}
    138e:	60a2                	ld	ra,8(sp)
    1390:	6402                	ld	s0,0(sp)
    1392:	0141                	addi	sp,sp,16
    1394:	8082                	ret
  return 0;
    1396:	4501                	li	a0,0
    1398:	bfdd                	j	138e <memcmp+0x2e>

000000000000139a <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    139a:	1141                	addi	sp,sp,-16
    139c:	e406                	sd	ra,8(sp)
    139e:	e022                	sd	s0,0(sp)
    13a0:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    13a2:	f63ff0ef          	jal	1304 <memmove>
}
    13a6:	60a2                	ld	ra,8(sp)
    13a8:	6402                	ld	s0,0(sp)
    13aa:	0141                	addi	sp,sp,16
    13ac:	8082                	ret

00000000000013ae <sbrk>:

char *
sbrk(int n) {
    13ae:	1141                	addi	sp,sp,-16
    13b0:	e406                	sd	ra,8(sp)
    13b2:	e022                	sd	s0,0(sp)
    13b4:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    13b6:	4585                	li	a1,1
    13b8:	0b2000ef          	jal	146a <sys_sbrk>
}
    13bc:	60a2                	ld	ra,8(sp)
    13be:	6402                	ld	s0,0(sp)
    13c0:	0141                	addi	sp,sp,16
    13c2:	8082                	ret

00000000000013c4 <sbrklazy>:

char *
sbrklazy(int n) {
    13c4:	1141                	addi	sp,sp,-16
    13c6:	e406                	sd	ra,8(sp)
    13c8:	e022                	sd	s0,0(sp)
    13ca:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    13cc:	4589                	li	a1,2
    13ce:	09c000ef          	jal	146a <sys_sbrk>
}
    13d2:	60a2                	ld	ra,8(sp)
    13d4:	6402                	ld	s0,0(sp)
    13d6:	0141                	addi	sp,sp,16
    13d8:	8082                	ret

00000000000013da <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    13da:	4885                	li	a7,1
 ecall
    13dc:	00000073          	ecall
 ret
    13e0:	8082                	ret

00000000000013e2 <exit>:
.global exit
exit:
 li a7, SYS_exit
    13e2:	4889                	li	a7,2
 ecall
    13e4:	00000073          	ecall
 ret
    13e8:	8082                	ret

00000000000013ea <wait>:
.global wait
wait:
 li a7, SYS_wait
    13ea:	488d                	li	a7,3
 ecall
    13ec:	00000073          	ecall
 ret
    13f0:	8082                	ret

00000000000013f2 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    13f2:	4891                	li	a7,4
 ecall
    13f4:	00000073          	ecall
 ret
    13f8:	8082                	ret

00000000000013fa <read>:
.global read
read:
 li a7, SYS_read
    13fa:	4895                	li	a7,5
 ecall
    13fc:	00000073          	ecall
 ret
    1400:	8082                	ret

0000000000001402 <write>:
.global write
write:
 li a7, SYS_write
    1402:	48c1                	li	a7,16
 ecall
    1404:	00000073          	ecall
 ret
    1408:	8082                	ret

000000000000140a <close>:
.global close
close:
 li a7, SYS_close
    140a:	48d5                	li	a7,21
 ecall
    140c:	00000073          	ecall
 ret
    1410:	8082                	ret

0000000000001412 <kill>:
.global kill
kill:
 li a7, SYS_kill
    1412:	4899                	li	a7,6
 ecall
    1414:	00000073          	ecall
 ret
    1418:	8082                	ret

000000000000141a <exec>:
.global exec
exec:
 li a7, SYS_exec
    141a:	489d                	li	a7,7
 ecall
    141c:	00000073          	ecall
 ret
    1420:	8082                	ret

0000000000001422 <open>:
.global open
open:
 li a7, SYS_open
    1422:	48bd                	li	a7,15
 ecall
    1424:	00000073          	ecall
 ret
    1428:	8082                	ret

000000000000142a <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    142a:	48c5                	li	a7,17
 ecall
    142c:	00000073          	ecall
 ret
    1430:	8082                	ret

0000000000001432 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    1432:	48c9                	li	a7,18
 ecall
    1434:	00000073          	ecall
 ret
    1438:	8082                	ret

000000000000143a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    143a:	48a1                	li	a7,8
 ecall
    143c:	00000073          	ecall
 ret
    1440:	8082                	ret

0000000000001442 <link>:
.global link
link:
 li a7, SYS_link
    1442:	48cd                	li	a7,19
 ecall
    1444:	00000073          	ecall
 ret
    1448:	8082                	ret

000000000000144a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    144a:	48d1                	li	a7,20
 ecall
    144c:	00000073          	ecall
 ret
    1450:	8082                	ret

0000000000001452 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    1452:	48a5                	li	a7,9
 ecall
    1454:	00000073          	ecall
 ret
    1458:	8082                	ret

000000000000145a <dup>:
.global dup
dup:
 li a7, SYS_dup
    145a:	48a9                	li	a7,10
 ecall
    145c:	00000073          	ecall
 ret
    1460:	8082                	ret

0000000000001462 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    1462:	48ad                	li	a7,11
 ecall
    1464:	00000073          	ecall
 ret
    1468:	8082                	ret

000000000000146a <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    146a:	48b1                	li	a7,12
 ecall
    146c:	00000073          	ecall
 ret
    1470:	8082                	ret

0000000000001472 <pause>:
.global pause
pause:
 li a7, SYS_pause
    1472:	48b5                	li	a7,13
 ecall
    1474:	00000073          	ecall
 ret
    1478:	8082                	ret

000000000000147a <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    147a:	48b9                	li	a7,14
 ecall
    147c:	00000073          	ecall
 ret
    1480:	8082                	ret

0000000000001482 <pmuread>:
.global pmuread
pmuread:
 li a7, SYS_pmuread
    1482:	48d9                	li	a7,22
 ecall
    1484:	00000073          	ecall
 ret
    1488:	8082                	ret

000000000000148a <logset>:
.global logset
logset:
 li a7, SYS_logset
    148a:	48dd                	li	a7,23
 ecall
    148c:	00000073          	ecall
 ret
    1490:	8082                	ret

0000000000001492 <logr>:
.global logr
logr:
 li a7, SYS_logr
    1492:	48e1                	li	a7,24
 ecall
    1494:	00000073          	ecall
 ret
    1498:	8082                	ret

000000000000149a <yield>:
.global yield
yield:
 li a7, SYS_yield
    149a:	48e5                	li	a7,25
 ecall
    149c:	00000073          	ecall
 ret
    14a0:	8082                	ret

00000000000014a2 <lock_init>:
.global lock_init
lock_init:
 li a7, SYS_lock_init
    14a2:	48e9                	li	a7,26
 ecall
    14a4:	00000073          	ecall
 ret
    14a8:	8082                	ret

00000000000014aa <lock_acquire>:
.global lock_acquire
lock_acquire:
 li a7, SYS_lock_acquire
    14aa:	48ed                	li	a7,27
 ecall
    14ac:	00000073          	ecall
 ret
    14b0:	8082                	ret

00000000000014b2 <lock_release>:
.global lock_release
lock_release:
 li a7, SYS_lock_release
    14b2:	48f1                	li	a7,28
 ecall
    14b4:	00000073          	ecall
 ret
    14b8:	8082                	ret

00000000000014ba <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    14ba:	1101                	addi	sp,sp,-32
    14bc:	ec06                	sd	ra,24(sp)
    14be:	e822                	sd	s0,16(sp)
    14c0:	1000                	addi	s0,sp,32
    14c2:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    14c6:	4605                	li	a2,1
    14c8:	fef40593          	addi	a1,s0,-17
    14cc:	f37ff0ef          	jal	1402 <write>
}
    14d0:	60e2                	ld	ra,24(sp)
    14d2:	6442                	ld	s0,16(sp)
    14d4:	6105                	addi	sp,sp,32
    14d6:	8082                	ret

00000000000014d8 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    14d8:	715d                	addi	sp,sp,-80
    14da:	e486                	sd	ra,72(sp)
    14dc:	e0a2                	sd	s0,64(sp)
    14de:	f84a                	sd	s2,48(sp)
    14e0:	f44e                	sd	s3,40(sp)
    14e2:	0880                	addi	s0,sp,80
    14e4:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
    14e6:	c6d1                	beqz	a3,1572 <printint+0x9a>
    14e8:	0805d563          	bgez	a1,1572 <printint+0x9a>
    neg = 1;
    x = -xx;
    14ec:	40b005b3          	neg	a1,a1
    neg = 1;
    14f0:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    14f2:	fb840993          	addi	s3,s0,-72
  neg = 0;
    14f6:	86ce                	mv	a3,s3
  i = 0;
    14f8:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
    14fa:	00001817          	auipc	a6,0x1
    14fe:	b4e80813          	addi	a6,a6,-1202 # 2048 <digits>
    1502:	88ba                	mv	a7,a4
    1504:	0017051b          	addiw	a0,a4,1
    1508:	872a                	mv	a4,a0
    150a:	02c5f7b3          	remu	a5,a1,a2
    150e:	97c2                	add	a5,a5,a6
    1510:	0007c783          	lbu	a5,0(a5)
    1514:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
    1518:	87ae                	mv	a5,a1
    151a:	02c5d5b3          	divu	a1,a1,a2
    151e:	0685                	addi	a3,a3,1
    1520:	fec7f1e3          	bgeu	a5,a2,1502 <printint+0x2a>
  if(neg)
    1524:	00030c63          	beqz	t1,153c <printint+0x64>
    buf[i++] = '-';
    1528:	fd050793          	addi	a5,a0,-48
    152c:	00878533          	add	a0,a5,s0
    1530:	02d00793          	li	a5,45
    1534:	fef50423          	sb	a5,-24(a0)
    1538:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
    153c:	02e05563          	blez	a4,1566 <printint+0x8e>
    1540:	fc26                	sd	s1,56(sp)
    1542:	377d                	addiw	a4,a4,-1
    1544:	00e984b3          	add	s1,s3,a4
    1548:	19fd                	addi	s3,s3,-1
    154a:	99ba                	add	s3,s3,a4
    154c:	1702                	slli	a4,a4,0x20
    154e:	9301                	srli	a4,a4,0x20
    1550:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    1554:	0004c583          	lbu	a1,0(s1)
    1558:	854a                	mv	a0,s2
    155a:	f61ff0ef          	jal	14ba <putc>
  while(--i >= 0)
    155e:	14fd                	addi	s1,s1,-1
    1560:	ff349ae3          	bne	s1,s3,1554 <printint+0x7c>
    1564:	74e2                	ld	s1,56(sp)
}
    1566:	60a6                	ld	ra,72(sp)
    1568:	6406                	ld	s0,64(sp)
    156a:	7942                	ld	s2,48(sp)
    156c:	79a2                	ld	s3,40(sp)
    156e:	6161                	addi	sp,sp,80
    1570:	8082                	ret
  neg = 0;
    1572:	4301                	li	t1,0
    1574:	bfbd                	j	14f2 <printint+0x1a>

0000000000001576 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1576:	711d                	addi	sp,sp,-96
    1578:	ec86                	sd	ra,88(sp)
    157a:	e8a2                	sd	s0,80(sp)
    157c:	e4a6                	sd	s1,72(sp)
    157e:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
    1580:	0005c483          	lbu	s1,0(a1)
    1584:	22048363          	beqz	s1,17aa <vprintf+0x234>
    1588:	e0ca                	sd	s2,64(sp)
    158a:	fc4e                	sd	s3,56(sp)
    158c:	f852                	sd	s4,48(sp)
    158e:	f456                	sd	s5,40(sp)
    1590:	f05a                	sd	s6,32(sp)
    1592:	ec5e                	sd	s7,24(sp)
    1594:	e862                	sd	s8,16(sp)
    1596:	8b2a                	mv	s6,a0
    1598:	8a2e                	mv	s4,a1
    159a:	8bb2                	mv	s7,a2
  state = 0;
    159c:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
    159e:	4901                	li	s2,0
    15a0:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
    15a2:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
    15a6:	06400c13          	li	s8,100
    15aa:	a00d                	j	15cc <vprintf+0x56>
        putc(fd, c0);
    15ac:	85a6                	mv	a1,s1
    15ae:	855a                	mv	a0,s6
    15b0:	f0bff0ef          	jal	14ba <putc>
    15b4:	a019                	j	15ba <vprintf+0x44>
    } else if(state == '%'){
    15b6:	03598363          	beq	s3,s5,15dc <vprintf+0x66>
  for(i = 0; fmt[i]; i++){
    15ba:	0019079b          	addiw	a5,s2,1
    15be:	893e                	mv	s2,a5
    15c0:	873e                	mv	a4,a5
    15c2:	97d2                	add	a5,a5,s4
    15c4:	0007c483          	lbu	s1,0(a5)
    15c8:	1c048a63          	beqz	s1,179c <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    15cc:	0004879b          	sext.w	a5,s1
    if(state == 0){
    15d0:	fe0993e3          	bnez	s3,15b6 <vprintf+0x40>
      if(c0 == '%'){
    15d4:	fd579ce3          	bne	a5,s5,15ac <vprintf+0x36>
        state = '%';
    15d8:	89be                	mv	s3,a5
    15da:	b7c5                	j	15ba <vprintf+0x44>
      if(c0) c1 = fmt[i+1] & 0xff;
    15dc:	00ea06b3          	add	a3,s4,a4
    15e0:	0016c603          	lbu	a2,1(a3)
      if(c1) c2 = fmt[i+2] & 0xff;
    15e4:	1c060863          	beqz	a2,17b4 <vprintf+0x23e>
      if(c0 == 'd'){
    15e8:	03878763          	beq	a5,s8,1616 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
    15ec:	f9478693          	addi	a3,a5,-108
    15f0:	0016b693          	seqz	a3,a3
    15f4:	f9c60593          	addi	a1,a2,-100
    15f8:	e99d                	bnez	a1,162e <vprintf+0xb8>
    15fa:	ca95                	beqz	a3,162e <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    15fc:	008b8493          	addi	s1,s7,8
    1600:	4685                	li	a3,1
    1602:	4629                	li	a2,10
    1604:	000bb583          	ld	a1,0(s7)
    1608:	855a                	mv	a0,s6
    160a:	ecfff0ef          	jal	14d8 <printint>
        i += 1;
    160e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1610:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1612:	4981                	li	s3,0
    1614:	b75d                	j	15ba <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1616:	008b8493          	addi	s1,s7,8
    161a:	4685                	li	a3,1
    161c:	4629                	li	a2,10
    161e:	000ba583          	lw	a1,0(s7)
    1622:	855a                	mv	a0,s6
    1624:	eb5ff0ef          	jal	14d8 <printint>
    1628:	8ba6                	mv	s7,s1
      state = 0;
    162a:	4981                	li	s3,0
    162c:	b779                	j	15ba <vprintf+0x44>
      if(c1) c2 = fmt[i+2] & 0xff;
    162e:	9752                	add	a4,a4,s4
    1630:	00274583          	lbu	a1,2(a4)
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    1634:	f9460713          	addi	a4,a2,-108
    1638:	00173713          	seqz	a4,a4
    163c:	8f75                	and	a4,a4,a3
    163e:	f9c58513          	addi	a0,a1,-100
    1642:	18051363          	bnez	a0,17c8 <vprintf+0x252>
    1646:	18070163          	beqz	a4,17c8 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    164a:	008b8493          	addi	s1,s7,8
    164e:	4685                	li	a3,1
    1650:	4629                	li	a2,10
    1652:	000bb583          	ld	a1,0(s7)
    1656:	855a                	mv	a0,s6
    1658:	e81ff0ef          	jal	14d8 <printint>
        i += 2;
    165c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    165e:	8ba6                	mv	s7,s1
      state = 0;
    1660:	4981                	li	s3,0
        i += 2;
    1662:	bfa1                	j	15ba <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1664:	008b8493          	addi	s1,s7,8
    1668:	4681                	li	a3,0
    166a:	4629                	li	a2,10
    166c:	000be583          	lwu	a1,0(s7)
    1670:	855a                	mv	a0,s6
    1672:	e67ff0ef          	jal	14d8 <printint>
    1676:	8ba6                	mv	s7,s1
      state = 0;
    1678:	4981                	li	s3,0
    167a:	b781                	j	15ba <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    167c:	008b8493          	addi	s1,s7,8
    1680:	4681                	li	a3,0
    1682:	4629                	li	a2,10
    1684:	000bb583          	ld	a1,0(s7)
    1688:	855a                	mv	a0,s6
    168a:	e4fff0ef          	jal	14d8 <printint>
        i += 1;
    168e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1690:	8ba6                	mv	s7,s1
      state = 0;
    1692:	4981                	li	s3,0
    1694:	b71d                	j	15ba <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1696:	008b8493          	addi	s1,s7,8
    169a:	4681                	li	a3,0
    169c:	4629                	li	a2,10
    169e:	000bb583          	ld	a1,0(s7)
    16a2:	855a                	mv	a0,s6
    16a4:	e35ff0ef          	jal	14d8 <printint>
        i += 2;
    16a8:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    16aa:	8ba6                	mv	s7,s1
      state = 0;
    16ac:	4981                	li	s3,0
        i += 2;
    16ae:	b731                	j	15ba <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    16b0:	008b8493          	addi	s1,s7,8
    16b4:	4681                	li	a3,0
    16b6:	4641                	li	a2,16
    16b8:	000be583          	lwu	a1,0(s7)
    16bc:	855a                	mv	a0,s6
    16be:	e1bff0ef          	jal	14d8 <printint>
    16c2:	8ba6                	mv	s7,s1
      state = 0;
    16c4:	4981                	li	s3,0
    16c6:	bdd5                	j	15ba <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    16c8:	008b8493          	addi	s1,s7,8
    16cc:	4681                	li	a3,0
    16ce:	4641                	li	a2,16
    16d0:	000bb583          	ld	a1,0(s7)
    16d4:	855a                	mv	a0,s6
    16d6:	e03ff0ef          	jal	14d8 <printint>
        i += 1;
    16da:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    16dc:	8ba6                	mv	s7,s1
      state = 0;
    16de:	4981                	li	s3,0
    16e0:	bde9                	j	15ba <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    16e2:	008b8493          	addi	s1,s7,8
    16e6:	4681                	li	a3,0
    16e8:	4641                	li	a2,16
    16ea:	000bb583          	ld	a1,0(s7)
    16ee:	855a                	mv	a0,s6
    16f0:	de9ff0ef          	jal	14d8 <printint>
        i += 2;
    16f4:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    16f6:	8ba6                	mv	s7,s1
      state = 0;
    16f8:	4981                	li	s3,0
        i += 2;
    16fa:	b5c1                	j	15ba <vprintf+0x44>
    16fc:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    16fe:	008b8793          	addi	a5,s7,8
    1702:	8cbe                	mv	s9,a5
    1704:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1708:	03000593          	li	a1,48
    170c:	855a                	mv	a0,s6
    170e:	dadff0ef          	jal	14ba <putc>
  putc(fd, 'x');
    1712:	07800593          	li	a1,120
    1716:	855a                	mv	a0,s6
    1718:	da3ff0ef          	jal	14ba <putc>
    171c:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    171e:	00001b97          	auipc	s7,0x1
    1722:	92ab8b93          	addi	s7,s7,-1750 # 2048 <digits>
    1726:	03c9d793          	srli	a5,s3,0x3c
    172a:	97de                	add	a5,a5,s7
    172c:	0007c583          	lbu	a1,0(a5)
    1730:	855a                	mv	a0,s6
    1732:	d89ff0ef          	jal	14ba <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1736:	0992                	slli	s3,s3,0x4
    1738:	34fd                	addiw	s1,s1,-1
    173a:	f4f5                	bnez	s1,1726 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    173c:	8be6                	mv	s7,s9
      state = 0;
    173e:	4981                	li	s3,0
    1740:	6ca2                	ld	s9,8(sp)
    1742:	bda5                	j	15ba <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    1744:	008b8493          	addi	s1,s7,8
    1748:	000bc583          	lbu	a1,0(s7)
    174c:	855a                	mv	a0,s6
    174e:	d6dff0ef          	jal	14ba <putc>
    1752:	8ba6                	mv	s7,s1
      state = 0;
    1754:	4981                	li	s3,0
    1756:	b595                	j	15ba <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
    1758:	008b8993          	addi	s3,s7,8
    175c:	000bb483          	ld	s1,0(s7)
    1760:	cc91                	beqz	s1,177c <vprintf+0x206>
        for(; *s; s++)
    1762:	0004c583          	lbu	a1,0(s1)
    1766:	c985                	beqz	a1,1796 <vprintf+0x220>
          putc(fd, *s);
    1768:	855a                	mv	a0,s6
    176a:	d51ff0ef          	jal	14ba <putc>
        for(; *s; s++)
    176e:	0485                	addi	s1,s1,1
    1770:	0004c583          	lbu	a1,0(s1)
    1774:	f9f5                	bnez	a1,1768 <vprintf+0x1f2>
        if((s = va_arg(ap, char*)) == 0)
    1776:	8bce                	mv	s7,s3
      state = 0;
    1778:	4981                	li	s3,0
    177a:	b581                	j	15ba <vprintf+0x44>
          s = "(null)";
    177c:	00000497          	auipc	s1,0x0
    1780:	7dc48493          	addi	s1,s1,2012 # 1f58 <malloc+0x640>
        for(; *s; s++)
    1784:	02800593          	li	a1,40
    1788:	b7c5                	j	1768 <vprintf+0x1f2>
        putc(fd, '%');
    178a:	85be                	mv	a1,a5
    178c:	855a                	mv	a0,s6
    178e:	d2dff0ef          	jal	14ba <putc>
      state = 0;
    1792:	4981                	li	s3,0
    1794:	b51d                	j	15ba <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
    1796:	8bce                	mv	s7,s3
      state = 0;
    1798:	4981                	li	s3,0
    179a:	b505                	j	15ba <vprintf+0x44>
    179c:	6906                	ld	s2,64(sp)
    179e:	79e2                	ld	s3,56(sp)
    17a0:	7a42                	ld	s4,48(sp)
    17a2:	7aa2                	ld	s5,40(sp)
    17a4:	7b02                	ld	s6,32(sp)
    17a6:	6be2                	ld	s7,24(sp)
    17a8:	6c42                	ld	s8,16(sp)
    }
  }
}
    17aa:	60e6                	ld	ra,88(sp)
    17ac:	6446                	ld	s0,80(sp)
    17ae:	64a6                	ld	s1,72(sp)
    17b0:	6125                	addi	sp,sp,96
    17b2:	8082                	ret
      if(c0 == 'd'){
    17b4:	06400713          	li	a4,100
    17b8:	e4e78fe3          	beq	a5,a4,1616 <vprintf+0xa0>
      } else if(c0 == 'l' && c1 == 'd'){
    17bc:	f9478693          	addi	a3,a5,-108
    17c0:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    17c4:	85b2                	mv	a1,a2
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    17c6:	4701                	li	a4,0
      } else if(c0 == 'u'){
    17c8:	07500513          	li	a0,117
    17cc:	e8a78ce3          	beq	a5,a0,1664 <vprintf+0xee>
      } else if(c0 == 'l' && c1 == 'u'){
    17d0:	f8b60513          	addi	a0,a2,-117
    17d4:	e119                	bnez	a0,17da <vprintf+0x264>
    17d6:	ea0693e3          	bnez	a3,167c <vprintf+0x106>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    17da:	f8b58513          	addi	a0,a1,-117
    17de:	e119                	bnez	a0,17e4 <vprintf+0x26e>
    17e0:	ea071be3          	bnez	a4,1696 <vprintf+0x120>
      } else if(c0 == 'x'){
    17e4:	07800513          	li	a0,120
    17e8:	eca784e3          	beq	a5,a0,16b0 <vprintf+0x13a>
      } else if(c0 == 'l' && c1 == 'x'){
    17ec:	f8860613          	addi	a2,a2,-120
    17f0:	e219                	bnez	a2,17f6 <vprintf+0x280>
    17f2:	ec069be3          	bnez	a3,16c8 <vprintf+0x152>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    17f6:	f8858593          	addi	a1,a1,-120
    17fa:	e199                	bnez	a1,1800 <vprintf+0x28a>
    17fc:	ee0713e3          	bnez	a4,16e2 <vprintf+0x16c>
      } else if(c0 == 'p'){
    1800:	07000713          	li	a4,112
    1804:	eee78ce3          	beq	a5,a4,16fc <vprintf+0x186>
      } else if(c0 == 'c'){
    1808:	06300713          	li	a4,99
    180c:	f2e78ce3          	beq	a5,a4,1744 <vprintf+0x1ce>
      } else if(c0 == 's'){
    1810:	07300713          	li	a4,115
    1814:	f4e782e3          	beq	a5,a4,1758 <vprintf+0x1e2>
      } else if(c0 == '%'){
    1818:	02500713          	li	a4,37
    181c:	f6e787e3          	beq	a5,a4,178a <vprintf+0x214>
        putc(fd, '%');
    1820:	02500593          	li	a1,37
    1824:	855a                	mv	a0,s6
    1826:	c95ff0ef          	jal	14ba <putc>
        putc(fd, c0);
    182a:	85a6                	mv	a1,s1
    182c:	855a                	mv	a0,s6
    182e:	c8dff0ef          	jal	14ba <putc>
      state = 0;
    1832:	4981                	li	s3,0
    1834:	b359                	j	15ba <vprintf+0x44>

0000000000001836 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    1836:	715d                	addi	sp,sp,-80
    1838:	ec06                	sd	ra,24(sp)
    183a:	e822                	sd	s0,16(sp)
    183c:	1000                	addi	s0,sp,32
    183e:	e010                	sd	a2,0(s0)
    1840:	e414                	sd	a3,8(s0)
    1842:	e818                	sd	a4,16(s0)
    1844:	ec1c                	sd	a5,24(s0)
    1846:	03043023          	sd	a6,32(s0)
    184a:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    184e:	8622                	mv	a2,s0
    1850:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    1854:	d23ff0ef          	jal	1576 <vprintf>
}
    1858:	60e2                	ld	ra,24(sp)
    185a:	6442                	ld	s0,16(sp)
    185c:	6161                	addi	sp,sp,80
    185e:	8082                	ret

0000000000001860 <printf>:

void
printf(const char *fmt, ...)
{
    1860:	711d                	addi	sp,sp,-96
    1862:	ec06                	sd	ra,24(sp)
    1864:	e822                	sd	s0,16(sp)
    1866:	1000                	addi	s0,sp,32
    1868:	e40c                	sd	a1,8(s0)
    186a:	e810                	sd	a2,16(s0)
    186c:	ec14                	sd	a3,24(s0)
    186e:	f018                	sd	a4,32(s0)
    1870:	f41c                	sd	a5,40(s0)
    1872:	03043823          	sd	a6,48(s0)
    1876:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    187a:	00840613          	addi	a2,s0,8
    187e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1882:	85aa                	mv	a1,a0
    1884:	4505                	li	a0,1
    1886:	cf1ff0ef          	jal	1576 <vprintf>
}
    188a:	60e2                	ld	ra,24(sp)
    188c:	6442                	ld	s0,16(sp)
    188e:	6125                	addi	sp,sp,96
    1890:	8082                	ret

0000000000001892 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1892:	1141                	addi	sp,sp,-16
    1894:	e406                	sd	ra,8(sp)
    1896:	e022                	sd	s0,0(sp)
    1898:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
    189a:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    189e:	00001797          	auipc	a5,0x1
    18a2:	7727b783          	ld	a5,1906(a5) # 3010 <freep>
    18a6:	a039                	j	18b4 <free+0x22>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    18a8:	6398                	ld	a4,0(a5)
    18aa:	00e7e463          	bltu	a5,a4,18b2 <free+0x20>
    18ae:	00e6ea63          	bltu	a3,a4,18c2 <free+0x30>
{
    18b2:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    18b4:	fed7fae3          	bgeu	a5,a3,18a8 <free+0x16>
    18b8:	6398                	ld	a4,0(a5)
    18ba:	00e6e463          	bltu	a3,a4,18c2 <free+0x30>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    18be:	fee7eae3          	bltu	a5,a4,18b2 <free+0x20>
      break;
  if(bp + bp->s.size == p->s.ptr){
    18c2:	ff852583          	lw	a1,-8(a0)
    18c6:	6390                	ld	a2,0(a5)
    18c8:	02059813          	slli	a6,a1,0x20
    18cc:	01c85713          	srli	a4,a6,0x1c
    18d0:	9736                	add	a4,a4,a3
    18d2:	02e60563          	beq	a2,a4,18fc <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    18d6:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    18da:	4790                	lw	a2,8(a5)
    18dc:	02061593          	slli	a1,a2,0x20
    18e0:	01c5d713          	srli	a4,a1,0x1c
    18e4:	973e                	add	a4,a4,a5
    18e6:	02e68263          	beq	a3,a4,190a <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    18ea:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    18ec:	00001717          	auipc	a4,0x1
    18f0:	72f73223          	sd	a5,1828(a4) # 3010 <freep>
}
    18f4:	60a2                	ld	ra,8(sp)
    18f6:	6402                	ld	s0,0(sp)
    18f8:	0141                	addi	sp,sp,16
    18fa:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    18fc:	4618                	lw	a4,8(a2)
    18fe:	9f2d                	addw	a4,a4,a1
    1900:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1904:	6398                	ld	a4,0(a5)
    1906:	6310                	ld	a2,0(a4)
    1908:	b7f9                	j	18d6 <free+0x44>
    p->s.size += bp->s.size;
    190a:	ff852703          	lw	a4,-8(a0)
    190e:	9f31                	addw	a4,a4,a2
    1910:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1912:	ff053683          	ld	a3,-16(a0)
    1916:	bfd1                	j	18ea <free+0x58>

0000000000001918 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
    1918:	7139                	addi	sp,sp,-64
    191a:	fc06                	sd	ra,56(sp)
    191c:	f822                	sd	s0,48(sp)
    191e:	f04a                	sd	s2,32(sp)
    1920:	ec4e                	sd	s3,24(sp)
    1922:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    1924:	02051993          	slli	s3,a0,0x20
    1928:	0209d993          	srli	s3,s3,0x20
    192c:	09bd                	addi	s3,s3,15
    192e:	0049d993          	srli	s3,s3,0x4
    1932:	2985                	addiw	s3,s3,1
    1934:	894e                	mv	s2,s3
  if((prevp = freep) == 0){
    1936:	00001517          	auipc	a0,0x1
    193a:	6da53503          	ld	a0,1754(a0) # 3010 <freep>
    193e:	c905                	beqz	a0,196e <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    1940:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1942:	4798                	lw	a4,8(a5)
    1944:	09377663          	bgeu	a4,s3,19d0 <malloc+0xb8>
    1948:	f426                	sd	s1,40(sp)
    194a:	e852                	sd	s4,16(sp)
    194c:	e456                	sd	s5,8(sp)
    194e:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
    1950:	8a4e                	mv	s4,s3
    1952:	6705                	lui	a4,0x1
    1954:	00e9f363          	bgeu	s3,a4,195a <malloc+0x42>
    1958:	6a05                	lui	s4,0x1
    195a:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    195e:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    1962:	00001497          	auipc	s1,0x1
    1966:	6ae48493          	addi	s1,s1,1710 # 3010 <freep>
  if(p == SBRK_ERROR)
    196a:	5afd                	li	s5,-1
    196c:	a83d                	j	19aa <malloc+0x92>
    196e:	f426                	sd	s1,40(sp)
    1970:	e852                	sd	s4,16(sp)
    1972:	e456                	sd	s5,8(sp)
    1974:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    1976:	00001797          	auipc	a5,0x1
    197a:	6aa78793          	addi	a5,a5,1706 # 3020 <base>
    197e:	00001717          	auipc	a4,0x1
    1982:	68f73923          	sd	a5,1682(a4) # 3010 <freep>
    1986:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1988:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    198c:	b7d1                	j	1950 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    198e:	6398                	ld	a4,0(a5)
    1990:	e118                	sd	a4,0(a0)
    1992:	a899                	j	19e8 <malloc+0xd0>
  hp->s.size = nu;
    1994:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    1998:	0541                	addi	a0,a0,16
    199a:	ef9ff0ef          	jal	1892 <free>
  return freep;
    199e:	6088                	ld	a0,0(s1)
      if((p = morecore(nunits)) == 0)
    19a0:	c125                	beqz	a0,1a00 <malloc+0xe8>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    19a2:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    19a4:	4798                	lw	a4,8(a5)
    19a6:	03277163          	bgeu	a4,s2,19c8 <malloc+0xb0>
    if(p == freep)
    19aa:	6098                	ld	a4,0(s1)
    19ac:	853e                	mv	a0,a5
    19ae:	fef71ae3          	bne	a4,a5,19a2 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    19b2:	8552                	mv	a0,s4
    19b4:	9fbff0ef          	jal	13ae <sbrk>
  if(p == SBRK_ERROR)
    19b8:	fd551ee3          	bne	a0,s5,1994 <malloc+0x7c>
        return 0;
    19bc:	4501                	li	a0,0
    19be:	74a2                	ld	s1,40(sp)
    19c0:	6a42                	ld	s4,16(sp)
    19c2:	6aa2                	ld	s5,8(sp)
    19c4:	6b02                	ld	s6,0(sp)
    19c6:	a03d                	j	19f4 <malloc+0xdc>
    19c8:	74a2                	ld	s1,40(sp)
    19ca:	6a42                	ld	s4,16(sp)
    19cc:	6aa2                	ld	s5,8(sp)
    19ce:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
    19d0:	fae90fe3          	beq	s2,a4,198e <malloc+0x76>
        p->s.size -= nunits;
    19d4:	4137073b          	subw	a4,a4,s3
    19d8:	c798                	sw	a4,8(a5)
        p += p->s.size;
    19da:	02071693          	slli	a3,a4,0x20
    19de:	01c6d713          	srli	a4,a3,0x1c
    19e2:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    19e4:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    19e8:	00001717          	auipc	a4,0x1
    19ec:	62a73423          	sd	a0,1576(a4) # 3010 <freep>
      return (void*)(p + 1);
    19f0:	01078513          	addi	a0,a5,16
  }
}
    19f4:	70e2                	ld	ra,56(sp)
    19f6:	7442                	ld	s0,48(sp)
    19f8:	7902                	ld	s2,32(sp)
    19fa:	69e2                	ld	s3,24(sp)
    19fc:	6121                	addi	sp,sp,64
    19fe:	8082                	ret
    1a00:	74a2                	ld	s1,40(sp)
    1a02:	6a42                	ld	s4,16(sp)
    1a04:	6aa2                	ld	s5,8(sp)
    1a06:	6b02                	ld	s6,0(sp)
    1a08:	b7f5                	j	19f4 <malloc+0xdc>

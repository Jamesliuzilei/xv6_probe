#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "vm.h"
#include "event_table.h"

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  kexit(n);
  return 0;  // not reached
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return kfork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return kwait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
  argint(1, &t);
  addr = myproc()->sz;

  if(t == SBRK_EAGER || n < 0) {
    if(growproc(n) < 0) {
      return -1;
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
      return -1;
    if(addr + n > TRAPFRAME)
      return -1;
    myproc()->sz += n;
  }
  return addr;
}

uint64
sys_pause(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  if(n < 0)
    n = 0;
  acquire(&tickslock);
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kkill(pid);
}

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

// This system call allows a user process to read hardware
// performance cunters (PMU) or the real-time counter.
// The user passes an integer argument (counter_type_:
//   0 -> cycle counter (CPU cycles elapsed)
//   1 -> instret counter (instructions retired)
//   2 -> time counter (real-time clock from CPU)
// Returns the counter value as a 64-bit integer.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_pmuread(void)
{
    int counter_type;

    // Retrieve the first integer argument from user space
    argint(0, &counter_type);

    switch(counter_type) {
        case 0: return r_cycle();
        case 1: return r_instret();
        case 2: return r_time();
        default: return -1;
    }
}


// This system call enables or disables event logging in the kernel.
// The user passes a single integer argument:
//   0 -> disable logging
//   1 -> enable logging (and clear previous logs)
// Returns 0 on success.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_logset(void)
{
    int flag;
    argint(0, &flag);   // 0 = off, 1 = on

    if (flag) {
        // Enable logging and clear the table
        event_table_enabled = 1;
        event_table_clear();
    } else {
        // Disable logging
        event_table_enabled = 0;
    }

    return 0;
}

// This system call retrieves the logged events from the kernel
// and copies them to user space.
// The user provides pointers to arrays for each event type
// along with pointers to integers to receive the counts.
// Returns 0 on success, -1 on failure.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_logr(void)
{
    struct fork_event    *ufork;
    struct ctx_event     *uctx;
    struct syscall_event *usys;

    int *nf_ptr, *nc_ptr, *ns_ptr;

    // User-space pointers for arrays and counts
    argaddr(0, (uint64*)&ufork);   // fork array
    argaddr(1, (uint64*)&nf_ptr);  // pointer to fork count

    argaddr(2, (uint64*)&uctx);    // context switch array
    argaddr(3, (uint64*)&nc_ptr);  // pointer to context count

    argaddr(4, (uint64*)&usys);    // syscall array
    argaddr(5, (uint64*)&ns_ptr);  // pointer to syscall count

    int nf=0, nc=0, ns=0;

    acquire(&event_table.lock);

    nf = event_table.fork_count;
    nc = event_table.ctx_count;
    ns = event_table.syscall_count;


    // Copy fork events
    for(int i=0; i<nf; i++){
        if(copyout(myproc()->pagetable, (uint64)&ufork[i],
                   (char*)&event_table.fork_entries[i],
                   sizeof(struct fork_event)) < 0){
            release(&event_table.lock);
            return -1;
        }
    }

    // Copy context switch events
    for(int i=0; i<nc; i++){
        if(copyout(myproc()->pagetable, (uint64)&uctx[i],
                   (char*)&event_table.ctx_entries[i],
                   sizeof(struct ctx_event)) < 0){
            release(&event_table.lock);
            return -1;
        }
    }


    // Copy syscall events
    for(int i=0; i<ns; i++){
        if(copyout(myproc()->pagetable, (uint64)&usys[i],
                   (char*)&event_table.syscall_entries[i],
                   sizeof(struct syscall_event)) < 0){
            release(&event_table.lock);
            return -1;
        }
    }

    release(&event_table.lock);

    // Update user-space counters
    if(copyout(myproc()->pagetable, (uint64)nf_ptr, (char*)&nf, sizeof(int)) < 0) return -1;
    if(copyout(myproc()->pagetable, (uint64)nc_ptr, (char*)&nc, sizeof(int)) < 0) return -1;
    if(copyout(myproc()->pagetable, (uint64)ns_ptr, (char*)&ns, sizeof(int)) < 0) return -1;

    return 0;
}

// Yield the CPU to another process.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_yield(void)
{
    yield();  // kernel yield() already exists
    return 0;
}

#include "sleeplock.h"
struct sleeplock user_lock;
int user_lock_initialized = 0;

// Initialize the user-level lock.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_lock_init(void)
{
  if(user_lock_initialized)
    return 0;
  
  initsleeplock(&user_lock, "userlock");
  user_lock_initialized = 1;
  return 0;
}

// Acquire the user-level lock.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_lock_acquire(void)
{
  if(!user_lock_initialized)
    return -1;
  
  acquiresleep(&user_lock);
  return 0;
}

// Release the user-level lock.
// Modifications by Z. Liu and Y. Wang, 2025
uint64
sys_lock_release(void)
{
  if(!user_lock_initialized)
    return -1;
  
  releasesleep(&user_lock);
  return 0;
}

// Modifications by Z. Liu and Y. Wang, 2025

#include "types.h"
#include "riscv.h"
#include "spinlock.h"
#include "defs.h"
#include "event_table.h"

struct event_table event_table;
int event_table_enabled = 0;

void event_table_init(void) {
    initlock(&event_table.lock, "event_table_lock");
    event_table.fork_count = 0;
    event_table.ctx_count = 0;
    event_table.syscall_count = 0;
}

void event_table_clear(void) {
    acquire(&event_table.lock);
    event_table.fork_count = 0;
    event_table.ctx_count = 0;
    event_table.syscall_count = 0;
    release(&event_table.lock);
}

void log_fork(int parent_pid, char *parent_name, int child_pid, char *child_name, uint64 cycle) {
    if (!event_table_enabled) return;

    acquire(&event_table.lock);
    if (event_table.fork_count < MAX_EVENT_LOG) {
        struct fork_event *e = &event_table.fork_entries[event_table.fork_count++];
        e->parent_pid = parent_pid;
        e->child_pid = child_pid;
        e->cycle = cycle;
        safestrcpy(e->parent_name, parent_name, sizeof(e->parent_name));
        safestrcpy(e->child_name, child_name, sizeof(e->child_name));
    } else {
        // Optionally, could log that we dropped an event
        printf("Event table full, dropping fork event\n");
    }
    release(&event_table.lock);
}

void log_ctx(int cpu_pid, int to_pid, char *to_name, uint64 cycle) {
  if (!event_table_enabled) return;

  acquire(&event_table.lock);
  if (event_table.ctx_count < MAX_EVENT_LOG * 64) {
    struct ctx_event *e = &event_table.ctx_entries[event_table.ctx_count++];
    e->cpu_id = cpu_pid;
    e->to_pid   = to_pid;
    e->cycle = cycle;
    safestrcpy(e->to_name, to_name, sizeof(e->to_name));
  } else {
    // Optionally, could log that we dropped an event
    printf("Event table full, dropping ctx event\n");
  }
  release(&event_table.lock);
}

void log_syscall(int pid, char *proc_name, int sysnum, uint64 cycle) {
  if (!event_table_enabled) return;

  acquire(&event_table.lock);
  if (event_table.syscall_count < MAX_EVENT_LOG * 64) {
    struct syscall_event *e = &event_table.syscall_entries[event_table.syscall_count++];
    e->pid = pid;
    e->sysnum = sysnum;
    e->cycle = cycle;
    safestrcpy(e->proc_name, proc_name, sizeof(e->proc_name));
  } else {
    // Optionally, could log that we dropped an event
    printf("Event table full, dropping syscall event\n");
  }
  release(&event_table.lock);
}

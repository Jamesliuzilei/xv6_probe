// Modifications by Z. Liu and Y. Wang, 2025

#define MAX_EVENT_LOG 6400
#define NAME_LEN 16

struct fork_event {
    uint64 cycle;
    int parent_pid;
    char parent_name[NAME_LEN];
    int child_pid;
    char child_name[NAME_LEN];
};

struct ctx_event {
  int cpu_id;
  int to_pid;
  char to_name[NAME_LEN];
  uint64 cycle;
};

struct syscall_event {
    int pid;
    char proc_name[NAME_LEN];
    int sysnum;
    uint64 cycle;
};

struct event_table {
    struct spinlock lock;
    struct fork_event fork_entries[MAX_EVENT_LOG];
    struct ctx_event ctx_entries[MAX_EVENT_LOG * 64];
    struct syscall_event syscall_entries[MAX_EVENT_LOG * 64];
    int fork_count;
    int ctx_count;
    int syscall_count;
};

void event_table_init(void);
void event_table_clear(void);

void log_fork(int parent_pid, char *parent_name,
              int child_pid,  char *child_name,
              uint64 cycle);
void log_ctx(int cpu_pid, int to_pid, char *to_name, uint64 cycle);
void log_syscall(int pid, char *proc_name, int sysnum, uint64 cycle);

extern struct event_table event_table;
extern int event_table_enabled;

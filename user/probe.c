// Modifications by Z. Liu and Y. Wang, 2025


#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/spinlock.h"
#include "kernel/event_table.h"  // for MAX_EVENT_LOG and struct sizes

#define MAX_CMD_LEN 128
#define MAX_CMDS 16

static const char *syscall_names[] = {
    [1]  = "fork",
    [2]  = "exit",
    [3]  = "wait",
    [4]  = "pipe",
    [5]  = "read",
    [6]  = "kill",
    [7]  = "exec",
    [8]  = "fstat",
    [9]  = "chdir",
    [10] = "dup",
    [11] = "getpid",
    [12] = "sbrk",
    [13] = "pause",
    [14] = "uptime",
    [15] = "open",
    [16] = "write",
    [17] = "mknod",
    [18] = "unlink",
    [19] = "link",
    [20] = "mkdir",
    [21] = "close",
    [22] = "pmuread",
    [23] = "logset",
    [24] = "logr",
    [25] = "yield",
    [26] = "lock_init",
    [27] = "lock_acquire",
    [28] = "lock_release",
};

int flag_all = 0;
int flag_sys = 0;
int flag_ctx = 0;
int flag_fork = 0;

struct generic_event {
    uint64 cycle;
    int type;   // 0=fork, 1=exec, 2=ctx, 3=sys
    int index;  // index into ufork / uctx / usys
};

struct process_summary {
    char name[16];
    int pid;
    int fork_count;
    int ctx_count[3];
    int sys_count[29];
};

// Split a string by spaces in-place, returns number of tokens
int split_args(char *str, char *args[], int max_args) {
    int count = 0;
    char *p = str;
    while (*p && count < max_args) {
        while (*p == ' ') p++;        // skip spaces
        if (*p == 0) break;
        args[count++] = p;
        while (*p && *p != ' ') p++;  // find next space
        if (*p == ' ') *p++ = 0;      // terminate token
    }
    return count;
}

// convert unsigned long to string in decimal
void ultoa(uint64 val, char *buf) {
    char tmp[20];
    int i = 0;
    if (val == 0) {
        buf[0] = '0';
        buf[1] = 0;
        return;
    }
    while (val > 0) {
        tmp[i++] = '0' + (val % 10);
        val /= 10;
    }
    // reverse
    int j = 0;
    while (i > 0) buf[j++] = tmp[--i];
    buf[j] = 0;
}


int main(int argc, char *argv[]) {

    if (argc < 2) {
        printf("Usage: probe [-a] [-s] [-c] [-f] <commands>\n");
        exit(1);
    }

    // Parse flags
    int argi = 1;
    while (argi < argc && argv[argi][0] == '-') {
        char *p = argv[argi] + 1;
        while (*p) {
            switch (*p) {
            case 'a': flag_all = 1; break;
            case 's': flag_sys = 1; break;
            case 'c': flag_ctx = 1; break;
            case 'f': flag_fork = 1; break;
            default:
                printf("Unknown flag: -%c\n", *p);
                exit(1);
            }
            p++;
        }
        argi++;
    }

    // If -a is set, enable all individual flags
    if (flag_all) {
        flag_sys = flag_ctx = flag_fork = 1;
    }

    if (argi >= argc) {
        printf("No commands provided.\n");
        exit(1);
    }

    char *commands_str = argv[argi];
    char *cmds[MAX_CMDS];
    int cmd_count = 0;

    int start = 0;
    int len = 0;
    while (commands_str[len]) len++;

    // Split commands by ',' and replace '--' with spaces
    for (int i = 0; i <= len; i++) {
        if (commands_str[i] == ',' || commands_str[i] == '\0') {
            char *cmd = malloc(MAX_CMD_LEN);
            if (!cmd) {
                printf("malloc failed\n");
                exit(1);
            }

            int j = 0;
            int k = start;
            while (k < i && j < MAX_CMD_LEN - 1) {
                if (commands_str[k] == '-' && commands_str[k + 1] == '-') {
                    cmd[j++] = ' ';
                    k += 2;
                } else {
                    cmd[j++] = commands_str[k++];
                }
            }
            cmd[j] = 0;

            // Trim leading spaces
            int t = 0;
            while (cmd[t] == ' ') t++;
            if (t > 0) {
                int s = 0;
                while (cmd[t]) cmd[s++] = cmd[t++];
                cmd[s] = 0;
            }

            cmds[cmd_count++] = cmd;
            start = i + 1;
        }
    }

    logset(1); // Enable event logging

    // Read counters before running the targetted commands
    uint64 c0 = pmuread(0);  // cycles
    uint64 i0 = pmuread(1);  // instret

    // Execute each command
    for (int i = 0; i < cmd_count; i++) {
        int pid = fork();
        if (pid < 0) {
            printf("fork failed for command %d: %s\n", i, cmds[i]);
            exit(1);
        } else if (pid == 0) {
            // Child: split command into args
            char *args[MAX_CMDS];
            int arg_count = split_args(cmds[i], args, MAX_CMDS);
            args[arg_count] = 0; // Null-terminate

            exec(args[0], args);
            // If exec returns, error occurred
            printf("exec failed for command %d: %s\n", i, cmds[i]);
            exit(1);
        } else {
            wait(0); // Parent waits for child        
        }
    }

    // Read counters after running the targetted commands
    uint64 c1 = pmuread(0);  // cycles
    uint64 i1 = pmuread(1);  // instret

    logset(0); // Disable event logging

    // Free memory
    for (int i = 0; i < cmd_count; i++)
        free(cmds[i]);

    // Allocate user-space arrays on heap
    struct fork_event *ufork = malloc(MAX_EVENT_LOG * sizeof(struct fork_event));
    struct ctx_event *uctx = malloc(MAX_EVENT_LOG * 64 * sizeof(struct ctx_event));
    struct syscall_event *usys = malloc(MAX_EVENT_LOG * 64 * sizeof(struct syscall_event));

    int *nf_ptr = malloc(sizeof(int));
    int *nc_ptr = malloc(sizeof(int));
    int *ns_ptr = malloc(sizeof(int));

    if (!ufork || !uctx || !usys || !nf_ptr || !nc_ptr || !ns_ptr) {
        printf("Malloc failed!\n");
        exit(1);
    }

    *nf_ptr = *nc_ptr = *ns_ptr = 0;

    // Retrieve kernel events
    if (logr(ufork, nf_ptr, uctx, nc_ptr, usys, ns_ptr) != 0) {
        printf("Error retrieving logs\n");
        exit(1);
    }

    int total_events = 0;
    if (flag_fork) total_events += *nf_ptr;
    if (flag_ctx) total_events += *nc_ptr;
    if (flag_sys) total_events += *ns_ptr;

    struct generic_event *events = malloc(total_events * sizeof(struct generic_event));
    if (!events) {
        printf("Malloc failed for generic events!\n");
        exit(1);
    }

    int idx = 0;
    if (flag_fork) {
        for (int i = 0; i < *nf_ptr; i++) {
            events[idx].cycle = ufork[i].cycle;
            if (ufork[i].parent_pid == ufork[i].child_pid) {
                events[idx].type = 1; // exec
            } else {
                events[idx].type = 0; // fork
            }
            events[idx].index = i;
            idx++;
        }
    }

    if (flag_ctx) {
        for (int i = 0; i < *nc_ptr; i++) {
            events[idx].cycle = uctx[i].cycle;
            events[idx].type = 2; // ctx
            events[idx].index = i;
            idx++;
        }
    }

    if (flag_sys) {
        for (int i = 0; i < *ns_ptr; i++) {
            events[idx].cycle = usys[i].cycle;
            events[idx].type = 3; // sys
            events[idx].index = i;
            idx++;
        }
    }
    // Sort events by cycle
    for (int i = 0; i < total_events - 1; i++) {
        for (int j = 0; j < total_events - i - 1; j++) {
            if (events[j].cycle > events[j + 1].cycle) {
                struct generic_event temp = events[j];
                events[j] = events[j + 1];
                events[j + 1] = temp;
            }
        }
    }

    struct process_summary procs[64];
    int proc_count = 0;

    for (int i = 0; i < total_events; i++) {
        struct generic_event ev = events[i];
        int pid = -1;
        char *pname = "";
        if (ev.type == 0) { // fork or exec
            pid = ufork[ev.index].child_pid;
            pname = ufork[ev.index].child_name;
        } else if (ev.type == 1) { // exec
            continue; // already counted in fork
        }
        else if (ev.type == 2) { // ctx
            pid = uctx[ev.index].to_pid;
            pname = uctx[ev.index].to_name;
        } else if (ev.type == 3) { // sys
            pid = usys[ev.index].pid;
            pname = usys[ev.index].proc_name;
        }
        // Find or add process summary
        int found = 0;
        for (int j = 0; j < proc_count; j++) {
            if (procs[j].pid == pid && strcmp(procs[j].name, pname) == 0) {
                found = 1;
                // Update counts
                if (ev.type == 0) {
                    procs[j].fork_count++;
                } else if (ev.type == 2) {
                    if (uctx[ev.index].cpu_id == 0) {
                        procs[j].ctx_count[0]++;
                    } else if (uctx[ev.index].cpu_id == 1) {
                        procs[j].ctx_count[1]++;
                    } else {
                        procs[j].ctx_count[2]++;
                    }
                } else if (ev.type == 3) {
                    procs[j].sys_count[usys[ev.index].sysnum]++;  
                }
                break;
            }
        }
        if (!found && proc_count < 64) {
            procs[proc_count].pid = pid;
            strcpy(procs[proc_count].name, pname);
            procs[proc_count].fork_count = 0;
            for (int k = 0; k < 3; k++) procs[proc_count].ctx_count[k] = 0;
            for (int k = 0; k < 26; k++) procs[proc_count].sys_count[k] = 0;
            // Update counts
            if (ev.type == 0) {
                procs[proc_count].fork_count = 1;
            } else if (ev.type == 2) {
                if (uctx[ev.index].cpu_id == 0) {
                    procs[proc_count].ctx_count[0] = 1;
                } else if (uctx[ev.index].cpu_id == 1) {
                    procs[proc_count].ctx_count[1] = 1;
                } else {
                    procs[proc_count].ctx_count[2] = 1;
                }
            } else if (ev.type == 3) {
                procs[proc_count].sys_count[usys[ev.index].sysnum] = 1;  
            }
            proc_count++;
        }
    }

    // sort procs by pid
    for (int i = 0; i < proc_count - 1; i++) {
        for (int j = 0; j < proc_count - i - 1; j++) {
            if (procs[j].pid > procs[j + 1].pid) {
                struct process_summary temp = procs[j];
                procs[j] = procs[j + 1];
                procs[j + 1] = temp;
            }
        }
    }

    printf("\n====Trace Report====\n");

    if (flag_ctx || flag_fork || flag_sys) {
        printf("\n*Process Summary*\n");
        for (int i = 0; i < proc_count; i++) {
            printf("PID %d -- %s\n", procs[i].pid, procs[i].name);
        }
    }

    if (flag_fork) {
        printf("\n*Fork Events*\n");
        for (int i = 0; i < proc_count; i++) {
            if (procs[i].fork_count > 0) {
                printf("PID %d -- %s: %d forks\n", procs[i].pid, procs[i].name, procs[i].fork_count);
            }
        }
    }

    if (flag_sys) {
        printf("\n*Syscall Summary*\n");
        for (int i = 0; i < proc_count; i++) {
            printf("PID %d -- %s:\n", procs[i].pid, procs[i].name);
            for (int j = 1; j < 29; j++) {
                if (procs[i].sys_count[j] > 0) {
                    printf("    %s: %d\n", syscall_names[j] ? syscall_names[j] : "unknown", procs[i].sys_count[j]);
                }
            }
        }
    }

    if (flag_ctx) {
        printf("\n*Context Switch Summary*\n");
        for (int i = 0; i < proc_count; i++) {
            printf("PID %d -- %s:\n", procs[i].pid, procs[i].name);
            if (procs[i].ctx_count[0] > 0) {
                printf("    CPU 0 switches: %d\n", procs[i].ctx_count[0]);
            }
            if (procs[i].ctx_count[1] > 0) {
                printf("    CPU 1 switches: %d\n", procs[i].ctx_count[1]);
            }
            if (procs[i].ctx_count[2] > 0) {
                printf("    CPU 2 switches: %d\n", procs[i].ctx_count[2]);
            }
        }
    }

    // Print PMU results
    printf("\n*PMU Summary*\n");
    printf("Total Cycles: %lu\n", c1 - c0);
    printf("Total Instructions Retired: %lu\n", i1 - i0);
    uint64 cycles = c1 - c0;
    uint64 instrs = i1 - i0;

    if (instrs > 0) {
    uint64 cpi_times_100 = (cycles * 100) / instrs;  // CPI * 100
    uint64 integer_part = cpi_times_100 / 100;
    uint64 fractional_part = cpi_times_100 % 100;

    printf("CPI: %lu.", integer_part);
    if (fractional_part < 10) {
        printf("0");
    }
    printf("%lu\n", fractional_part);
    } else {
        printf("CPI: N/A (no instructions retired)\n");
    }


    int fd = open("probe.out", 0x001 | 0x200 | 0x400);  // O_WRONLY | O_CREATE | O_TRUNC
    if (fd < 0) {
        printf("Failed to open probe.out\n");
        exit(1);
    }

    // Print events in order
    if (flag_ctx || flag_fork || flag_sys) {
        printf("\nLogged events in order:\n");
        fprintf(fd, "Logged events in order:\n");
    } else {
        printf("\nNo event logging flags set, no events to display.\n");
    }

    uint64 start_cycle = 0;
    struct generic_event start_event = events[0];
    start_cycle = start_event.cycle;

    char ts[20];   // timestamp string

    for (int i = 0; i < total_events; i++) {
        struct generic_event ev = events[i];

        // Skip fork events if -f not set
        if (ev.type == 3 && usys[ev.index].sysnum == 1 && flag_fork == 1) { continue; }
        if (ev.type == 3 && usys[ev.index].sysnum == 7 && flag_fork == 1) { continue; }

        uint64 t = 0;
        t = ev.cycle - start_cycle;
        ultoa(t, ts);

        // print with brackets manually
        int pad = 8 - strlen(ts);  // desired width
        if (i < 25) {
            printf("[");
            for (int k = 0; k < pad; k++) printf(" ");
            printf("%s] ", ts);
        }

        // Print "..." after 25 events
        if (i == 25) {
            printf("\nWriting output to <probe.out>... please wait.\n");
        }

        fprintf(fd, "[");
        for (int k = 0; k < pad; k++) fprintf(fd, " ");
        fprintf(fd, "%s] ", ts);

        if (ev.type == 0) { // fork
            int idx = ev.index;
            if (i < 25) {
                printf("fork: %s (pid %d) -> %s (pid %d)\n",
                ufork[idx].parent_name, ufork[idx].parent_pid,
                ufork[idx].child_name, ufork[idx].child_pid);
            }
            fprintf(fd, "fork: %s (pid %d) -> %s (pid %d)\n",
                ufork[idx].parent_name, ufork[idx].parent_pid,
                ufork[idx].child_name, ufork[idx].child_pid);
        } else if (ev.type == 1) { // exec
            int idx = ev.index;
            if (i < 25) {
                printf("exec: %s (pid %d) -> %s\n",
                ufork[idx].parent_name, ufork[idx].child_pid, ufork[idx].child_name);
            }
            fprintf(fd, "exec: %s (pid %d) -> %s\n",
                ufork[idx].parent_name, ufork[idx].child_pid, ufork[idx].child_name);
        } else if (ev.type == 2) { // ctx
            int idx = ev.index;
            if (i < 25) {
            printf("ctx switch: CPU %d -> %s (pid %d)\n",
                uctx[idx].cpu_id,
                uctx[idx].to_name, uctx[idx].to_pid);
            }
            fprintf(fd, "ctx switch: CPU %d -> %s (pid %d)\n",
                uctx[idx].cpu_id,
                uctx[idx].to_name, uctx[idx].to_pid);
        } else if (ev.type == 3) { // sys
            int idx = ev.index;
            if (i < 25) {
            printf("%s: %s (pid %d)\n",
                syscall_names[usys[idx].sysnum] ? syscall_names[usys[idx].sysnum] : "unknown",
                usys[idx].proc_name,
                usys[idx].pid);
            } 
            fprintf(fd, "%s: %s (pid %d)\n",
                syscall_names[usys[idx].sysnum] ? syscall_names[usys[idx].sysnum] : "unknown",
                usys[idx].proc_name,
                usys[idx].pid);  
        }
    }

    if (total_events > 25) {
        printf("See the log file <probe.out> for more details.\n");
    }

    // Free memory
    free(ufork);
    free(uctx);
    free(usys);
    free(nf_ptr);
    free(nc_ptr);
    free(ns_ptr);
    free(events);

    close(fd);

    exit(0);
}

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>     // fork(), execvp(), _exit(), getpid(), getppid()
#include <sys/types.h>  // pid_t
#include <sys/wait.h>   // wait(), WIFEXITED(), WEXITSTATUS(), WIFSIGNALED()

int main(void) {
    printf("[Parent] Starting main process (PID: %d)\n", getpid());

    // 1. CREATE PROCESS: fork() duplicates the calling process
    pid_t pid = fork();

    if (pid < 0) {
        // fork() failed
        perror("fork failed");
        exit(EXIT_FAILURE);
    }

    if (pid == 0) {
        // --- CHILD PROCESS BLOCK ---
        printf("[Child]  Created successfully (PID: %d, Parent PID: %d)\n",
               getpid(), getppid());

        // 2. EXEC: Replace child process image with a new program ("ls -l")
        char *args[] = {"ls", "-l", NULL};
        printf("[Child]  Calling execvp() to run '%s'...\n", args[0]);

        execvp(args[0], args);

        // execvp() only returns if an error occurred
        perror("execvp failed");

        // 3. TERMINATE PROCESS: Use _exit() in child after fork() if exec fails
        _exit(EXIT_FAILURE);
    } else {
        // --- PARENT PROCESS BLOCK ---
        int status = 0;
        printf("[Parent] Waiting for child (PID: %d) to finish...\n", pid);

        // 4. WAIT: Suspend parent until a child changes state (terminates)
        pid_t finished_pid = wait(&status);

        if (finished_pid < 0) {
            perror("wait failed");
            exit(EXIT_FAILURE);
        }

        printf("[Parent] Child (PID: %d) finished.\n", finished_pid);

        if (WIFEXITED(status)) {
            printf("[Parent] Child exited normally with status: %d\n",
                   WEXITSTATUS(status));
        } else if (WIFSIGNALED(status)) {
            printf("[Parent] Child terminated by signal: %d\n",
                   WTERMSIG(status));
        }

        // Normal termination of the parent process (flushes I/O buffers & runs exit handlers)
        printf("[Parent] Terminating parent process normally.\n");
        return EXIT_SUCCESS; // Equivalent to exit(0)
    }
}

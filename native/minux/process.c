/* Copyright 2026 Nils Kopal. Apache-2.0. MinUX process and pipe bridge. */
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

int mlc_is_executable(const char *path) {
  struct stat info;
  return stat(path, &info) == 0 && S_ISREG(info.st_mode) && access(path, X_OK) == 0;
}

static void release(int fd) {
  if (fd >= 0)
    close(fd);
}

/* Keep all temporary descriptors out of the range overwritten by dup2,
 * including when the parent started with a closed standard stream. */
static int make_pipe(int pair[2]) {
  int fds[2];
  if (pipe(fds) < 0)
    return -1;
  for (int i = 0; i < 2; ++i) {
    if (fds[i] < 3) {
      int moved = fcntl(fds[i], F_DUPFD_CLOEXEC, 3);
      if (moved < 0)
        goto failed;
      close(fds[i]);
      fds[i] = moved;
    } else if (fcntl(fds[i], F_SETFD, FD_CLOEXEC) < 0)
      goto failed;
  }
  pair[0] = fds[0];
  pair[1] = fds[1];
  return 0;
failed:
  close(fds[0]);
  close(fds[1]);
  return -1;
}

/* mode 0: direct child, EOF on stdin and two pipes. Shell capture inherits
 * stdin and either merges stderr into stdout (1) or inherits stderr (2).
 * No managed code or runtime locks may be entered in the forked child. */
int mlc_spawn(char *const argv[], const char *directory, int mode, int pipes[2]) {
  int out[2] = {-1, -1}, err[2] = {-1, -1}, started[2] = {-1, -1};
  if (make_pipe(out) || (!mode && make_pipe(err)) || make_pipe(started))
    goto failed;
  pid_t pid = fork();
  if (pid < 0)
    goto failed;
  if (!pid) {
    close(started[0]);
    if (!mode) {
      int input = open("/dev/null", O_RDONLY);
      if (input < 0 || (input != 0 && dup2(input, 0) < 0))
        goto child_failed;
      if (input != 0)
        close(input);
    }
    if (dup2(out[1], 1) < 0 ||
        (mode != 2 && dup2(mode ? out[1] : err[1], 2) < 0) ||
        (*directory && chdir(directory) < 0))
      goto child_failed;
    execvp(argv[0], argv);
  child_failed:
    write(started[1], "!", 1);
    _exit(127);
  }

  close(started[1]);
  close(out[1]);
  release(err[1]);
  /* Successful exec closes the status pipe. A real program exiting 127
   * must remain distinguishable from failure to exec that program. */
  char failure;
  ssize_t n = read(started[0], &failure, 1);
  close(started[0]);
  if (n != 0) {
    if (n < 0)
      kill(pid, SIGKILL);
    int status;
    waitpid(pid, &status, 0);
    close(out[0]);
    release(err[0]);
    return -1;
  }
  pipes[0] = out[0];
  pipes[1] = err[0];
  return pid;
failed:
  release(out[0]);
  release(out[1]);
  release(err[0]);
  release(err[1]);
  release(started[0]);
  release(started[1]);
  return -1;
}

/* MinUX read() maps failed descriptor reads to EIO. Poll before a read
 * instead of relying on the Linux EAGAIN convention for empty pipes. */
int mlc_child_read(int fd, void *buffer, size_t count, int wait) {
  struct pollfd item = {fd, POLLIN, 0};
  int ready = poll(&item, 1, wait ? -1 : 0);
  if (ready == 0)
    return -2;
  if (ready < 0 || !(item.revents & (POLLIN | POLLHUP)))
    return -1;
  return (int)read(fd, buffer, count);
}

int mlc_child_status(int pid) {
  int status;
  int result = waitpid(pid, &status, WNOHANG);
  if (result == 0)
    return -2;
  return result == pid ? WEXITSTATUS(status) : -1;
}

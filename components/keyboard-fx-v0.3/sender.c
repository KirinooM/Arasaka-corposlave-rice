// One-way local IPC. Sends a category, NEVER a physical key or typed character.
#define _POSIX_C_SOURCE 200809L
#include <sys/socket.h>
#include <sys/un.h>
#include <sys/types.h>
#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char **argv) {
    if (argc != 2) return 0;
    const char *category = argv[1];
    if (strcmp(category, "letter") && strcmp(category, "space") &&
        strcmp(category, "enter") && strcmp(category, "backspace")) return 0;
    const char *runtime = getenv("XDG_RUNTIME_DIR");
    char fallback[80];
    if (!runtime || !*runtime) {
        snprintf(fallback, sizeof fallback, "/run/user/%ld", (long)getuid());
        runtime = fallback;
    }
    struct sockaddr_un addr = {0};
    addr.sun_family = AF_UNIX;
    if (snprintf(addr.sun_path, sizeof(addr.sun_path), "%s/arasaka-keyfx.sock", runtime)
        >= (int)sizeof(addr.sun_path)) return 0;
    int fd = socket(AF_UNIX, SOCK_DGRAM | SOCK_NONBLOCK | SOCK_CLOEXEC, 0);
    if (fd < 0) return 0;
    (void)sendto(fd, category, strlen(category), MSG_DONTWAIT,
                 (const struct sockaddr *)&addr, sizeof(addr));
    close(fd);
    return 0;
}

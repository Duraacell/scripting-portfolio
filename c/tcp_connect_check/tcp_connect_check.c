/*
 * ============================================================================
 * Program:      tcp_connect_check.c
 * Description:  Attempt a TCP connect to host:port with a configurable timeout.
 *               Reports whether the port is open, closed, or filtered.
 *
 * When to use:  Quick connectivity check during OSCP labs — verify that a
 *               target port is reachable before running heavier tools.
 *
 * Usage:
 *   ./tcp_connect_check -h 10.10.10.1 -p 80
 *   ./tcp_connect_check -h 10.10.10.1 -p 22 -t 5
 *   ./tcp_connect_check --host 10.10.10.1 --port 80 --timeout 3
 *
 * Example output:
 *   [+] 10.10.10.1:80 - OPEN (connected in 12ms)
 *   [-] 10.10.10.1:443 - CLOSED (connection refused)
 *   [!] 10.10.10.1:8080 - TIMEOUT (no response within 3s)
 *
 * Limitations:
 *   - IPv4 only.
 *   - Single host:port per invocation (no scanning).
 *   - Uses non-blocking connect() with select(); not a stealth technique.
 *
 * Ethics:
 *   For authorized lab/CTF use only. Do not run against systems you do not
 *   own or have explicit written permission to test.
 *
 * Build:
 *   make tcp_connect_check
 *   OR: gcc -Wall -Wextra -Werror -pedantic -std=c99 -o tcp_connect_check tcp_connect_check.c
 *
 * Author:       Portfolio Owner
 * Date:         2026-02-18
 * License:      MIT
 * ============================================================================
 */

#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <getopt.h>
#include <netinet/in.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <unistd.h>

#define DEFAULT_TIMEOUT 3
#define MAX_PORT 65535

static void usage(const char *progname) {
    fprintf(stderr,
        "Usage: %s -h <host> -p <port> [-t <timeout>]\n"
        "\n"
        "Attempt a TCP connect to verify port reachability.\n"
        "\n"
        "Options:\n"
        "  -h, --host <ip>       Target IPv4 address (required)\n"
        "  -p, --port <port>     Target port 1-%d (required)\n"
        "  -t, --timeout <sec>   Connection timeout in seconds (default: %d)\n"
        "      --help            Show this help message\n"
        "\n"
        "Examples:\n"
        "  %s -h 10.10.10.1 -p 80\n"
        "  %s -h 10.10.10.1 -p 22 -t 5\n",
        progname, MAX_PORT, DEFAULT_TIMEOUT, progname, progname);
}

static long elapsed_ms(struct timeval *start, struct timeval *end) {
    return (end->tv_sec - start->tv_sec) * 1000L +
           (end->tv_usec - start->tv_usec) / 1000L;
}

static int set_nonblocking(int fd) {
    int flags = fcntl(fd, F_GETFL, 0);
    if (flags == -1) return -1;
    return fcntl(fd, F_SETFL, flags | O_NONBLOCK);
}

int main(int argc, char *argv[]) {
    const char *host = NULL;
    int port = -1;
    int timeout_sec = DEFAULT_TIMEOUT;

    static struct option long_opts[] = {
        {"host",    required_argument, NULL, 'h'},
        {"port",    required_argument, NULL, 'p'},
        {"timeout", required_argument, NULL, 't'},
        {"help",    no_argument,       NULL,  0 },
        {NULL,      0,                 NULL,  0 }
    };

    int opt;
    while ((opt = getopt_long(argc, argv, "h:p:t:", long_opts, NULL)) != -1) {
        switch (opt) {
            case 'h':
                host = optarg;
                break;
            case 'p':
                port = atoi(optarg);
                break;
            case 't':
                timeout_sec = atoi(optarg);
                break;
            case 0:
                usage(argv[0]);
                return EXIT_SUCCESS;
            default:
                usage(argv[0]);
                return EXIT_FAILURE;
        }
    }

    if (!host || port < 1 || port > MAX_PORT) {
        fprintf(stderr, "Error: --host and --port (1-%d) are required.\n\n",
                MAX_PORT);
        usage(argv[0]);
        return EXIT_FAILURE;
    }

    if (timeout_sec < 1) {
        fprintf(stderr, "Error: timeout must be >= 1 second.\n");
        return EXIT_FAILURE;
    }

    struct sockaddr_in addr;
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_port = htons((uint16_t)port);

    if (inet_pton(AF_INET, host, &addr.sin_addr) != 1) {
        fprintf(stderr, "Error: Invalid IPv4 address: %s\n", host);
        return EXIT_FAILURE;
    }

    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0) {
        perror("socket");
        return EXIT_FAILURE;
    }

    if (set_nonblocking(sockfd) < 0) {
        perror("fcntl");
        close(sockfd);
        return EXIT_FAILURE;
    }

    struct timeval t_start, t_end;
    gettimeofday(&t_start, NULL);

    int ret = connect(sockfd, (struct sockaddr *)&addr, sizeof(addr));

    if (ret == 0) {
        gettimeofday(&t_end, NULL);
        printf("[+] %s:%d - OPEN (connected in %ldms)\n",
               host, port, elapsed_ms(&t_start, &t_end));
        close(sockfd);
        return EXIT_SUCCESS;
    }

    if (errno != EINPROGRESS) {
        gettimeofday(&t_end, NULL);
        printf("[-] %s:%d - CLOSED (%s)\n", host, port, strerror(errno));
        close(sockfd);
        return EXIT_FAILURE;
    }

    /* Connection in progress — wait with select() */
    fd_set wfds;
    FD_ZERO(&wfds);
    FD_SET(sockfd, &wfds);

    struct timeval tv;
    tv.tv_sec = timeout_sec;
    tv.tv_usec = 0;

    ret = select(sockfd + 1, NULL, &wfds, NULL, &tv);

    if (ret > 0) {
        int so_error = 0;
        socklen_t len = sizeof(so_error);
        getsockopt(sockfd, SOL_SOCKET, SO_ERROR, &so_error, &len);

        gettimeofday(&t_end, NULL);

        if (so_error == 0) {
            printf("[+] %s:%d - OPEN (connected in %ldms)\n",
                   host, port, elapsed_ms(&t_start, &t_end));
            close(sockfd);
            return EXIT_SUCCESS;
        } else {
            printf("[-] %s:%d - CLOSED (%s)\n",
                   host, port, strerror(so_error));
            close(sockfd);
            return EXIT_FAILURE;
        }
    } else if (ret == 0) {
        printf("[!] %s:%d - TIMEOUT (no response within %ds)\n",
               host, port, timeout_sec);
        close(sockfd);
        return EXIT_FAILURE;
    } else {
        perror("select");
        close(sockfd);
        return EXIT_FAILURE;
    }
}

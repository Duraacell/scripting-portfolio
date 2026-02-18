CC      := gcc
CFLAGS  := -Wall -Wextra -Werror -pedantic -std=c99
LDFLAGS :=
BINDIR  := bin

# Auto-detect: use clang on macOS if gcc isn't real GCC
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
    CC := clang
endif

# Add each program here as you build new tools.
PROGRAMS := tcp_connect_check

.PHONY: all clean

all: $(BINDIR) $(addprefix $(BINDIR)/,$(PROGRAMS))

$(BINDIR):
	mkdir -p $(BINDIR)

$(BINDIR)/tcp_connect_check: tcp_connect_check/tcp_connect_check.c
	$(CC) $(CFLAGS) -o $@ $< $(LDFLAGS)

clean:
	rm -rf $(BINDIR)

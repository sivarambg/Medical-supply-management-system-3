CC      = gcc
CFLAGS  = -Wall -Wextra -std=c99 -Iinclude -pthread
LDFLAGS = -pthread

SRC_DIR = src
OBJ_DIR = obj

# Modules shared by the console app AND the server
COMMON_SRCS = $(SRC_DIR)/utils.c $(SRC_DIR)/medicine.c $(SRC_DIR)/supplier.c \
              $(SRC_DIR)/customer.c $(SRC_DIR)/user.c $(SRC_DIR)/sales.c \
              $(SRC_DIR)/purchase.c $(SRC_DIR)/billing.c $(SRC_DIR)/report.c \
              $(SRC_DIR)/about.c $(SRC_DIR)/monitor.c
COMMON_OBJS = $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(COMMON_SRCS))

CONSOLE_OBJS = $(OBJ_DIR)/main.o $(OBJ_DIR)/menu.o $(COMMON_OBJS)
SERVER_OBJS  = $(OBJ_DIR)/server.o $(COMMON_OBJS)
CLIENT_OBJS  = $(OBJ_DIR)/client.o

all: medistore medistore_server medistore_client

# Target to rebuild everything with GCOV coverage profiling enabled
coverage: CFLAGS += --coverage -g -O0
coverage: LDFLAGS += --coverage
coverage: clean all

# Generates gcov text reports after running binaries/tests
coverage-report:
	gcov -b $(COMMON_SRCS) $(SRC_DIR)/main.c $(SRC_DIR)/server.c $(SRC_DIR)/client.c

# Run memory leak check on single-user app
valgrind: medistore
	valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes ./medistore

# Run thread error detector on multi-threaded server
helgrind: medistore_server
	valgrind --tool=helgrind ./medistore_server

# Run static analysis with MISRA C checks via cppcheck
misra:
	cppcheck --enable=all --addon=misra --suppress=missingIncludeSystem -Iinclude $(SRC_DIR)

medistore: $(CONSOLE_OBJS)
	$(CC) $(CONSOLE_OBJS) -o $@ $(LDFLAGS)

medistore_server: $(SERVER_OBJS)
	$(CC) $(SERVER_OBJS) -o $@ $(LDFLAGS)

medistore_client: $(CLIENT_OBJS)
	$(CC) $(CLIENT_OBJS) -o $@ $(LDFLAGS)

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | $(OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(OBJ_DIR):
	mkdir -p $(OBJ_DIR)

clean:
	rm -rf $(OBJ_DIR) medistore medistore_server medistore_client *.gcda *.gcno *.gcov coverage.info out

.PHONY: all clean valgrind helgrind misra coverage coverage-report

#include <sys/types.h>
#include <errno.h>
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <libutil.h>
#ifndef PARSER_UNSIGNED
#error select signed or unsigned consumer explicitly
#endif
#ifndef PARSER_GENERIC
#error select direct or generic API explicitly
#endif
int main(int argc, char **argv) {
    if (argc != 2) return 64;
    errno = 0;
#if PARSER_UNSIGNED
    uint64_t value = 123;
#if PARSER_GENERIC
    int result = expand_number(argv[1], &value);
#else
    int result = expand_unsigned(argv[1], &value);
#endif
    int error = errno;
    printf("%d %d %" PRIu64 "\n", result, error, value);
#else
    int64_t value = 123;
#if PARSER_GENERIC
    int result = expand_number(argv[1], &value);
#else
    int result = (expand_number)(argv[1], &value);
#endif
    int error = errno;
    printf("%d %d %" PRId64 "\n", result, error, value);
#endif
    return 0;
}

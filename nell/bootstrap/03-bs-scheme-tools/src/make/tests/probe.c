/* Наблюдаем аргументы и окружение дочернего процесса без участия shell. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char **argv)
{
    if (argc == 3 && !strcmp(argv[1], "env")) {
        const char *value = getenv(argv[2]);
        puts(value ? value : "unset");
    } else if (argc == 2 && !strcmp(argv[1], "fail")) {
        fputs("probe-failed\n", stderr);
        return 7;
    } else if (argc == 2 && !strcmp(argv[1], "build")) {
        FILE *out = fopen("result", "w");
        if (!out || fclose(out)) return 1;
        puts("built");
    } else if (argc > 1 && !strcmp(argv[1], "sources")) {
        char expected[32];
        for (int i = 2; i < argc; i++) {
            snprintf(expected, sizeof expected, "libbb/file%03d.c", i - 2);
            if (strcmp(argv[i], expected)) return 1;
        }
        printf("%d sources\n", argc - 2);
    } else {
        printf("%d", argc - 1);
        for (int i = 1; i < argc; i++)
            printf(" <%s>", argv[i]);
        putchar('\n');
    }
    return fflush(stdout) != 0;
}

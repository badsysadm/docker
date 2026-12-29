/* Извлекаем секции Config.in и applets.h до появления оболочки. */
#include <glob.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void generate(const char *src, const char *dst, const char *tag,
                     const char *pattern)
{
    char *line = NULL;
    size_t size = 0;
    FILE *in = fopen(src, "r"), *out = fopen(dst, "w");
    if (!in || !out) exit(1);
    while (getline(&line, &size, in) >= 0) {
        if (strcmp(line, "INSERT\n")) {
            fputs(line, out);
            continue;
        }
        glob_t files = {0};
        if (glob(pattern, 0, NULL, &files)) exit(1);
        if (!strcmp(tag, "//applet:") &&
            glob("*/*/*.c", GLOB_APPEND, NULL, &files)) exit(1);
        for (size_t i = 0; i < files.gl_pathc; i++) {
            FILE *f = fopen(files.gl_pathv[i], "r");
            if (!f) exit(1);
            while (getline(&line, &size, f) >= 0)
                if (!strncmp(line, tag, strlen(tag)))
                    fputs(line + strlen(tag), out);
            if (ferror(f) || fclose(f)) exit(1);
        }
        globfree(&files);
    }
    free(line);
    if (ferror(in) || fclose(in) || fclose(out)) exit(1);
}

int main(void)
{
    glob_t configs = {0};
    if (glob("*/Config.src", 0, NULL, &configs) ||
        glob("*/*/Config.src", GLOB_APPEND, NULL, &configs)) return 1;
    for (size_t i = 0; i < configs.gl_pathc; i++) {
        const char *src = configs.gl_pathv[i];
        char dst[256], pattern[256];
        int len = strrchr(src, '/') - src;
        if (len > 240) return 1;
        snprintf(dst, sizeof dst, "%.*s/Config.in", len, src);
        snprintf(pattern, sizeof pattern, "%.*s/*.c", len, src);
        generate(src, dst, "//config:", pattern);
    }
    globfree(&configs);
    generate("include/applets.src.h", "include/applets.h", "//applet:", "*/*.c");
    return 0;
}

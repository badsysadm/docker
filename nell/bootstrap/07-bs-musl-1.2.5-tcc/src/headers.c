/* Формирование bits/alltypes.h и bits/syscall.h до появления sed. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static FILE *open_file(const char *name, const char *mode)
{
    FILE *file = fopen(name, mode);
    if (!file) exit(1);
    return file;
}

static void types(FILE *out, const char *path)
{
    FILE *in = open_file(path, "r");
    char line[4096], name[256];
    while (fgets(line, sizeof line, in)) {
        char *body, *end;
        const char *kind;
        if (!strncmp(line, "TYPEDEF ", 8)) {
            kind = "typedef";
            body = line + 8;
            end = strrchr(body, ';');
            if (!end) exit(1);
            *end = 0;
            char *id = strrchr(body, ' ');
            if (!id || strlen(id + 1) >= sizeof name) exit(1);
            strcpy(name, id + 1);
            *end = ';';
        } else if (!strncmp(line, "STRUCT ", 7) || !strncmp(line, "UNION ", 6)) {
            kind = line[0] == 'S' ? "struct" : "union";
            body = line + strlen(kind) + 1;
            end = strchr(body, ' ');
            if (!end || end - body > 240) exit(1);
            *end = 0;
            sprintf(name, "%s_%s", kind, body);
            *end = ' ';
        } else {
            fputs(line, out);
            continue;
        }
        fprintf(out, "#if defined(__NEED_%s) && !defined(__DEFINED_%s)\n", name, name);
        fprintf(out, "%s %s#define __DEFINED_%s\n#endif\n\n", kind, body, name);
    }
    if (ferror(in) || fclose(in)) exit(1);
}

int main(void)
{
    char line[4096];
    FILE *out = open_file("obj/include/bits/alltypes.h", "w");
    types(out, "arch/x86_64/bits/alltypes.h.in");
    types(out, "include/alltypes.h.in");
    if (fclose(out)) return 1;

    FILE *in = open_file("arch/x86_64/bits/syscall.h.in", "r");
    out = open_file("obj/include/bits/syscall.h", "w");
    while (fgets(line, sizeof line, in)) fputs(line, out);
    if (ferror(in) || fseek(in, 0, SEEK_SET)) return 1;
    while (fgets(line, sizeof line, in)) {
        char *nr = strstr(line, "__NR_");
        if (!nr) continue;
        *nr = 0;
        fprintf(out, "%sSYS_%s", line, nr + 5);
    }
    return ferror(in) || fclose(in) || fclose(out);
}

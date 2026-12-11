#include <stdio.h>
#include <string.h>

#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#endif

static int letter_base(int character)
{
    if (character >= 'A' && character <= 'Z') {
        return 'A';
    }
    if (character >= 'a' && character <= 'z') {
        return 'a';
    }
    return 0;
}

int main(int argc, char *argv[])
{
    if (argc != 3 || (strcmp(argv[1], "e") != 0 && strcmp(argv[1], "d") != 0)) {
        fprintf(stderr, "Usage: %s {e|d} {caesar|VIGENERE_KEY} < input > output\n", argv[0]);
        return 1;
    }

    int caesar = strcmp(argv[2], "caesar") == 0;
    size_t key_length = strlen(argv[2]);
    if (!key_length) {
        fputs("A Vigenere key must contain ASCII letters\n", stderr);
        return 1;
    }
    for (size_t i = 0; i < key_length; i++) {
        if (!letter_base(argv[2][i])) {
            fputs("A Vigenere key must contain ASCII letters\n", stderr);
            return 1;
        }
    }

#ifdef _WIN32
    if (_setmode(_fileno(stdin), _O_BINARY) == -1 ||
        _setmode(_fileno(stdout), _O_BINARY) == -1) {
        perror("Could not set binary stream mode");
        return 1;
    }
#endif

    size_t key_index = 0;
    int character;
    while ((character = getchar()) != EOF) {
        int base = letter_base(character);
        if (base) {
            int key = argv[2][key_index];
            int shift = caesar ? 4 : key - letter_base(key);
            if (argv[1][0] == 'd') {
                shift = 26 - shift;
            }
            character = base + (character - base + shift) % 26;
            key_index = (key_index + 1) % key_length;
        }
        if (putchar(character) == EOF) {
            fputs("Could not write output\n", stderr);
            return 1;
        }
    }
    if (ferror(stdin) || fflush(stdout) == EOF) {
        fputs("Could not finish processing the stream\n", stderr);
        return 1;
    }
    return 0;
}

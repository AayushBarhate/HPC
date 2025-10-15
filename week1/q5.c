#include <stdio.h>
#include <string.h>

int main() {
    char S1[100], S2[100], result[201];
    printf("Enter first string: ");
    fgets(S1, sizeof(S1), stdin);
    printf("Enter second string: ");
    fgets(S2, sizeof(S2), stdin);

    S1[strcspn(S1, "\n")] = '\0';
    S2[strcspn(S2, "\n")] = '\0';

    int len = strlen(S1);
    if (len != strlen(S2)) {
        printf("Strings must be of the same length.\n");
        return 1;
    }

    int j = 0;
    for (int i = 0; i < len; i++) {
        result[j++] = S1[i];
        result[j++] = S2[i];
    }
    result[j] = '\0';

    printf("Resultant String: %s\n", result);
    return 0;
}
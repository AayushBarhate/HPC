#include <stdio.h>
#include <omp.h>
int reverse_digits(int n) {
    int rev = 0;
    while (n > 0) {
        rev = rev * 10 + n % 10;
        n /= 10;
    }
    return rev;
}

int main() {
    int input[9] = {18, 523, 301, 1234, 2, 14, 108, 150, 1928};
    int output[9];
    printf("Output array: ");
    #pragma omp parallel for
    for (int i = 0; i < 9; i++) {
        printf("%d ", reverse_digits(input[i]));
    }
    return 0;
}
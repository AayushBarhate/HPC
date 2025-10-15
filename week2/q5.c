#include <stdio.h>
#include <stdbool.h>
#include <omp.h>

bool isPrime(int n) {
    if (n <= 1) {
        return false;
    }
    for (int i = 2; i * i <= n; i++) {
        if (n % i == 0) {
            return false;
        }
    }
    return true;
}

int main() {
    int start_num = 2;
    int end_num = 100;
    
    printf("Finding prime numbers between %d and %d...\n", start_num, end_num);
    
    double start_time = omp_get_wtime();
    
    #pragma omp parallel for
    for (int i = start_num; i <= end_num; i++) {
        if (isPrime(i)) {
            printf("%d\n", i);
        }
    }
    
    double end_time = omp_get_wtime();
    
    printf("\nFinished in %f seconds.\n", end_time - start_time);
    
    return 0;
}

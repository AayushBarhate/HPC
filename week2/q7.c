#include <stdio.h>
#include <omp.h>

int fib(int n) {
    if (n <= 1) {
        return n;
    }
    return fib(n - 1) + fib(n - 2);
}

int main() {
    int A[] = {10, 13, 5, 6};
    int n = sizeof(A) / sizeof(A[0]);
    int results[n];

    printf("Computing Fibonacci numbers\n\n");

    #pragma omp parallel for
    for (int i = 0; i < n; i++) {
        int thread_id = omp_get_thread_num();
        results[i] = fib(A[i]);
        printf("Thread %d: Fibonacci(%d) = %d\n", thread_id, A[i], results[i]);
    }
    return 0;
}

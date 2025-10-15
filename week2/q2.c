#include <stdio.h>
#include <omp.h>
#include <math.h>

int main() {
    int n = 8;
    int i;

    #pragma omp parallel for num_threads(n) private(i)
    for (i = 0; i < n; i++) {
        int thread_id = omp_get_thread_num();
        double result = pow(i, thread_id);
        printf("Thread %d: pow(%d, %d) = %.2f\n", thread_id, i, thread_id, result);
    }

    return 0;
}
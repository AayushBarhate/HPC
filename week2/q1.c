#include <stdio.h>
#include <omp.h>

int main() {
    #pragma omp parallel
    {
        printf("Thread %d is in parallel region (forked)\n", omp_get_thread_num());
    }

    #pragma omp parallel num_threads(2)
    {
        printf("First parallel region: Thread %d of %d\n", omp_get_thread_num(), omp_get_num_threads());
    }
    omp_set_num_threads(4);
    #pragma omp parallel
    {
        printf("Second parallel region: Thread %d of %d\n", omp_get_thread_num(), omp_get_num_threads());
    }
    printf("joined)");

    #pragma omp parallel
    {
        printf("SPMD: Thread %d of %d is executing the same program on different data\n", omp_get_thread_num(), omp_get_num_threads());
    }

    return 0;
}
#include <stdio.h>
#include <stdlib.h>
#include <omp.h>
int main() {
    long long N = 100000000;
    long long inside = 0;
    double start = omp_get_wtime();

    #pragma omp parallel shared(inside)
    {
        unsigned int seed = omp_get_thread_num();
        long long local_in = 0;
        #pragma omp for
        for (long long i = 0; i < N; i++) {
            double x = (double)rand_r(&seed) / RAND_MAX;
            double y = (double)rand_r(&seed) / RAND_MAX;
            if (x*x + y*y <= 1.0) local_in++;
        }
        #pragma omp atomic
        inside += local_in;
    }

    double pi = 4.0 * inside / N;
    double end = omp_get_wtime();
    printf("Estimated π = %.6f\n", pi);
    printf("Time = %.4f seconds\n", end - start);
}


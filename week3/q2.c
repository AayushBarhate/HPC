#include <stdio.h>
#include <stdlib.h>
#include <omp.h>

int main() {
    int n = 1000000, key = n - 1;
    int *a = malloc(n * sizeof(int));
    for (int i = 0; i < n; i++) a[i] = i;

    double t1 = omp_get_wtime();
    for (int i = 0; i < n; i++) if (a[i] == key) break;
    double base = omp_get_wtime() - t1;

    for (int th = 1; th <= 8; th *= 2) {
        double t2 = omp_get_wtime();
        int idx = -1;
        #pragma omp parallel for num_threads(th)
        for (int i = 0; i < n; i++)
            if (a[i] == key) idx = i;
        double par = omp_get_wtime() - t2;
        double speedup = base / par;
        double eff = speedup / th;
        printf("Threads=%d Speedup=%.2f Efficiency=%.2f\n", th, speedup, eff);
    }
    free(a);
}

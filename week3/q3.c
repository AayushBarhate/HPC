#include <stdio.h>
#include <stdlib.h>
#include <omp.h>

int main() { int n = 10000000;
    int *a = malloc(n*sizeof(int)), *b = malloc(n*sizeof(int));
    int *c = malloc(n*sizeof(int)), *d = malloc(n*sizeof(int)), *e = malloc(n*sizeof(int));
    for (int i=0;i<n;i++){ a[i]=i; b[i]=n-i; }

    double t1=omp_get_wtime();
    for(int i=0;i<n;i++) c[i]=a[i]+b[i];
    for(int i=0;i<n;i++) d[i]=a[i]-b[i];
    for(int i=0;i<n;i++) e[i]=a[i]*b[i];
    double base=omp_get_wtime()-t1;

    for(int th=1;th<=8;th*=2){
        double t2=omp_get_wtime();
        #pragma omp parallel num_threads(th)
        #pragma omp single
        {
            #pragma omp task
            for(int i=0;i<n;i++) c[i]=a[i]+b[i];
            #pragma omp task
            for(int i=0;i<n;i++) d[i]=a[i]-b[i];
            #pragma omp task
            for(int i=0;i<n;i++) e[i]=a[i]*b[i];
            #pragma omp taskwait
        }
        double par=omp_get_wtime()-t2;
        printf("Threads=%d Speedup=%.2f Efficiency=%.2f\n",th,base/par,base/(par*th));
    }
    free(a);free(b);free(c);free(d);free(e);
}


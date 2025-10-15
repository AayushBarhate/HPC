#include <stdio.h>
#include <stdlib.h>
# include <omp.h>
int main() {
    int n=1000000; 
    int *a=malloc(n*sizeof(int));
    for(int i=0;i<n;i++) a[i]=1;

    long sum=0;
    #pragma omp parallel
    {
        long local=0;
        #pragma omp for
        for(int i=0;i<n;i++) local+=a[i];
        #pragma omp critical
        sum+=local;
    }
    printf("Critical: %ld\n",sum);

    sum=0;
    #pragma omp parallel for
    for(int i=0;i<n;i++)
        #pragma omp atomic
        sum+=a[i];
    printf("Atomic: %ld\n",sum);

    sum=0;
    #pragma omp parallel for reduction(+:sum)
    for(int i=0;i<n;i++) sum+=a[i];
    printf("Reduction: %ld\n",sum);

    sum=0;
    #pragma omp parallel
    {
        long local=0;
        #pragma omp for
        for(int i=0;i<n;i++) local+=a[i];
        #pragma omp master
        sum+=local;
    }
    printf("Master: %ld\n",sum);

    omp_lock_t lock;
    omp_init_lock(&lock);
    sum=0;
    #pragma omp parallel
    {
        long local=0;
        #pragma omp for
        for(int i=0;i<n;i++) local+=a[i];
        omp_set_lock(&lock);
        sum+=local;
        omp_unset_lock(&lock);
    }
    omp_destroy_lock(&lock);
    printf("Locks: %ld\n",sum);

    free(a);
}


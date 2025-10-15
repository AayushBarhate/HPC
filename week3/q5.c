#include <stdio.h>
#include <omp.h>
long long sum_interval(long long start, long long end, int threads, char *sched) {
    long long sum = 0;
    double t1 = omp_get_wtime();
    #pragma omp parallel for num_threads(threads) reduction(+:sum) schedule(runtime)
    for (long long i = start; i <= end; i++) sum += i;
    double t2 = omp_get_wtime() - t1;
    printf("Threads=%d Schedule=%s Time=%.6f Sum=%lld\n", threads, sched, t2, sum);
    return t2;
}

int main() {
    long long start = 1, end = 100000000;
    int threads[] = {1,2,4,8};
    int n_threads = 4;

    omp_sched_t kind;
    int chunk = 1000;

    for (int s=0; s<3; s++) {
        if (s==0) { omp_set_schedule(omp_sched_static, chunk); kind=omp_sched_static; }
        if (s==1) { omp_set_schedule(omp_sched_dynamic, chunk); kind=omp_sched_dynamic; }
        if (s==2) { omp_set_schedule(omp_sched_guided, chunk); kind=omp_sched_guided; }
        for (int t=0;t<n_threads;t++) {
            double time = sum_interval(start,end,threads[t],(s==0?"static":(s==1?"dynamic":"guided")));
        }
        printf("\n");
    }
}


#include <mpi.h>
#include <stdio.h>

int main(int argc, char *argv[]) {
    int rank, size;
     int M = 5;  
     int N = 5; 
    int matrix[5][5] = {
        {1, 2, 3, 4, 5},
        {6, 7, 8, 9, 10},
        {11, 12, 13, 14, 15},
        {16, 17, 18, 19, 20},
        {21, 22, 23, 24, 25}
    };

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    if (size != N) {
        if (rank == 0) {
            printf("Error: run with %d processes\n", N);
        }
        MPI_Finalize();
        return 0;
    }

    int row[M];
    MPI_Scatter(matrix, M, MPI_INT, row, M, MPI_INT, 0, MPI_COMM_WORLD);

    int avg = 0;
    for (int i = 0; i < M; i++) avg += row[i];
    avg = avg / M;
    printf("Rank %d Avg %d\n", rank, avg);

    int all_avgs[N];
    MPI_Gather(&avg, 1, MPI_INT, all_avgs, 1, MPI_INT, 0, MPI_COMM_WORLD);

    if (rank == 0) {
        int total = 0;
        for (int i = 0; i < N; i++) total += all_avgs[i];
        double final_avg = (double) total / N;
        printf("Final Average: %.2f\n", final_avg);
    }

    MPI_Finalize();
    return 0;
}

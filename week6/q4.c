#include <mpi.h>
#include <stdio.h>

int main(int argc, char *argv[]) {
    int rank, size;
    int matrix[3][3] = {{1,2,3},{4,2,6},{7,8,2}};
    int element, local_count = 0, total_count;

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    if (rank == 0) {
        printf("Enter element to search : ");
        fflush(stdout);
        scanf("%d", &element);
    }

    MPI_Bcast(&element, 1, MPI_INT, 0, MPI_COMM_WORLD);

    int rows_per_proc = 3 / size;
    int start = rank * rows_per_proc;
    int end = start + rows_per_proc;

    for (int i = start; i < end; i++)
        for (int j = 0; j < 3; j++)
            if (matrix[i][j] == element)
                local_count++;

    MPI_Reduce(&local_count, &total_count, 1, MPI_INT, MPI_SUM, 0, MPI_COMM_WORLD);

    if (rank == 0) {
        printf("Element %d occurs %d times\n", element, total_count);
    }

    MPI_Finalize();
    return 0;
}

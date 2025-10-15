#include <mpi.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {
    int rank, size;

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    int *x = malloc(size * sizeof(int));

    void* buffer;
    int buffer_size = size * (sizeof(int) + MPI_BSEND_OVERHEAD);
    buffer = malloc(buffer_size);
    MPI_Buffer_attach(buffer, buffer_size);

    if (rank >= 1) {
        int r;
        MPI_Recv(&r, 1, MPI_INT, 0, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
        if (rank % 2 == 0)
            printf("Rank %d Number %d\n", rank, r*r);
        else
            printf("Rank %d Number %d\n", rank, r*r*r);
    }

    if (rank == 0) {
        x[0] = 10;
        for (int i = 1; i < size; i++)
            x[i] = x[i-1] + 1;

        for (int i = 1; i < size; i++)
            MPI_Bsend(&x[i], 1, MPI_INT, i, 0, MPI_COMM_WORLD);
    }

    MPI_Buffer_detach(&buffer, &buffer_size);
    free(buffer);
    free(x);
    MPI_Finalize();
    return 0;
}

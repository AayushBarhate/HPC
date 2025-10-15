#include <mpi.h>
#include <stdio.h>
#include <string.h>
#include <ctype.h>

int main(int argc, char *argv[]) {
    int rank, size;

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    if (rank>=1) {
        int r;
        MPI_Recv(&r, 1, MPI_INT, 0, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
        printf("Rank %d Number %d\n",rank,r);
        return 1;
    }

    if (rank == 0) {
        int x = 5;
        for(int i = 0 ; i<size;i++)
        MPI_Send(&x, 1, MPI_INT, i, 0, MPI_COMM_WORLD);
    }

    MPI_Finalize();
    return 0;
}

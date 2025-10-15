#include <mpi.h>
#include <string.h>
#include <stdio.h>

int main(int argc, char *argv[]) {
    int rank, size;
    char s1[] = "string", s2[] = "length";

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    int len = strlen(s1);
    int chunk = len / size;
    char local_s1[100], local_s2[100], local_res[200], final_res[200];

    MPI_Scatter(s1, chunk, MPI_CHAR, local_s1, chunk, MPI_CHAR, 0, MPI_COMM_WORLD);
    MPI_Scatter(s2, chunk, MPI_CHAR, local_s2, chunk, MPI_CHAR, 0, MPI_COMM_WORLD);

    for (int i = 0; i < chunk; i++) {
        local_res[2*i] = local_s1[i];
        local_res[2*i + 1] = local_s2[i];
    }

    MPI_Gather(local_res, 2*chunk, MPI_CHAR, final_res, 2*chunk, MPI_CHAR, 0, MPI_COMM_WORLD);

    if (rank == 0) {
        final_res[2*len] = '\0';
        printf("%s\n", final_res);
    }

    MPI_Finalize();
    return 0;
}

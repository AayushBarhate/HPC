#include <mpi.h>
#include <stdio.h>

int main(int argc, char *argv[]) {
    int rank, size, err;
    MPI_Init(&argc, &argv);

    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    MPI_Comm_set_errhandler(MPI_COMM_WORLD, MPI_ERRORS_RETURN);

    int invalid_rank = size + 1;
    int value = 100;

    err = MPI_Send(&value, 1, MPI_INT, invalid_rank, 0, MPI_COMM_WORLD);
    if (err != MPI_SUCCESS) {
        char err_string[MPI_MAX_ERROR_STRING];
        int err_len;
        MPI_Error_string(err, err_string, &err_len);
        printf("Rank %d caught MPI error: %s\n", rank, err_string);
    }

    MPI_Finalize();
    return 0;
}

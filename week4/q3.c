#include <mpi.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char* argv[]) {
    int rank, size;
    double numbers[2];
    double result;
    double results[4];

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    if (size != 5) {
        if (rank == 0) {
            printf("Program requires exactly 5 processes\n");
        }
        MPI_Finalize();
        return 1;
    }

    if (rank == 0) {
        numbers[0] = 10.0;
        numbers[1] = 5.0;
        printf("Numbers are: %f and %f\n", numbers[0], numbers[1]);
    }

    MPI_Bcast(numbers, 2, MPI_DOUBLE, 0, MPI_COMM_WORLD);

    if (rank == 1) {
        result = numbers[0] + numbers[1];
    } else if (rank == 2) {
        result = numbers[0] - numbers[1];
    } else if (rank == 3) {
        result = numbers[0] * numbers[1];
    } else if (rank == 4) {
        if (numbers[1] != 0) {
            result = numbers[0] / numbers[1];
        } else {
            result = 0.0;
        }
    }

    MPI_Gather(&result, 1, MPI_DOUBLE, results, 1, MPI_DOUBLE, 0, MPI_COMM_WORLD);

    if (rank == 0) {
        printf("Addition (from rank 1): %f\n", results[1]);
        printf("Subtraction (from rank 2): %f\n", results[2]);
        printf("Multiplication (from rank 3): %f\n", results[3]);
        printf("Division (from rank 4): %f\n", results[4]);
    }

    MPI_Finalize();

    return 0;
}

#include <mpi.h>
#include <stdio.h>
#include <string.h>
#include <ctype.h>

int main(int argc, char *argv[]) {
    int rank, size;
    char str[] = "Mit Manipal";
    int len = strlen(str);

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    if (rank < len) {
        char ch = str[rank];
        if (isupper(ch))
            ch = tolower(ch);
        else if (islower(ch))
            ch = toupper(ch);
        MPI_Send(&ch, 1, MPI_CHAR, 0, 0, MPI_COMM_WORLD);
    }

    if (rank == 0) {
        char result[len + 1];
        strcpy(result, str);
        for (int i = 0; i < len && i < size; i++) {
            char toggled;
            MPI_Recv(&toggled, 1, MPI_CHAR, i, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
            result[i] = toggled;
        }
        result[len] = '\0';
        printf("Original: %s\n", str);
        printf("Toggled : %s\n", result);
    }

    MPI_Finalize();
    return 0;
}

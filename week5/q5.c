#include <mpi.h>
#include <stdio.h>
#include <string.h>
#include <ctype.h>

int count_words(char *line) {
    int count = 0, in_word = 0;
    for (int i = 0; line[i] != '\0'; i++) {
        if (isspace(line[i])) {
            in_word = 0;
        } else if (!in_word) {
            in_word = 1;
            count++;
        }
    }
    return count;
}

int main(int argc, char *argv[]) {
    int rank, size;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    if (rank == 0) {
        FILE* fptr = fopen("test.txt", "r");
        if (fptr == NULL) {
            printf("Error opening file.\n");
            MPI_Abort(MPI_COMM_WORLD, 1);
        }

        char line[256];
        int proc = 1;

        while (fgets(line, sizeof(line), fptr) && proc < size) {
            int len = strlen(line) + 1;
            MPI_Send(&len, 1, MPI_INT, proc, 0, MPI_COMM_WORLD);
            MPI_Send(line, len, MPI_CHAR, proc, 0, MPI_COMM_WORLD);
            proc++;
        }

        fclose(fptr);

        int total_words = 0;
        for (int p = 1; p < proc; p++) {
            int count;
            MPI_Recv(&count, 1, MPI_INT, p, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
            printf("Process %d word count: %d\n", p, count);
            total_words += count;
        }

        printf("Total word count: %d\n", total_words);
    } else {
        int len;
        if (MPI_Recv(&len, 1, MPI_INT, 0, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE) == MPI_SUCCESS) {
            char line[256];
            MPI_Recv(line, len, MPI_CHAR, 0, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);

            int count = count_words(line);

            MPI_Send(&count, 1, MPI_INT, 0, 0, MPI_COMM_WORLD);
        }
    }

    MPI_Finalize();
    return 0;
}

#include <mpi.h>
#include <stdio.h>
#include <string.h>
#include <ctype.h>

int main(int argc, char *argv[]) {
    int rank, size;
    char str[] = "MitManipal";
    int len = strlen(str);

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    if (rank==1) {
        char rec[len+1];
        MPI_Recv(rec, len, MPI_CHAR, 0, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
        rec[len]='\0';
        for(int i=0;i<strlen(rec);i++){
        char ch = rec[i];
        if (isupper(ch))
            rec[i] = tolower(ch);
        else if (islower(ch))
            rec[i] = toupper(ch);
        }
        MPI_Send(rec, strlen(rec), MPI_CHAR, 0, 0, MPI_COMM_WORLD);   
        return 1;
    }

    if (rank == 0) {
        char result[len + 1];
        MPI_Send(str, len, MPI_CHAR, 1, 0, MPI_COMM_WORLD);
        MPI_Recv(result, len+1, MPI_CHAR, 1, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
        result[len] = '\0';
        printf("Toggled String : %s\n",result);
    }

    MPI_Finalize();
    return 0;
}

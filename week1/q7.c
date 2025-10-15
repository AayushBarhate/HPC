#include <stdio.h>
#include <string.h>

int main() {
    int maxtrix[5][5];
    #pragma omp parallel for shared(maxtrix)
    for(int i = 0; i < 5; i++) {
        for(int j = 0; j < 5; j++) {
            maxtrix[i][j] = rand() % 51;
        }
    }

    int vec[10];

    #pragma omp parallel for shared(maxtrix, vec)
    for (int i = 0; i < 5; i++) {
        int max=maxtrix[i][0];
        int min=maxtrix[i][0];
        for(int j = 1; j < 5; j++) {
            if(maxtrix[i][j] > max) {
                max = maxtrix[i][j];
            }
            if(maxtrix[i][j] < min) {
                min = maxtrix[i][j];
            }
        }
        vec[i] = max;
        vec[i+5] = min;
    }

    int res[5][5];
   #pragma omp parallel for shared(maxtrix, res)
    for (int i = 0; i < 5; i++) {
        for (int j = 0; j < 5; j++) {
            if (i==j) res[i][j] = 0;
            else if (i>j)  
                res[i][j] = vec[i];
            else if (i<j) 
                res[i][j] = vec[i+5];
        }
    }
    printf("Resulting Matrix:\n");
    for (int i = 0; i < 5; i++) {
        for (int j = 0; j < 5; j++) {
            printf("%d ", res[i][j]);       
        }
        printf("\n");
    }
return 0;
}


#include <stdio.h>
#include <string.h>

int main() {
    
    int maxtrix[10][10];
    #pragma omp parallel for shared(maxtrix)
    for(int i = 0; i < 10; i++) {
        for(int j = 0; j < 10; j++) {
            maxtrix[i][j] = (rand() % 21) - 10;
        }
    }

    int vec[10] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

    #pragma omp parallel for shared(maxtrix, vec)
    for (int i = 0; i < 10; i++) {
        for (int j = 0; j < 10; j++) {
            if (maxtrix[i][j] != -1) {
                maxtrix[i][j] += vec[j];
            }
        }
    }  
    printf("Updated Matrix:\n");
    for (int i = 0; i < 10; i++) {
        for (int j = 0; j < 10; j++) {
            if (maxtrix[i][j] != -1) {
                printf("%d ", maxtrix[i][j]);
            } else {
                printf("-1 ");
            }
        }
        printf("\n");
    }
    return 0;
} 



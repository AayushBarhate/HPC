#include <stdio.h>
#include <omp.h>    

int main(){
char word[100];
scanf("%s", word);

int i = 0;
while (word[i] != '\0') {
    for (int j = 0; j <= i; j++) {
        printf("%c", word[i]);
    }
    i++;
}
printf("\n");

return 0;
}
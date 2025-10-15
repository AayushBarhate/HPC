#include <stdio.h>
#include <stdbool.h>
#include <string.h>
#include <omp.h>

bool is_capital(char c) {
    return c >= 'A' && c <= 'Z';
}   

int main(){
    char input[100];
    printf("Enter a string: ");
    fgets(input, sizeof(input), stdin);
    int len = strlen(input);
    #pragma omp parallel for
    for(int i = 0; i<len; i++) {
        if (is_capital(input[i])) {
            input[i] = input[i] + ('a' - 'A'); 
        }
        else if (input[i] >= 'a' && input[i] <= 'z') {
            input[i] = input[i] - ('a' - 'A'); 
        }
    }
    printf("Modified string: %s\n", input);
    return 0;   
}
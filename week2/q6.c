#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <omp.h>

int main() {
    char my_string[] = "Mit Manipal";
    int len = strlen(my_string);
    
    printf("Original string: %s\n\n", my_string);

    #pragma omp parallel num_threads(len)
    {
        int thread_id = omp_get_thread_num();
        
        if (thread_id < len) {
            char original_char = my_string[thread_id];
            
            if (islower(original_char)) {
                my_string[thread_id] = toupper(original_char);
            } else if (isupper(original_char)) {
                my_string[thread_id] = tolower(original_char);
            }

            printf("Thread %d toggled character at index %d from '%c' to '%c'\n", 
                   thread_id, thread_id, original_char, my_string[thread_id]);
        }
    }
    
    printf("\nFinal string: %s\n", my_string);
    
    return 0;
}
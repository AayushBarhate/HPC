#include <stdio.h>
#include <omp.h>


int main(){
    int A,B;
    printf("Enter two integers: ");
    scanf("%d %d", &A, &B);
    #pragma omp parallel sections
    {
    #pragma omp section
    printf("Sum: %d\n", A + B);

    #pragma omp section
    printf("Product: %d\n", A * B);

    #pragma omp section
    printf("Difference: %d\n", A - B);

    #pragma omp section
    printf("Quotient: %d\n", A / B);

    #pragma omp section
    printf("Remainder: %d\n", A % B);
    }
    return 0;
}
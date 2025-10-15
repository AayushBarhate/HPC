#include <stdio.h>
#include <omp.h>

int main() {
    double a = 10.0;
    double b = 5.0;

    printf("The numbers are a = %.2f and b = %.2f\n\n", a, b);

    #pragma omp parallel sections
    {
        #pragma omp section
        {
            double sum = a + b;
            printf("Thread %d: Sum = %.2f\n", omp_get_thread_num(), sum);
        }

        #pragma omp section
        {
            double difference = a - b;
            printf("Thread %d: Subtraction = %.2f\n", omp_get_thread_num(), difference);
        }

        #pragma omp section
        {
            double product = a * b;
            printf("Thread %d: Product = %.2f\n", omp_get_thread_num(), product);
        }

        #pragma omp section
        {
            if (b != 0) {
                double quotient = a / b;
                printf("Thread %d: Division result = %.2f\n", omp_get_thread_num(), quotient);
            } else {
                printf("Thread %d: Division by zero is not allowed.\n", omp_get_thread_num());
            }
        }
    }

    return 0;
}

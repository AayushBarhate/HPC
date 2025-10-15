#include <stdio.h>
#include <stdlib.h>

__device__ int int_pow(int base, int exp) {
    int res = 1;
    for (int i = 0; i < exp; ++i) {
        res *= base;
    }
    return res;
}

__global__ void matrixPowerKernel(int* matrix, int M, int N) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;

    if (row < M && col < N) {
        int index = row * N + col;
        int value = matrix[index];
        int power = row + 1;
        matrix[index] = int_pow(value, power);
    }
}

void printMatrix(const int* matrix, int M, int N) {
    for (int i = 0; i < M; ++i) {
        for (int j = 0; j < N; ++j) {
            printf("%d\t", matrix[i * N + j]);
        }
        printf("\n");
    }
}

int main() {
    int M, N;
    printf("Enter the number of rows (M): ");
    scanf("%d", &M);
    printf("Enter the number of columns (N): ");
    scanf("%d", &N);

    int* h_matrix = (int*)malloc(M * N * sizeof(int));
    printf("Enter the matrix elements (%d values):\n", M * N);
    for (int i = 0; i < M * N; ++i) {
        scanf("%d", &h_matrix[i]);
    }

    printf("\nOriginal Matrix:\n");
    printMatrix(h_matrix, M, N);

    int* d_matrix;
    size_t size = M * N * sizeof(int);
    cudaMalloc((void**)&d_matrix, size);

    cudaMemcpy(d_matrix, h_matrix, size, cudaMemcpyHostToDevice);

    dim3 threadsPerBlock(16, 16);
    dim3 blocksPerGrid(
        (N + threadsPerBlock.x - 1) / threadsPerBlock.x,
        (M + threadsPerBlock.y - 1) / threadsPerBlock.y
    );

    matrixPowerKernel<<<blocksPerGrid, threadsPerBlock>>>(d_matrix, M, N);

    cudaMemcpy(h_matrix, d_matrix, size, cudaMemcpyDeviceToHost);

    printf("\nModified Matrix:\n");
    printMatrix(h_matrix, M, N);

    free(h_matrix);
    cudaFree(d_matrix);

    return 0;
}

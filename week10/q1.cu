#include <stdio.h>
#include <stdlib.h>

__global__ void matrixMul(int* A, int* B, int* C, int M, int N, int P) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (row < M && col < P) {
        int sum = 0;
        for (int k = 0; k < N; k++) {
            sum += A[row * N + k] * B[k * P + col];
        }
        C[row * P + col] = sum;
    }
}

void printMatrix(int* matrix, int rows, int cols) {
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            printf("%d\t", matrix[i * cols + j]);
        }
        printf("\n");
    }
}

int main() {
    int M, N, P;
    printf("Enter dimensions (M N P): ");
    scanf("%d %d %d", &M, &N, &P);
    
    int* h_A = (int*)malloc(M * N * sizeof(int));
    int* h_B = (int*)malloc(N * P * sizeof(int));
    int* h_C = (int*)malloc(M * P * sizeof(int));
    
    printf("Enter Matrix A (%dx%d):\n", M, N);
    for (int i = 0; i < M * N; i++) scanf("%d", &h_A[i]);
    
    printf("Enter Matrix B (%dx%d):\n", N, P);
    for (int i = 0; i < N * P; i++) scanf("%d", &h_B[i]);
    
    int *d_A, *d_B, *d_C;
    cudaMalloc((void**)&d_A, M * N * sizeof(int));
    cudaMalloc((void**)&d_B, N * P * sizeof(int));
    cudaMalloc((void**)&d_C, M * P * sizeof(int));
    
    cudaMemcpy(d_A, h_A, M * N * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, h_B, N * P * sizeof(int), cudaMemcpyHostToDevice);
    
    dim3 threadsPerBlock(16, 16);
    dim3 blocksPerGrid((P + 15) / 16, (M + 15) / 16);
    
    matrixMul<<<blocksPerGrid, threadsPerBlock>>>(d_A, d_B, d_C, M, N, P);
    
    cudaMemcpy(h_C, d_C, M * P * sizeof(int), cudaMemcpyDeviceToHost);
    
    printf("\nResultant Matrix C (%dx%d):\n", M, P);
    printMatrix(h_C, M, P);
    
    free(h_A);
    free(h_B);
    free(h_C);
    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);
    
    return 0;
}

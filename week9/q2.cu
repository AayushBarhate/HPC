#include <stdio.h>
#include <stdlib.h>

__global__ void addMatrixByRow(const int* A, const int* B, int* C, int M, int N) {
    int row = blockIdx.x * blockDim.x + threadIdx.x;
    if (row < M) {
        for (int col = 0; col < N; ++col) {
            int index = row * N + col;
            C[index] = A[index] + B[index];
        }
    }
}

__global__ void addMatrixByCol(const int* A, const int* B, int* C, int M, int N) {
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    if (col < N) {
        for (int row = 0; row < M; ++row) {
            int index = row * N + col;
            C[index] = A[index] + B[index];
        }
    }
}

__global__ void addMatrixByElement(const int* A, const int* B, int* C, int M, int N) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;

    if (row < M && col < N) {
        int index = row * N + col;
        C[index] = A[index] + B[index];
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

    size_t size = M * N * sizeof(int);
    int *h_A = (int*)malloc(size);
    int *h_B = (int*)malloc(size);
    int *h_C = (int*)malloc(size);

    printf("Enter elements for Matrix A:\n");
    for (int i = 0; i < M * N; ++i) scanf("%d", &h_A[i]);

    printf("Enter elements for Matrix B:\n");
    for (int i = 0; i < M * N; ++i) scanf("%d", &h_B[i]);

    int *d_A, *d_B, *d_C;
    cudaMalloc((void**)&d_A, size);
    cudaMalloc((void**)&d_B, size);
    cudaMalloc((void**)&d_C, size);

    cudaMemcpy(d_A, h_A, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, h_B, size, cudaMemcpyHostToDevice);

    int choice;
    printf("\nChoose the method for matrix addition:\n");
    printf("1. Each row by one thread\n");
    printf("2. Each column by one thread\n");
    printf("3. Each element by one thread\n");
    printf("Enter your choice (1-3): ");
    scanf("%d", &choice);

    switch (choice) {
        case 1: {
            int threadsPerBlock = 256;
            int blocksPerGrid = (M + threadsPerBlock - 1) / threadsPerBlock;
            addMatrixByRow<<<blocksPerGrid, threadsPerBlock>>>(d_A, d_B, d_C, M, N);
            break;
        }
        case 2: {
            int threadsPerBlock = 256;
            int blocksPerGrid = (N + threadsPerBlock - 1) / threadsPerBlock;
            addMatrixByCol<<<blocksPerGrid, threadsPerBlock>>>(d_A, d_B, d_C, M, N);
            break;
        }
        case 3: {
            dim3 threadsPerBlock(16, 16);
            dim3 blocksPerGrid(
                (N + threadsPerBlock.x - 1) / threadsPerBlock.x,
                (M + threadsPerBlock.y - 1) / threadsPerBlock.y
            );
            addMatrixByElement<<<blocksPerGrid, threadsPerBlock>>>(d_A, d_B, d_C, M, N);
            break;
        }
        default:
            printf("Invalid choice.\n");
            cudaFree(d_A);
            cudaFree(d_B);
            cudaFree(d_C);
            free(h_A);
            free(h_B);
            free(h_C);
            return 1;
    }

    cudaMemcpy(h_C, d_C, size, cudaMemcpyDeviceToHost);

    printf("\nResultant Matrix C:\n");
    printMatrix(h_C, M, N);

    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);
    free(h_A);
    free(h_B);
    free(h_C);

    return 0;
}

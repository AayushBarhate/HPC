#include <stdio.h>
#include <stdlib.h>

__global__ void multiplyMatrixByRow(const int* A, const int* B, int* C, int M, int N, int P) {
    int row = blockIdx.x * blockDim.x + threadIdx.x;
    if (row < M) {
        for (int col = 0; col < P; ++col) {
            int sum = 0;
            for (int k = 0; k < N; ++k) {
                sum += A[row * N + k] * B[k * P + col];
            }
            C[row * P + col] = sum;
        }
    }
}

__global__ void multiplyMatrixByCol(const int* A, const int* B, int* C, int M, int N, int P) {
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    if (col < P) {
        for (int row = 0; row < M; ++row) {
            int sum = 0;
            for (int k = 0; k < N; ++k) {
                sum += A[row * N + k] * B[k * P + col];
            }
            C[row * P + col] = sum;
        }
    }
}

__global__ void multiplyMatrixByElement(const int* A, const int* B, int* C, int M, int N, int P) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;

    if (row < M && col < P) {
        int sum = 0;
        for (int k = 0; k < N; ++k) {
            sum += A[row * N + k] * B[k * P + col];
        }
        C[row * P + col] = sum;
    }
}

void printMatrix(const int* matrix, int rows, int cols) {
    for (int i = 0; i < rows; ++i) {
        for (int j = 0; j < cols; ++j) {
            printf("%d\t", matrix[i * cols + j]);
        }
        printf("\n");
    }
}

int main() {
    int M, N, P;
    printf("Enter dimensions for Matrix A (M N): ");
    scanf("%d %d", &M, &N);
    printf("Enter dimensions for Matrix B (N P): ");
    scanf("%d %d", &N, &P);

    int* h_A = (int*)malloc(M * N * sizeof(int));
    int* h_B = (int*)malloc(N * P * sizeof(int));
    int* h_C = (int*)malloc(M * P * sizeof(int));

    printf("Enter elements for Matrix A (%d values):\n", M * N);
    for (int i = 0; i < M * N; ++i) scanf("%d", &h_A[i]);

    printf("Enter elements for Matrix B (%d values):\n", N * P);
    for (int i = 0; i < N * P; ++i) scanf("%d", &h_B[i]);

    int *d_A, *d_B, *d_C;
    cudaMalloc((void**)&d_A, M * N * sizeof(int));
    cudaMalloc((void**)&d_B, N * P * sizeof(int));
    cudaMalloc((void**)&d_C, M * P * sizeof(int));

    cudaMemcpy(d_A, h_A, M * N * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, h_B, N * P * sizeof(int), cudaMemcpyHostToDevice);

    int choice;
    printf("\nChoose the method for matrix multiplication:\n");
    printf("1. Each row by one thread\n");
    printf("2. Each column by one thread\n");
    printf("3. Each element by one thread\n");
    printf("Enter your choice (1-3): ");
    scanf("%d", &choice);

    cudaError_t err = cudaSuccess;

    switch (choice) {
        case 1: {
            int threadsPerBlock = 256;
            int blocksPerGrid = (M + threadsPerBlock - 1) / threadsPerBlock;
            multiplyMatrixByRow<<<blocksPerGrid, threadsPerBlock>>>(d_A, d_B, d_C, M, N, P);
            break;
        }
        case 2: {
            int threadsPerBlock = 256;
            int blocksPerGrid = (P + threadsPerBlock - 1) / threadsPerBlock;
            multiplyMatrixByCol<<<blocksPerGrid, threadsPerBlock>>>(d_A, d_B, d_C, M, N, P);
            break;
        }
        case 3: {
            dim3 threadsPerBlock(16, 16);
            dim3 blocksPerGrid(
                (P + threadsPerBlock.x - 1) / threadsPerBlock.x,
                (M + threadsPerBlock.y - 1) / threadsPerBlock.y
            );
            multiplyMatrixByElement<<<blocksPerGrid, threadsPerBlock>>>(d_A, d_B, d_C, M, N, P);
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
    
    err = cudaGetLastError();
    if (err != cudaSuccess) {
        printf("CUDA error after kernel launch: %s\n", cudaGetErrorString(err));
    }

    cudaMemcpy(h_C, d_C, M * P * sizeof(int), cudaMemcpyDeviceToHost);

    printf("\nResultant Matrix C:\n");
    printMatrix(h_C, M, P);

    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);
    free(h_A);
    free(h_B);
    free(h_C);

    return 0;
}

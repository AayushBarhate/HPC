#include <iostream>
#include <vector>
#include <cmath>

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

void printMatrix(const std::vector<int>& matrix, int M, int N) {
    for (int i = 0; i < M; ++i) {
        for (int j = 0; j < N; ++j) {
            std::cout << matrix[i * N + j] << "\t";
        }
        std::cout << std::endl;
    }
}

int main() {
    int M, N;
    std::cout << "Enter the number of rows (M): ";
    std::cin >> M;
    std::cout << "Enter the number of columns (N): ";
    std::cin >> N;

    std::vector<int> h_matrix(M * N);
    std::cout << "Enter the matrix elements (" << M * N << " values):" << std::endl;
    for (int i = 0; i < M * N; ++i) {
        std::cin >> h_matrix[i];
    }

    std::cout << "\nOriginal Matrix:" << std::endl;
    printMatrix(h_matrix, M, N);

    int* d_matrix;
    size_t size = M * N * sizeof(int);
    cudaMalloc((void**)&d_matrix, size);

    cudaMemcpy(d_matrix, h_matrix.data(), size, cudaMemcpyHostToDevice);

    dim3 threadsPerBlock(16, 16);
    dim3 blocksPerGrid(
        (N + threadsPerBlock.x - 1) / threadsPerBlock.x,
        (M + threadsPerBlock.y - 1) / threadsPerBlock.y
    );

    matrixPowerKernel<<<blocksPerGrid, threadsPerBlock>>>(d_matrix, M, N);

    cudaMemcpy(h_matrix.data(), d_matrix, size, cudaMemcpyDeviceToHost);

    std::cout << "\nModified Matrix:" << std::endl;
    printMatrix(h_matrix, M, N);

    cudaFree(d_matrix);

    return 0;
}

#include <iostream>
#include <vector>

// Kernel a: Each thread computes one row of the resultant matrix.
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

// Kernel b: Each thread computes one column of the resultant matrix.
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

// Kernel c: Each element of the resultant matrix is computed by one thread.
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

void printMatrix(const std::vector<int>& matrix, int rows, int cols) {
    for (int i = 0; i < rows; ++i) {
        for (int j = 0; j < cols; ++j) {
            std::cout << matrix[i * cols + j] << "\t";
        }
        std::cout << std::endl;
    }
}

int main() {
    int M, N, P;
    std::cout << "Enter dimensions for Matrix A (M N): ";
    std::cin >> M >> N;
    std::cout << "Enter dimensions for Matrix B (N P): ";
    std::cin >> N >> P;

    std::vector<int> h_A(M * N), h_B(N * P), h_C(M * P);

    std::cout << "Enter elements for Matrix A (" << M * N << " values):" << std::endl;
    for (int i = 0; i < M * N; ++i) std::cin >> h_A[i];

    std::cout << "Enter elements for Matrix B (" << N * P << " values):" << std::endl;
    for (int i = 0; i < N * P; ++i) std::cin >> h_B[i];

    int *d_A, *d_B, *d_C;
    cudaMalloc((void**)&d_A, M * N * sizeof(int));
    cudaMalloc((void**)&d_B, N * P * sizeof(int));
    cudaMalloc((void**)&d_C, M * P * sizeof(int));

    cudaMemcpy(d_A, h_A.data(), M * N * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, h_B.data(), N * P * sizeof(int), cudaMemcpyHostToDevice);

    int choice;
    std::cout << "\nChoose the method for matrix multiplication:" << std::endl;
    std::cout << "1. Each row by one thread" << std::endl;
    std::cout << "2. Each column by one thread" << std::endl;
    std::cout << "3. Each element by one thread" << std::endl;
    std::cout << "Enter your choice (1-3): ";
    std::cin >> choice;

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
            std::cout << "Invalid choice." << std::endl;
            cudaFree(d_A);
            cudaFree(d_B);
            cudaFree(d_C);
            return 1;
    }
    
    err = cudaGetLastError();
    if (err != cudaSuccess) {
        std::cerr << "CUDA error after kernel launch: " << cudaGetErrorString(err) << std::endl;
    }

    cudaMemcpy(h_C.data(), d_C, M * P * sizeof(int), cudaMemcpyDeviceToHost);

    std::cout << "\nResultant Matrix C:" << std::endl;
    printMatrix(h_C, M, P);

    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);

    return 0;
}

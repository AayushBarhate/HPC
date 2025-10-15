#include <iostream>
#include <vector>

// Kernel a: Each thread computes one row of the resultant matrix.
__global__ void addMatrixByRow(const int* A, const int* B, int* C, int M, int N) {
    int row = blockIdx.x * blockDim.x + threadIdx.x;
    if (row < M) {
        for (int col = 0; col < N; ++col) {
            int index = row * N + col;
            C[index] = A[index] + B[index];
        }
    }
}

// Kernel b: Each thread computes one column of the resultant matrix.
__global__ void addMatrixByCol(const int* A, const int* B, int* C, int M, int N) {
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    if (col < N) {
        for (int row = 0; row < M; ++row) {
            int index = row * N + col;
            C[index] = A[index] + B[index];
        }
    }
}

// Kernel c: Each element of the resultant matrix is computed by one thread.
__global__ void addMatrixByElement(const int* A, const int* B, int* C, int M, int N) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;

    if (row < M && col < N) {
        int index = row * N + col;
        C[index] = A[index] + B[index];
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

    size_t size = M * N * sizeof(int);
    std::vector<int> h_A(M * N), h_B(M * N), h_C(M * N);

    std::cout << "Enter elements for Matrix A:" << std::endl;
    for (int i = 0; i < M * N; ++i) std::cin >> h_A[i];

    std::cout << "Enter elements for Matrix B:" << std::endl;
    for (int i = 0; i < M * N; ++i) std::cin >> h_B[i];

    int *d_A, *d_B, *d_C;
    cudaMalloc((void**)&d_A, size);
    cudaMalloc((void**)&d_B, size);
    cudaMalloc((void**)&d_C, size);

    cudaMemcpy(d_A, h_A.data(), size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, h_B.data(), size, cudaMemcpyHostToDevice);

    int choice;
    std::cout << "\nChoose the method for matrix addition:" << std::endl;
    std::cout << "1. Each row by one thread" << std::endl;
    std::cout << "2. Each column by one thread" << std::endl;
    std::cout << "3. Each element by one thread" << std::endl;
    std::cout << "Enter your choice (1-3): ";
    std::cin >> choice;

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
            std::cout << "Invalid choice." << std::endl;
            cudaFree(d_A);
            cudaFree(d_B);
            cudaFree(d_C);
            return 1;
    }

    cudaMemcpy(h_C.data(), d_C, size, cudaMemcpyDeviceToHost);

    std::cout << "\nResultant Matrix C:" << std::endl;
    printMatrix(h_C, M, N);

    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);

    return 0;
}

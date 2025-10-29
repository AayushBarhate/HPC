#include <stdio.h>
#include <stdlib.h>

__global__ void sparseMatVecMul(int* values, int* colIndices, int* rowPtr, int* vector, int* result, int numRows) {
    int row = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (row < numRows) {
        int sum = 0;
        int rowStart = rowPtr[row];
        int rowEnd = rowPtr[row + 1];
        
        for (int i = rowStart; i < rowEnd; i++) {
            sum += values[i] * vector[colIndices[i]];
        }
        result[row] = sum;
    }
}

int main() {
    int numRows, numCols, nnz;
    
    printf("Enter matrix dimensions (rows cols): ");
    scanf("%d %d", &numRows, &numCols);
    
    printf("Enter number of non-zero elements: ");
    scanf("%d", &nnz);
    
    int* h_values = (int*)malloc(nnz * sizeof(int));
    int* h_colIndices = (int*)malloc(nnz * sizeof(int));
    int* h_rowPtr = (int*)malloc((numRows + 1) * sizeof(int));
    int* h_vector = (int*)malloc(numCols * sizeof(int));
    int* h_result = (int*)malloc(numRows * sizeof(int));
    
    printf("Enter non-zero values: ");
    for (int i = 0; i < nnz; i++) {
        scanf("%d", &h_values[i]);
    }
    
    printf("Enter column indices: ");
    for (int i = 0; i < nnz; i++) {
        scanf("%d", &h_colIndices[i]);
    }
    
    printf("Enter row pointer array (%d elements): ", numRows + 1);
    for (int i = 0; i < numRows + 1; i++) {
        scanf("%d", &h_rowPtr[i]);
    }
    
    printf("Enter vector (%d elements): ", numCols);
    for (int i = 0; i < numCols; i++) {
        scanf("%d", &h_vector[i]);
    }
    
    int *d_values, *d_colIndices, *d_rowPtr, *d_vector, *d_result;
    cudaMalloc((void**)&d_values, nnz * sizeof(int));
    cudaMalloc((void**)&d_colIndices, nnz * sizeof(int));
    cudaMalloc((void**)&d_rowPtr, (numRows + 1) * sizeof(int));
    cudaMalloc((void**)&d_vector, numCols * sizeof(int));
    cudaMalloc((void**)&d_result, numRows * sizeof(int));
    
    cudaMemcpy(d_values, h_values, nnz * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(d_colIndices, h_colIndices, nnz * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(d_rowPtr, h_rowPtr, (numRows + 1) * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(d_vector, h_vector, numCols * sizeof(int), cudaMemcpyHostToDevice);
    
    int threadsPerBlock = 256;
    int blocksPerGrid = (numRows + threadsPerBlock - 1) / threadsPerBlock;
    
    sparseMatVecMul<<<blocksPerGrid, threadsPerBlock>>>(d_values, d_colIndices, d_rowPtr, d_vector, d_result, numRows);
    
    cudaMemcpy(h_result, d_result, numRows * sizeof(int), cudaMemcpyDeviceToHost);
    
    printf("\nResult vector:\n");
    for (int i = 0; i < numRows; i++) {
        printf("%d\n", h_result[i]);
    }
    
    free(h_values);
    free(h_colIndices);
    free(h_rowPtr);
    free(h_vector);
    free(h_result);
    cudaFree(d_values);
    cudaFree(d_colIndices);
    cudaFree(d_rowPtr);
    cudaFree(d_vector);
    cudaFree(d_result);
    
    return 0;
}

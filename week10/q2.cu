#include <stdio.h>
#include <stdlib.h>

__global__ void convolution2D(int* input, int* mask, int* output, int width, int height, int maskSize) {
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    
    if (row < height && col < width) {
        int sum = 0;
        int halfMask = maskSize / 2;
        
        for (int i = 0; i < maskSize; i++) {
            for (int j = 0; j < maskSize; j++) {
                int imgRow = row + i - halfMask;
                int imgCol = col + j - halfMask;
                
                if (imgRow >= 0 && imgRow < height && imgCol >= 0 && imgCol < width) {
                    sum += input[imgRow * width + imgCol] * mask[i * maskSize + j];
                }
            }
        }
        output[row * width + col] = sum;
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
    int width, height, maskSize;
    
    printf("Enter input dimensions (height width): ");
    scanf("%d %d", &height, &width);
    
    printf("Enter mask size (odd number): ");
    scanf("%d", &maskSize);
    
    int inputSize = width * height * sizeof(int);
    int maskSizeBytes = maskSize * maskSize * sizeof(int);
    
    int* h_input = (int*)malloc(inputSize);
    int* h_mask = (int*)malloc(maskSizeBytes);
    int* h_output = (int*)malloc(inputSize);
    
    printf("Enter input array (%dx%d):\n", height, width);
    for (int i = 0; i < width * height; i++) {
        scanf("%d", &h_input[i]);
    }
    
    printf("Enter mask array (%dx%d):\n", maskSize, maskSize);
    for (int i = 0; i < maskSize * maskSize; i++) {
        scanf("%d", &h_mask[i]);
    }
    
    int *d_input, *d_mask, *d_output;
    cudaMalloc((void**)&d_input, inputSize);
    cudaMalloc((void**)&d_mask, maskSizeBytes);
    cudaMalloc((void**)&d_output, inputSize);
    
    cudaMemcpy(d_input, h_input, inputSize, cudaMemcpyHostToDevice);
    cudaMemcpy(d_mask, h_mask, maskSizeBytes, cudaMemcpyHostToDevice);
    
    dim3 threadsPerBlock(16, 16);
    dim3 blocksPerGrid((width + 15) / 16, (height + 15) / 16);
    
    convolution2D<<<blocksPerGrid, threadsPerBlock>>>(d_input, d_mask, d_output, width, height, maskSize);
    
    cudaMemcpy(h_output, d_output, inputSize, cudaMemcpyDeviceToHost);
    
    printf("\nInput Array:\n");
    printMatrix(h_input, height, width);
    
    printf("\nMask Array:\n");
    printMatrix(h_mask, maskSize, maskSize);
    
    printf("\nOutput Array:\n");
    printMatrix(h_output, height, width);
    
    free(h_input);
    free(h_mask);
    free(h_output);
    cudaFree(d_input);
    cudaFree(d_mask);
    cudaFree(d_output);
    
    return 0;
}

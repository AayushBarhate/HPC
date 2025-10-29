#include <stdio.h>
#include <stdlib.h>

#define MAX_MASK_SIZE 256

__constant__ int d_mask[MAX_MASK_SIZE];

__global__ void convolution1D(int* input, int* output, int size, int maskSize) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (idx < size) {
        int sum = 0;
        int halfMask = maskSize / 2;
        
        for (int i = 0; i < maskSize; i++) {
            int inputIdx = idx + i - halfMask;
            if (inputIdx >= 0 && inputIdx < size) {
                sum += input[inputIdx] * d_mask[i];
            }
        }
        output[idx] = sum;
    }
}

int main() {
    int size, maskSize;
    
    printf("Enter input array size: ");
    scanf("%d", &size);
    
    printf("Enter mask size (odd number): ");
    scanf("%d", &maskSize);
    
    int* h_input = (int*)malloc(size * sizeof(int));
    int* h_output = (int*)malloc(size * sizeof(int));
    int* h_mask = (int*)malloc(maskSize * sizeof(int));
    
    printf("Enter input array:\n");
    for (int i = 0; i < size; i++) {
        scanf("%d", &h_input[i]);
    }
    
    printf("Enter mask array:\n");
    for (int i = 0; i < maskSize; i++) {
        scanf("%d", &h_mask[i]);
    }
    
    int *d_input, *d_output;
    cudaMalloc((void**)&d_input, size * sizeof(int));
    cudaMalloc((void**)&d_output, size * sizeof(int));
    
    cudaMemcpy(d_input, h_input, size * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpyToSymbol(d_mask, h_mask, maskSize * sizeof(int));
    
    int threadsPerBlock = 256;
    int blocksPerGrid = (size + threadsPerBlock - 1) / threadsPerBlock;
    
    convolution1D<<<blocksPerGrid, threadsPerBlock>>>(d_input, d_output, size, maskSize);
    
    cudaMemcpy(h_output, d_output, size * sizeof(int), cudaMemcpyDeviceToHost);
    
    printf("\nInput Array:\n");
    for (int i = 0; i < size; i++) {
        printf("%d ", h_input[i]);
    }
    
    printf("\n\nMask Array:\n");
    for (int i = 0; i < maskSize; i++) {
        printf("%d ", h_mask[i]);
    }
    
    printf("\n\nOutput Array:\n");
    for (int i = 0; i < size; i++) {
        printf("%d ", h_output[i]);
    }
    printf("\n");
    
    free(h_input);
    free(h_output);
    free(h_mask);
    cudaFree(d_input);
    cudaFree(d_output);
    
    return 0;
}

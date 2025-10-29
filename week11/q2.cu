#include <stdio.h>
#include <stdlib.h>

#define TILE_SIZE 256
#define MAX_MASK_SIZE 256

__constant__ int d_mask[MAX_MASK_SIZE];

__global__ void tiledConvolution1D(int* input, int* output, int N, int M) {
    __shared__ int tile[TILE_SIZE + MAX_MASK_SIZE];
    
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int tileIdx = threadIdx.x;
    int halfMask = M / 2;
    
    int leftHalo = blockIdx.x * blockDim.x - halfMask + tileIdx;
    if (leftHalo >= 0 && leftHalo < N) {
        tile[tileIdx] = input[leftHalo];
    } else {
        tile[tileIdx] = 0;
    }
    
    if (tileIdx < M - 1) {
        int rightHalo = blockIdx.x * blockDim.x + blockDim.x + tileIdx;
        if (rightHalo < N) {
            tile[blockDim.x + tileIdx] = input[rightHalo];
        } else {
            tile[blockDim.x + tileIdx] = 0;
        }
    }
    
    __syncthreads();
    
    if (idx < N) {
        int sum = 0;
        for (int i = 0; i < M; i++) {
            sum += tile[tileIdx + i] * d_mask[i];
        }
        output[idx] = sum;
    }
}

int main() {
    int N, M;
    
    printf("Enter input array size (N): ");
    scanf("%d", &N);
    
    printf("Enter mask size (M, odd number): ");
    scanf("%d", &M);
    
    int* h_input = (int*)malloc(N * sizeof(int));
    int* h_output = (int*)malloc(N * sizeof(int));
    int* h_mask = (int*)malloc(M * sizeof(int));
    
    printf("Enter input array:\n");
    for (int i = 0; i < N; i++) {
        scanf("%d", &h_input[i]);
    }
    
    printf("Enter mask array:\n");
    for (int i = 0; i < M; i++) {
        scanf("%d", &h_mask[i]);
    }
    
    int *d_input, *d_output;
    cudaMalloc((void**)&d_input, N * sizeof(int));
    cudaMalloc((void**)&d_output, N * sizeof(int));
    
    cudaMemcpy(d_input, h_input, N * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpyToSymbol(d_mask, h_mask, M * sizeof(int));
    
    int threadsPerBlock = TILE_SIZE;
    int blocksPerGrid = (N + threadsPerBlock - 1) / threadsPerBlock;
    
    tiledConvolution1D<<<blocksPerGrid, threadsPerBlock>>>(d_input, d_output, N, M);
    
    cudaMemcpy(h_output, d_output, N * sizeof(int), cudaMemcpyDeviceToHost);
    
    printf("\nInput Array:\n");
    for (int i = 0; i < N; i++) {
        printf("%d ", h_input[i]);
    }
    
    printf("\n\nMask Array:\n");
    for (int i = 0; i < M; i++) {
        printf("%d ", h_mask[i]);
    }
    
    printf("\n\nOutput Array:\n");
    for (int i = 0; i < N; i++) {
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

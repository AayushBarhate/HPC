#include <stdio.h>
#include <stdlib.h>

__global__ void inclusiveScan(int* input, int* output, int n) {
    extern __shared__ int temp[];
    
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (idx < n) {
        temp[tid] = input[idx];
    } else {
        temp[tid] = 0;
    }
    
    __syncthreads();
    
    for (int stride = 1; stride < blockDim.x; stride *= 2) {
        int val = 0;
        if (tid >= stride) {
            val = temp[tid - stride];
        }
        __syncthreads();
        
        if (tid >= stride) {
            temp[tid] += val;
        }
        __syncthreads();
    }
    
    if (idx < n) {
        output[idx] = temp[tid];
    }
}

int main() {
    int n;
    
    printf("Enter array size: ");
    scanf("%d", &n);
    
    int* h_input = (int*)malloc(n * sizeof(int));
    int* h_output = (int*)malloc(n * sizeof(int));
    
    printf("Enter array elements:\n");
    for (int i = 0; i < n; i++) {
        scanf("%d", &h_input[i]);
    }
    
    int *d_input, *d_output;
    cudaMalloc((void**)&d_input, n * sizeof(int));
    cudaMalloc((void**)&d_output, n * sizeof(int));
    
    cudaMemcpy(d_input, h_input, n * sizeof(int), cudaMemcpyHostToDevice);
    
    int threadsPerBlock = 256;
    int blocksPerGrid = (n + threadsPerBlock - 1) / threadsPerBlock;
    int sharedMemSize = threadsPerBlock * sizeof(int);
    
    inclusiveScan<<<blocksPerGrid, threadsPerBlock, sharedMemSize>>>(d_input, d_output, n);
    
    cudaMemcpy(h_output, d_output, n * sizeof(int), cudaMemcpyDeviceToHost);
    
    printf("\nInput Array:\n");
    for (int i = 0; i < n; i++) {
        printf("%d ", h_input[i]);
    }
    
    printf("\n\nInclusive Scan Output:\n");
    for (int i = 0; i < n; i++) {
        printf("%d ", h_output[i]);
    }
    printf("\n");
    
    free(h_input);
    free(h_output);
    cudaFree(d_input);
    cudaFree(d_output);
    
    return 0;
}

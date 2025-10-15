#include <stdio.h>
#include <cuda.h>

#define N 16
#define M 3  

__global__ void convolution1D(const float *input, const float *mask, float *output, int n, int m) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int radius = m / 2; 

    if (idx < n) {
        float sum = 0.0f;
        for (int j = 0; j < m; j++) {
            int k = idx - radius + j;
            if (k >= 0 && k < n) {
                sum += input[k] * mask[j];
            }
        }
        output[idx] = sum;
    }
}

int main() {
    int sizeInput = N * sizeof(float);
    int sizeMask  = M * sizeof(float);

    float h_input[N], h_mask[M], h_output[N];

    for (int i = 0; i < N; i++) h_input[i] = i + 1;  // Example: [1,2,3,...]
    for (int j = 0; j < M; j++) h_mask[j] = 1.0f;    // Example: simple average mask [1,1,1]

    float *d_input, *d_mask, *d_output;
    cudaMalloc(&d_input, sizeInput);
    cudaMalloc(&d_mask, sizeMask);
    cudaMalloc(&d_output, sizeInput);

    cudaMemcpy(d_input, h_input, sizeInput, cudaMemcpyHostToDevice);
    cudaMemcpy(d_mask, h_mask, sizeMask, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (N + threadsPerBlock - 1) / threadsPerBlock;
    convolution1D<<<blocksPerGrid, threadsPerBlock>>>(d_input, d_mask, d_output, N, M);

    cudaMemcpy(h_output, d_output, sizeInput, cudaMemcpyDeviceToHost);

    printf("Input:  ");
    for (int i = 0; i < N; i++) printf("%4.0f ", h_input[i]);
    printf("\nOutput: ");
    for (int i = 0; i < N; i++) printf("%4.0f ", h_output[i]);
    printf("\n");

    cudaFree(d_input); cudaFree(d_mask); cudaFree(d_output);

    return 0;
}

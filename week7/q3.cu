#include <stdio.h>
#include <cuda.h>
#include <math.h>

#define N 16  // number of elements

// CUDA kernel to compute sine of each element
__global__ void computeSine(const float *angles, float *results, int n) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < n) {
        results[idx] = sinf(angles[idx]);
    }
}

int main() {
    int size = N * sizeof(float);

    float h_angles[N], h_results[N];

    for (int i = 0; i < N; i++) {
        h_angles[i] = (3.14159f / 8) * i; 
    }

    float *d_angles, *d_results;
    cudaMalloc(&d_angles, size);
    cudaMalloc(&d_results, size);

    cudaMemcpy(d_angles, h_angles, size, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (N + threadsPerBlock - 1) / threadsPerBlock;

    computeSine<<<blocksPerGrid, threadsPerBlock>>>(d_angles, d_results, N);

    cudaMemcpy(h_results, d_results, size, cudaMemcpyDeviceToHost);

    printf("Angle (rad)   Sine(angle)\n");
    for (int i = 0; i < N; i++) {
        printf("%10.4f   %10.4f\n", h_angles[i], h_results[i]);
    }

    cudaFree(d_angles);
    cudaFree(d_results);

    return 0;
}

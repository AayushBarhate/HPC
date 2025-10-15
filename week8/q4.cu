#include <stdio.h>
#include <stdlib.h>
#include <string.h>

__global__ void reverseStringKernel(const char* d_in, char* d_out, int len) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;

    if (idx < len) {
        d_out[idx] = d_in[len - 1 - idx];
    }
}

int main() {
    char input_str[1024];
    printf("Enter a string: ");
    fgets(input_str, 1024, stdin);
    input_str[strcspn(input_str, "\n")] = 0;

    int str_len = strlen(input_str);
    char* h_out = (char*)malloc(str_len + 1);

    char *d_in, *d_out;
    cudaMalloc((void**)&d_in, str_len);
    cudaMalloc((void**)&d_out, str_len);

    cudaMemcpy(d_in, input_str, str_len, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (str_len + threadsPerBlock - 1) / threadsPerBlock;

    reverseStringKernel<<<blocksPerGrid, threadsPerBlock>>>(d_in, d_out, str_len);

    cudaMemcpy(h_out, d_out, str_len, cudaMemcpyDeviceToHost);
    h_out[str_len] = '\0';

    printf("Reversed string: %s\n", h_out);

    cudaFree(d_in);
    cudaFree(d_out);
    free(h_out);

    return 0;
}

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

__global__ void repeatString(const char* d_in, char* d_out, int len, int n) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < n) {
        int start_pos = idx * len;
        for (int i = 0; i < len; ++i) {
            d_out[start_pos + i] = d_in[i];
        }
    }
}

int main() {
    char s[256];
    int n;

    printf("Enter a string: ");
    fgets(s, 256, stdin);
    s[strcspn(s, "\n")] = 0;
    
    printf("Enter the number of repetitions: ");
    scanf("%d", &n);

    int len = strlen(s);
    int total_len = len * n;
    char* h_out = (char*)malloc(total_len + 1);

    char *d_in, *d_out;
    cudaMalloc((void**)&d_in, len);
    cudaMalloc((void**)&d_out, total_len);

    cudaMemcpy(d_in, s, len, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (n + threadsPerBlock - 1) / threadsPerBlock;

    repeatString<<<blocksPerGrid, threadsPerBlock>>>(d_in, d_out, len, n);

    cudaMemcpy(h_out, d_out, total_len, cudaMemcpyDeviceToHost);
    h_out[total_len] = '\0';

    printf("Output String: %s\n", h_out);

    cudaFree(d_in);
    cudaFree(d_out);
    free(h_out);

    return 0;
}

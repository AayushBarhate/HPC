#include <iostream>
#include <string>
#include <vector>

__global__ void reverseStringKernel(const char* d_in, char* d_out, int len) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;

    if (idx < len) {
        d_out[idx] = d_in[len - 1 - idx];
    }
}

int main() {
    std::string input_str;
    std::cout << "Enter a string: ";
    std::getline(std::cin, input_str);

    int str_len = input_str.length();
    char* h_out = new char[str_len + 1];

    char *d_in, *d_out;
    cudaMalloc((void**)&d_in, str_len);
    cudaMalloc((void**)&d_out, str_len);

    cudaMemcpy(d_in, input_str.c_str(), str_len, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (str_len + threadsPerBlock - 1) / threadsPerBlock;

    reverseStringKernel<<<blocksPerGrid, threadsPerBlock>>>(d_in, d_out, str_len);

    cudaMemcpy(h_out, d_out, str_len, cudaMemcpyDeviceToHost);
    h_out[str_len] = '\0';

    std::cout << "Reversed string: " << h_out << std::endl;

    cudaFree(d_in);
    cudaFree(d_out);
    delete[] h_out;

    return 0;
}

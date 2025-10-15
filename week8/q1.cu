#include <iostream>
#include <string>
#include <vector>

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
    std::string s;
    int n;

    std::cout << "Enter a string: ";
    std::getline(std::cin, s);
    std::cout << "Enter the number of repetitions: ";
    std::cin >> n;

    int len = s.length();
    int total_len = len * n;
    char* h_out = new char[total_len + 1];

    char *d_in, *d_out;
    cudaMalloc((void**)&d_in, len);
    cudaMalloc((void**)&d_out, total_len);

    cudaMemcpy(d_in, s.c_str(), len, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (n + threadsPerBlock - 1) / threadsPerBlock;

    repeatString<<<blocksPerGrid, threadsPerBlock>>>(d_in, d_out, len, n);

    cudaMemcpy(h_out, d_out, total_len, cudaMemcpyDeviceToHost);
    h_out[total_len] = '\0';

    std::cout << "Output String: " << h_out << std::endl;

    cudaFree(d_in);
    cudaFree(d_out);
    delete[] h_out;

    return 0;
}

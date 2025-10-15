#include <iostream>
#include <string>
#include <vector>
#include <sstream>

__global__ void reverseWordsKernel(const char* d_in, char* d_out, const int* d_word_starts, const int* d_word_lengths, int num_words) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;

    if (idx < num_words) {
        int start = d_word_starts[idx];
        int len = d_word_lengths[idx];

        for (int i = 0; i < len; ++i) {
            d_out[start + i] = d_in[start + len - 1 - i];
        }
    }
}

int main() {
    std::string input_str;
    std::cout << "Enter a string: ";
    std::getline(std::cin, input_str);

    std::vector<int> h_word_starts;
    std::vector<int> h_word_lengths;
    
    std::string temp_str = input_str;
    int current_pos = 0;
    while(current_pos < temp_str.length()){
        size_t word_start = temp_str.find_first_not_of(' ', current_pos);
        if(word_start == std::string::npos) break;
        size_t word_end = temp_str.find_first_of(' ', word_start);
        if(word_end == std::string::npos) word_end = temp_str.length();
        
        h_word_starts.push_back(word_start);
        h_word_lengths.push_back(word_end - word_start);
        current_pos = word_end;
    }

    int num_words = h_word_starts.size();
    int str_len = input_str.length();

    char* h_out = new char[str_len + 1];
    input_str.copy(h_out, str_len);
    h_out[str_len] = '\0';

    char *d_in, *d_out;
    int *d_word_starts, *d_word_lengths;

    cudaMalloc((void**)&d_in, str_len);
    cudaMalloc((void**)&d_out, str_len);
    cudaMalloc((void**)&d_word_starts, num_words * sizeof(int));
    cudaMalloc((void**)&d_word_lengths, num_words * sizeof(int));

    cudaMemcpy(d_in, input_str.c_str(), str_len, cudaMemcpyHostToDevice);
    cudaMemcpy(d_out, h_out, str_len, cudaMemcpyHostToDevice);
    cudaMemcpy(d_word_starts, h_word_starts.data(), num_words * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(d_word_lengths, h_word_lengths.data(), num_words * sizeof(int), cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (num_words + threadsPerBlock - 1) / threadsPerBlock;

    reverseWordsKernel<<<blocksPerGrid, threadsPerBlock>>>(d_in, d_out, d_word_starts, d_word_lengths, num_words);

    cudaMemcpy(h_out, d_out, str_len, cudaMemcpyDeviceToHost);

    std::cout << "Reversed words string: " << h_out << std::endl;

    cudaFree(d_in);
    cudaFree(d_out);
    cudaFree(d_word_starts);
    cudaFree(d_word_lengths);
    delete[] h_out;

    return 0;
}

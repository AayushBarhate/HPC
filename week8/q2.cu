#include <stdio.h>
#include <stdlib.h>
#include <string.h>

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
    char input_str[1024];
    printf("Enter a string: ");
    fgets(input_str, 1024, stdin);
    input_str[strcspn(input_str, "\n")] = 0;

    int h_word_starts[100], h_word_lengths[100];
    int num_words = 0;
    
    int str_len = strlen(input_str);
    int current_pos = 0;
    
    while(current_pos < str_len) {
        while(current_pos < str_len && input_str[current_pos] == ' ') current_pos++;
        if(current_pos >= str_len) break;
        
        int word_start = current_pos;
        
        while(current_pos < str_len && input_str[current_pos] != ' ') current_pos++;
        int word_end = current_pos;
        
        h_word_starts[num_words] = word_start;
        h_word_lengths[num_words] = word_end - word_start;
        num_words++;
    }

    char* h_out = (char*)malloc(str_len + 1);
    memcpy(h_out, input_str, str_len + 1);

    char *d_in, *d_out;
    int *d_word_starts, *d_word_lengths;

    cudaMalloc((void**)&d_in, str_len);
    cudaMalloc((void**)&d_out, str_len);
    cudaMalloc((void**)&d_word_starts, num_words * sizeof(int));
    cudaMalloc((void**)&d_word_lengths, num_words * sizeof(int));

    cudaMemcpy(d_in, input_str, str_len, cudaMemcpyHostToDevice);
    cudaMemcpy(d_out, h_out, str_len, cudaMemcpyHostToDevice);
    cudaMemcpy(d_word_starts, h_word_starts, num_words * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(d_word_lengths, h_word_lengths, num_words * sizeof(int), cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (num_words + threadsPerBlock - 1) / threadsPerBlock;

    reverseWordsKernel<<<blocksPerGrid, threadsPerBlock>>>(d_in, d_out, d_word_starts, d_word_lengths, num_words);

    cudaMemcpy(h_out, d_out, str_len, cudaMemcpyDeviceToHost);

    printf("Reversed words string: %s\n", h_out);

    cudaFree(d_in);
    cudaFree(d_out);
    cudaFree(d_word_starts);
    cudaFree(d_word_lengths);
    free(h_out);

    return 0;
}

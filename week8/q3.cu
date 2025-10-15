#include <iostream>
#include <string>
#include <vector>

__global__ void countOccurrences(const char* sentence, int sentence_len, const char* word, int word_len, int* count) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;

    if (idx <= sentence_len - word_len) {
        bool match = true;
        for (int i = 0; i < word_len; ++i) {
            if (sentence[idx + i] != word[i]) {
                match = false;
                break;
            }
        }

        if (match) {
            atomicAdd(count, 1);
        }
    }
}

int main() {
    std::string sentence;
    std::string word;

    std::cout << "Enter the sentence: ";
    std::getline(std::cin, sentence);

    std::cout << "Enter the word to count: ";
    std::cin >> word;

    int sentence_len = sentence.length();
    int word_len = word.length();

    char *d_sentence, *d_word;
    int *d_count;

    cudaMalloc((void**)&d_sentence, sentence_len);
    cudaMalloc((void**)&d_word, word_len);
    cudaMalloc((void**)&d_count, sizeof(int));

    cudaMemcpy(d_sentence, sentence.c_str(), sentence_len, cudaMemcpyHostToDevice);
    cudaMemcpy(d_word, word.c_str(), word_len, cudaMemcpyHostToDevice);
    cudaMemset(d_count, 0, sizeof(int));

    int num_threads = sentence_len - word_len + 1;
    if (num_threads > 0) {
        int threadsPerBlock = 256;
        int blocksPerGrid = (num_threads + threadsPerBlock - 1) / threadsPerBlock;
        countOccurrences<<<blocksPerGrid, threadsPerBlock>>>(d_sentence, sentence_len, d_word, word_len, d_count);
    }

    int h_count = 0;
    cudaMemcpy(&h_count, d_count, sizeof(int), cudaMemcpyDeviceToHost);

    std::cout << "The word '" << word << "' is repeated " << h_count << " times." << std::endl;

    cudaFree(d_sentence);
    cudaFree(d_word);
    cudaFree(d_count);

    return 0;
}

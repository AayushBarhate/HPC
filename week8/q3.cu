#include <stdio.h>
#include <stdlib.h>
#include <string.h>

__global__ void countOccurrences(const char* sentence, int sentence_len, const char* word, int word_len, int* count) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;

    if (idx <= sentence_len - word_len) {
        int match = 1;
        for (int i = 0; i < word_len; ++i) {
            if (sentence[idx + i] != word[i]) {
                match = 0;
                break;
            }
        }

        if (match) {
            atomicAdd(count, 1);
        }
    }
}

int main() {
    char sentence[1024];
    char word[256];

    printf("Enter the sentence: ");
    fgets(sentence, 1024, stdin);
    sentence[strcspn(sentence, "\n")] = 0;

    printf("Enter the word to count: ");
    scanf("%255s", word);

    int sentence_len = strlen(sentence);
    int word_len = strlen(word);

    char *d_sentence, *d_word;
    int *d_count;

    cudaMalloc((void**)&d_sentence, sentence_len);
    cudaMalloc((void**)&d_word, word_len);
    cudaMalloc((void**)&d_count, sizeof(int));

    cudaMemcpy(d_sentence, sentence, sentence_len, cudaMemcpyHostToDevice);
    cudaMemcpy(d_word, word, word_len, cudaMemcpyHostToDevice);
    cudaMemset(d_count, 0, sizeof(int));

    int num_threads = sentence_len - word_len + 1;
    if (num_threads > 0) {
        int threadsPerBlock = 256;
        int blocksPerGrid = (num_threads + threadsPerBlock - 1) / threadsPerBlock;
        countOccurrences<<<blocksPerGrid, threadsPerBlock>>>(d_sentence, sentence_len, d_word, word_len, d_count);
    }

    int h_count = 0;
    cudaMemcpy(&h_count, d_count, sizeof(int), cudaMemcpyDeviceToHost);

    printf("The word '%s' is repeated %d times.\n", word, h_count);

    cudaFree(d_sentence);
    cudaFree(d_word);
    cudaFree(d_count);

    return 0;
}

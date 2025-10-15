__kernel void complement_matrix(__global const int *A, __global int *B, const int M, const int N) {
    int col = get_global_id(0);
    int row = get_global_id(1);

    if (row < M && col < N) {
        int index = row * N + col;
        if (row > 0 && row < M - 1 && col > 0 && col < N - 1) {
            B[index] = ~A[index];
        } else {
            B[index] = A[index];
        }
    }
}

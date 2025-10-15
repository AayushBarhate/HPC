__kernel void complement_matrix(__global const int *A, __global int *B, const int M, const int N) {
    int col = get_global_id(0);
    int row = get_global_id(1);

    if (row < M && col < N) {
        int index = row * N + col;

        // Check if it is a non-border element
        if (row > 0 && row < M - 1 && col > 0 && col < N - 1) {
            // It's a non-border element, so compute 1's complement
            B[index] = ~A[index];
        } else {
            // It's a border element, so copy it as is
            B[index] = A[index];
        }
    }
}

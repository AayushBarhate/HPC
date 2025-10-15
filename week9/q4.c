#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef __APPLE__
#include <OpenCL/cl.h>
#else
#include <CL/cl.h>
#endif

void printMatrix(const int* matrix, int M, int N) {
    for (int i = 0; i < M; ++i) {
        for (int j = 0; j < N; ++j) {
            printf("%d\t", matrix[i * N + j]);
        }
        printf("\n");
    }
}

int main() {
    int M, N;
    printf("Enter the number of rows (M): ");
    scanf("%d", &M);
    printf("Enter the number of columns (N): ");
    scanf("%d", &N);

    int* h_A = (int*)malloc(M * N * sizeof(int));
    int* h_B = (int*)malloc(M * N * sizeof(int));
    
    printf("Enter the matrix elements (%d values):\n", M * N);
    for (int i = 0; i < M * N; ++i) {
        scanf("%d", &h_A[i]);
    }

    printf("\nOriginal Matrix A:\n");
    printMatrix(h_A, M, N);

    cl_int err;

    cl_platform_id platform;
    clGetPlatformIDs(1, &platform, NULL);

    cl_device_id device;
    err = clGetDeviceIDs(platform, CL_DEVICE_TYPE_GPU, 1, &device, NULL);
    if (err != CL_SUCCESS) {
        printf("Error: Failed to locate a GPU device.\n");
        return EXIT_FAILURE;
    }

    cl_context context = clCreateContext(NULL, 1, &device, NULL, NULL, &err);
    cl_command_queue queue = clCreateCommandQueue(context, device, 0, &err);

    FILE* kernelFile = fopen("kernel.cl", "r");
    if (!kernelFile) {
        printf("Error: Could not open kernel file 'kernel.cl'.\n");
        return EXIT_FAILURE;
    }
    
    fseek(kernelFile, 0, SEEK_END);
    size_t kernelSourceSize = ftell(kernelFile);
    rewind(kernelFile);
    
    char* kernelSourcePtr = (char*)malloc(kernelSourceSize + 1);
    fread(kernelSourcePtr, 1, kernelSourceSize, kernelFile);
    kernelSourcePtr[kernelSourceSize] = '\0';
    fclose(kernelFile);

    cl_program program = clCreateProgramWithSource(context, 1, (const char**)&kernelSourcePtr, &kernelSourceSize, &err);
    err = clBuildProgram(program, 1, &device, NULL, NULL, NULL);
    if (err != CL_SUCCESS) {
        printf("Error: Failed to build program.\n");
        size_t log_size;
        clGetProgramBuildInfo(program, device, CL_PROGRAM_BUILD_LOG, 0, NULL, &log_size);
        char* log = (char*)malloc(log_size);
        clGetProgramBuildInfo(program, device, CL_PROGRAM_BUILD_LOG, log_size, log, NULL);
        printf("%s\n", log);
        free(log);
        return EXIT_FAILURE;
    }

    cl_kernel kernel = clCreateKernel(program, "complement_matrix", &err);
    if (!kernel || err != CL_SUCCESS) {
        printf("Error: Failed to create kernel.\n");
        return EXIT_FAILURE;
    }

    size_t size = M * N * sizeof(int);
    cl_mem d_A = clCreateBuffer(context, CL_MEM_READ_ONLY, size, NULL, &err);
    cl_mem d_B = clCreateBuffer(context, CL_MEM_WRITE_ONLY, size, NULL, &err);

    clEnqueueWriteBuffer(queue, d_A, CL_TRUE, 0, size, h_A, 0, NULL, NULL);

    clSetKernelArg(kernel, 0, sizeof(cl_mem), &d_A);
    clSetKernelArg(kernel, 1, sizeof(cl_mem), &d_B);
    clSetKernelArg(kernel, 2, sizeof(int), &M);
    clSetKernelArg(kernel, 3, sizeof(int), &N);

    size_t globalSize[2] = { (size_t)N, (size_t)M };
    clEnqueueNDRangeKernel(queue, kernel, 2, NULL, globalSize, NULL, 0, NULL, NULL);
    clFinish(queue);

    clEnqueueReadBuffer(queue, d_B, CL_TRUE, 0, size, h_B, 0, NULL, NULL);

    printf("\nModified Matrix B:\n");
    printMatrix(h_B, M, N);

    clReleaseMemObject(d_A);
    clReleaseMemObject(d_B);
    clReleaseKernel(kernel);
    clReleaseProgram(program);
    clReleaseCommandQueue(queue);
    clReleaseContext(context);
    
    free(h_A);
    free(h_B);
    free(kernelSourcePtr);

    return 0;
}

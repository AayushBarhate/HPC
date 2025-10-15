#include <iostream>
#include <vector>
#include <fstream>
#include <string>

#ifdef __APPLE__
#include <OpenCL/cl.h>
#else
#include <CL/cl.h>
#endif

void printMatrix(const std::vector<int>& matrix, int M, int N) {
    for (int i = 0; i < M; ++i) {
        for (int j = 0; j < N; ++j) {
            std::cout << matrix[i * N + j] << "\t";
        }
        std::cout << std::endl;
    }
}

int main() {
    int M, N;
    std::cout << "Enter the number of rows (M): ";
    std::cin >> M;
    std::cout << "Enter the number of columns (N): ";
    std::cin >> N;

    std::vector<int> h_A(M * N);
    std::vector<int> h_B(M * N);
    std::cout << "Enter the matrix elements (" << M * N << " values):" << std::endl;
    for (int i = 0; i < M * N; ++i) {
        std::cin >> h_A[i];
    }

    std::cout << "\nOriginal Matrix A:" << std::endl;
    printMatrix(h_A, M, N);

    cl_int err;

    cl_platform_id platform;
    clGetPlatformIDs(1, &platform, NULL);

    cl_device_id device;
    err = clGetDeviceIDs(platform, CL_DEVICE_TYPE_GPU, 1, &device, NULL);
    if (err != CL_SUCCESS) {
        std::cerr << "Error: Failed to locate a GPU device." << std::endl;
        return EXIT_FAILURE;
    }

    cl_context context = clCreateContext(NULL, 1, &device, NULL, NULL, &err);
    cl_command_queue queue = clCreateCommandQueue(context, device, 0, &err);

    std::ifstream kernelFile("kernel.cl");
    if (!kernelFile.is_open()) {
        std::cerr << "Error: Could not open kernel file 'kernel.cl'." << std::endl;
        return EXIT_FAILURE;
    }
    std::string kernelSource(std::istreambuf_iterator<char>(kernelFile), (std::istreambuf_iterator<char>()));
    const char* kernelSourcePtr = kernelSource.c_str();
    size_t kernelSourceSize = kernelSource.size();

    cl_program program = clCreateProgramWithSource(context, 1, &kernelSourcePtr, &kernelSourceSize, &err);
    err = clBuildProgram(program, 1, &device, NULL, NULL, NULL);
    if (err != CL_SUCCESS) {
        std::cerr << "Error: Failed to build program." << std::endl;
        // Optional: Get build log
        size_t log_size;
        clGetProgramBuildInfo(program, device, CL_PROGRAM_BUILD_LOG, 0, NULL, &log_size);
        std::vector<char> log(log_size);
        clGetProgramBuildInfo(program, device, CL_PROGRAM_BUILD_LOG, log_size, log.data(), NULL);
        std::cerr << log.data() << std::endl;
        return EXIT_FAILURE;
    }

    cl_kernel kernel = clCreateKernel(program, "complement_matrix", &err);
    if (!kernel || err != CL_SUCCESS) {
        std::cerr << "Error: Failed to create kernel." << std::endl;
        return EXIT_FAILURE;
    }

    size_t size = M * N * sizeof(int);
    cl_mem d_A = clCreateBuffer(context, CL_MEM_READ_ONLY, size, NULL, &err);
    cl_mem d_B = clCreateBuffer(context, CL_MEM_WRITE_ONLY, size, NULL, &err);

    clEnqueueWriteBuffer(queue, d_A, CL_TRUE, 0, size, h_A.data(), 0, NULL, NULL);

    clSetKernelArg(kernel, 0, sizeof(cl_mem), &d_A);
    clSetKernelArg(kernel, 1, sizeof(cl_mem), &d_B);
    clSetKernelArg(kernel, 2, sizeof(int), &M);
    clSetKernelArg(kernel, 3, sizeof(int), &N);

    size_t globalSize[2] = { (size_t)N, (size_t)M };
    clEnqueueNDRangeKernel(queue, kernel, 2, NULL, globalSize, NULL, 0, NULL, NULL);
    clFinish(queue);

    clEnqueueReadBuffer(queue, d_B, CL_TRUE, 0, size, h_B.data(), 0, NULL, NULL);

    std::cout << "\nModified Matrix B:" << std::endl;
    printMatrix(h_B, M, N);

    clReleaseMemObject(d_A);
    clReleaseMemObject(d_B);
    clReleaseKernel(kernel);
    clReleaseProgram(program);
    clReleaseCommandQueue(queue);
    clReleaseContext(context);

    return 0;
}

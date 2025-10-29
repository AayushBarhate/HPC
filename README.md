# HPC - High Performance Computing Lab

This repository contains implementations of various High Performance Computing (HPC) concepts and exercises organized by weeks.

## Table of Contents

- [Week 1 - OpenMP Basics](#week-1---openmp-basics)
- [Week 2 - OpenMP Advanced](#week-2---openmp-advanced)
- [Week 3 - OpenMP Synchronization](#week-3---openmp-synchronization)
- [Week 4 - OpenMP Performance](#week-4---openmp-performance)
- [Week 5 - MPI Basics](#week-5---mpi-basics)
- [Week 6 - MPI Advanced](#week-6---mpi-advanced)
- [Week 7 - CUDA Introduction](#week-7---cuda-introduction)
- [Week 8 - CUDA Advanced](#week-8---cuda-advanced)
- [Week 9 - CUDA and OpenCL](#week-9---cuda-and-opencl)
- [Week 10 - CUDA Matrix Operations](#week-10---cuda-matrix-operations)
- [Week 11 - CUDA Optimization Techniques](#week-11---cuda-optimization-techniques)

## Week 1 - OpenMP Basics

- [Q1: Reverse Digits using OpenMP Parallel For](week1/q1.c)
- [Q2: Arithmetic Operations using OpenMP Sections](week1/q2.c)
- [Q3: Array Operations](week1/q3.c)
- [Q4: Matrix Multiplication](week1/q4.c)
- [Q5: Vector Addition](week1/q5.c)
- [Q6: Matrix Addition](week1/q6.c)
- [Q7: Finding Min/Max in Array](week1/q7.c)

[Week 1 Lab PDF](week1/week1HPCL.pdf)

## Week 2 - OpenMP Advanced

- [Q1: Task Parallelism](week2/q1.c)
- [Q2: Loop Scheduling](week2/q2.c)
- [Q3: Nested Parallelism](week2/q3.c)
- [Q4: Reduction Operations](week2/q4.c)
- [Q5: Thread Synchronization](week2/q5.c)
- [Q6: Work Sharing Constructs](week2/q6.c)
- [Q7: Performance Measurement](week2/q7.c)

[Week 2 Lab PDF](week2/weel2_HPC.pdf)

## Week 3 - OpenMP Synchronization

- [Q1: Critical Sections](week3/q1.c)
- [Q2: Atomic Operations](week3/q2.c)
- [Q3: Locks and Barriers](week3/q3.c)
- [Q4: Producer-Consumer Problem](week3/q4.c)
- [Q5: Thread Private Data](week3/q5.c)
- [Q6: Ordered Sections](week3/q6.c)

## Week 4 - OpenMP Performance

- [Q1: Cache Optimization](week4/q1.c)
- [Q2: False Sharing](week4/q2.c)
- [Q3: Loop Tiling](week4/q3.c)
- [Q4: Performance Analysis](week4/q4.c)

## Week 5 - MPI Basics

- [Q1: MPI Hello World](week5/q1.c)
- [Q2: Point-to-Point Communication](week5/q2.c)
- [Q3: Collective Communications](week5/q3.c)
- [Q4: Scatter/Gather Operations](week5/q4.c)
- [Q5: Broadcast/Reduce Operations](week5/q5.c)

## Week 6 - MPI Advanced

- [Q1: Derived Datatypes](week6/q1.c)
- [Q2: Virtual Topologies](week6/q2.c)
- [Q3: Non-Blocking Communication](week6/q3.c)
- [Q4: Group Operations](week6/q4.c)
- [Q5: Hybrid MPI/OpenMP](week6/q5.c)

## Week 7 - CUDA Introduction

- [Q1: Vector Addition](week7/q1.cu)
- [Q2: Matrix Multiplication](week7/q2.cu)
- [Q3: Parallel Reduction](week7/q3.cu)

## Week 8 - CUDA Advanced

- [Q1: Shared Memory](week8/q1.cu)
- [Q2: Memory Coalescing](week8/q2.cu)
- [Q3: Stream Processing](week8/q3.cu)
- [Q4: Dynamic Parallelism](week8/q4.cu)

## Week 9 - CUDA and OpenCL

- [Q1: Matrix Power Operation (CUDA)](week9/q1.cu) - Raises each matrix element to a power based on its row number
- [Q2: Matrix Addition Kernels (CUDA)](week9/q2.cu) - Three different CUDA implementations for matrix addition
- [Q3: Matrix Multiplication Kernels (CUDA)](week9/q3.cu) - Three different CUDA implementations for matrix multiplication
- [Q4: Matrix Complement (OpenCL)](week9/q4.c) - Uses OpenCL to compute complement of non-border elements in a matrix
- [OpenCL Kernel](week9/kernel.cl) - OpenCL kernel for matrix complement operation

## Week 10 - CUDA Matrix Operations

- [Q1: Matrix Multiplication with 2D Grid and 2D Block](week10/q1.cu) - Parallel matrix multiplication using 2D thread organization
- [Q2: 2D Convolution](week10/q2.cu) - 2D convolution operation with mask kernel
- [Q3: Sparse Matrix-Vector Multiplication (CSR)](week10/q3.cu) - Sparse matrix multiplication using Compressed Sparse Row format

## Week 11 - CUDA Optimization Techniques

- [Q1: 1D Convolution with Constant Memory](week11/q1.cu) - Optimized convolution using constant memory for mask
- [Q2: Tiled 1D Convolution](week11/q2.cu) - High-performance convolution using shared memory tiling
- [Q3: Inclusive Scan Algorithm](week11/q3.cu) - Parallel prefix sum implementation

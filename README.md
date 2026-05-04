# Scalable Thread Management Library (ThreadMaster)

## Project Mission
Develop a high-performance, scalable thread management framework in C/C++ for operating systems and high-performance computing applications that supports efficient creation, synchronization, scheduling, execution, and safe termination of thousands of concurrent threads.

## Features
- **Thread Management**: Lifecycle APIs (create, join, exit, suspend, resume).
- **Scheduling**: Round-Robin and Priority-based scheduling simulation.
- **Synchronization**: Mutexes, Semaphores, Reader-Writer Locks with basic deadlock prevention.
- **Thread Pool**: Highly optimized, pre-created worker pool for reducing overhead of task creation.
- **Benchmarking**: Performance testing for 10k+ threads and threadpool efficiency.

## Tech Stack
- C / POSIX Threads (pthreads)
- GCC / Makefile
- Linux / Ubuntu Environment

## Building the Project
```bash
make clean
make
```

On Windows, this repository does not build out of the box unless you have a GCC-compatible toolchain with `pthread` support or WSL installed. For the local project site and demo pages on this machine, use:

```powershell
powershell -ExecutionPolicy Bypass -File .\start.ps1
```

## Running Tests
Basic functionality test:
```bash
./bin/main
```
Stress test & benchmarks (10,000 threads):
```bash
./bin/stress_test
```

If you are using Windows with a compatible GCC toolchain, you can also build the binaries with:

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

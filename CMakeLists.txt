cmake_minimum_required(VERSION 3.10)
project(image_processor)

# Compile our C++ file into a shared library
add_library(
    image_processor
    SHARED
    src/processing/image_processor.cpp
)
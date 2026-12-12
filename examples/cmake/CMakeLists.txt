cmake_minimum_required(VERSION 3.24)
project(example LANGUAGES CXX)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

add_executable(example src/main.cpp)
target_compile_features(example PRIVATE cxx_std_23)
set_target_properties(example PROPERTIES CXX_EXTENSIONS OFF)

target_compile_options(example PRIVATE
    "$<$<CXX_COMPILER_ID:AppleClang,Clang,GNU>:-Wall;-Wextra;-pedantic-errors>"
    "$<$<AND:$<CONFIG:Debug>,$<CXX_COMPILER_ID:AppleClang,Clang,GNU>>:-Werror>"
    "$<$<CXX_COMPILER_ID:MSVC>:/W4;/WX;/permissive->"
)

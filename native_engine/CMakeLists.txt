cmake_minimum_required(VERSION 3.18)
project(nexora_llama_bridge LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Optional: link against a vendored llama.cpp checkout when present.
option(NEXORA_USE_LLAMA_CPP "Link against local llama.cpp source tree" OFF)

add_library(nexora_llama_bridge SHARED
    nexora_llama_bridge.cpp
)

if(NEXORA_USE_LLAMA_CPP AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/llama.cpp/CMakeLists.txt")
    add_subdirectory(llama.cpp)
    target_compile_definitions(nexora_llama_bridge PRIVATE NEXORA_HAS_LLAMA_CPP=1)
    target_link_libraries(nexora_llama_bridge PRIVATE llama)
endif()

if(ANDROID)
    find_library(log-lib log)
    target_link_libraries(nexora_llama_bridge PRIVATE ${log-lib})
endif()

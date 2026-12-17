# Install script for directory: /Users/myangupta/Documents/New project/tmp/llama.cpp/ggml

# Set the install prefix
if(NOT DEFINED CMAKE_INSTALL_PREFIX)
  set(CMAKE_INSTALL_PREFIX "/usr/local")
endif()
string(REGEX REPLACE "/$" "" CMAKE_INSTALL_PREFIX "${CMAKE_INSTALL_PREFIX}")

# Set the install configuration name.
if(NOT DEFINED CMAKE_INSTALL_CONFIG_NAME)
  if(BUILD_TYPE)
    string(REGEX REPLACE "^[^A-Za-z0-9_]+" ""
           CMAKE_INSTALL_CONFIG_NAME "${BUILD_TYPE}")
  else()
    set(CMAKE_INSTALL_CONFIG_NAME "Debug")
  endif()
  message(STATUS "Install configuration: \"${CMAKE_INSTALL_CONFIG_NAME}\"")
endif()

# Set the component getting installed.
if(NOT CMAKE_INSTALL_COMPONENT)
  if(COMPONENT)
    message(STATUS "Install component: \"${COMPONENT}\"")
    set(CMAKE_INSTALL_COMPONENT "${COMPONENT}")
  else()
    set(CMAKE_INSTALL_COMPONENT)
  endif()
endif()

# Is this installation the result of a crosscompile?
if(NOT DEFINED CMAKE_CROSSCOMPILING)
  set(CMAKE_CROSSCOMPILING "FALSE")
endif()

# Set path to fallback-tool for dependency-resolution.
if(NOT DEFINED CMAKE_OBJDUMP)
  set(CMAKE_OBJDUMP "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/objdump")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/ggml/src/cmake_install.cmake")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE SHARED_LIBRARY FILES
    "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/bin/libggml.0.26.0.dylib"
    "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/bin/libggml.0.dylib"
    )
  foreach(file
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libggml.0.26.0.dylib"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libggml.0.dylib"
      )
    if(EXISTS "${file}" AND
       NOT IS_SYMLINK "${file}")
      execute_process(COMMAND /usr/bin/install_name_tool
        -delete_rpath "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/bin"
        "${file}")
      if(CMAKE_INSTALL_DO_STRIP)
        execute_process(COMMAND "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/strip" -x "${file}")
      endif()
    endif()
  endforeach()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE SHARED_LIBRARY FILES "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/bin/libggml.dylib")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/include" TYPE FILE FILES
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-cpu.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-alloc.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-backend.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-blas.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-cann.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-cpp.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-cuda.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-opt.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-metal.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-rpc.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-virtgpu.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-sycl.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-vulkan.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-webgpu.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-zendnn.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/ggml-openvino.h"
    "/Users/myangupta/Documents/New project/tmp/llama.cpp/ggml/include/gguf.h"
    )
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE SHARED_LIBRARY FILES
    "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/bin/libggml-base.0.26.0.dylib"
    "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/bin/libggml-base.0.dylib"
    )
  foreach(file
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libggml-base.0.26.0.dylib"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libggml-base.0.dylib"
      )
    if(EXISTS "${file}" AND
       NOT IS_SYMLINK "${file}")
      if(CMAKE_INSTALL_DO_STRIP)
        execute_process(COMMAND "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/strip" -x "${file}")
      endif()
    endif()
  endforeach()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE SHARED_LIBRARY FILES "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/bin/libggml-base.dylib")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib/cmake/ggml" TYPE FILE FILES
    "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/ggml/ggml-config.cmake"
    "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/ggml/ggml-config-version.cmake"
    )
endif()

string(REPLACE ";" "\n" CMAKE_INSTALL_MANIFEST_CONTENT
       "${CMAKE_INSTALL_MANIFEST_FILES}")
if(CMAKE_INSTALL_LOCAL_ONLY)
  file(WRITE "/Users/myangupta/Downloads/CSCI5980-2/final/build/asan-ubsan/ggml/install_local_manifest.txt"
     "${CMAKE_INSTALL_MANIFEST_CONTENT}")
endif()

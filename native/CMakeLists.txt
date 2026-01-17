cmake_minimum_required(VERSION 3.10)
project(gui4cj_native C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# Find required packages
find_package(glfw3 QUIET)
find_package(OpenGL REQUIRED)
find_package(PNG REQUIRED)

# If GLFW not found via CMake, try pkg-config
if(NOT glfw3_FOUND)
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(GLFW3 REQUIRED glfw3)
endif()

# Source files
set(SOURCES
    gui4cj_native.c
)

# Header files
set(HEADERS
    gui4cj_native.h
    glad/glad.h
    stb_image.h
    stb_truetype.h
)

# Create shared library
add_library(gui4cj_native SHARED ${SOURCES} ${HEADERS})

# Include directories
target_include_directories(gui4cj_native PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/glad
    ${OPENGL_INCLUDE_DIRS}
    ${PNG_INCLUDE_DIRS}
)

if(glfw3_FOUND)
    target_include_directories(gui4cj_native PRIVATE ${glfw3_INCLUDE_DIRS})
else()
    target_include_directories(gui4cj_native PRIVATE ${GLFW3_INCLUDE_DIRS})
endif()

# Link libraries
if(glfw3_FOUND)
    target_link_libraries(gui4cj_native PRIVATE
        glfw
        ${OPENGL_LIBRARIES}
        ${PNG_LIBRARIES}
        m
    )
else()
    target_link_libraries(gui4cj_native PRIVATE
        ${GLFW3_LIBRARIES}
        ${OPENGL_LIBRARIES}
        ${PNG_LIBRARIES}
        m
    )
endif()

# Platform specific settings
if(APPLE)
    target_link_libraries(gui4cj_native PRIVATE
        "-framework Cocoa"
        "-framework IOKit"
        "-framework CoreVideo"
    )
elseif(WIN32)
    target_link_libraries(gui4cj_native PRIVATE
        gdi32
        user32
        kernel32
    )
elseif(UNIX)
    target_link_libraries(gui4cj_native PRIVATE
        X11
        pthread
        dl
    )
endif()

# Install rules
install(TARGETS gui4cj_native
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
    RUNTIME DESTINATION bin
)

install(FILES gui4cj_native.h DESTINATION include)

# Output library name without prefix for easier loading
set_target_properties(gui4cj_native PROPERTIES
    PREFIX ""
    OUTPUT_NAME "libgui4cj_native"
)

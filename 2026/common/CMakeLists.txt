add_library(common STATIC
    FileUtils.cpp
    FileUtils.h
)

target_include_directories(common PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
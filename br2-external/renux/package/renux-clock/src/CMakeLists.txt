cmake_minimum_required(VERSION 3.21)
project(renux-clock VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Widgets)

add_executable(renux-clock main.cpp)
target_link_libraries(renux-clock PRIVATE Qt6::Widgets)

install(TARGETS renux-clock RUNTIME DESTINATION bin)

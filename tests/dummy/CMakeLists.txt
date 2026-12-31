cmake_minimum_required(VERSION 3.16)
project(cmake_modules_dummy C)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/../../src")
include(utils)

foreach(
  utils_function IN
  ITEMS utils_git_clone
        utils_add_external_github_lib
        utils_set_standard_external_lib_variables
        utils_setup_c_test
        utils_setup_c_all_tests
        utils_setup_test_lib
        utils_cppcheck
        utils_uncrustify
        utils_xxd
        utils_xxd_all
        utils_embed_example_source_in_readme)
  if(NOT COMMAND ${utils_function})
    message(FATAL_ERROR "Missing utils function: ${utils_function}")
  endif()
endforeach()

utils_set_standard_external_lib_variables(NAME dummy PATH
                                           "${CMAKE_CURRENT_SOURCE_DIR}")
if(NOT DUMMY_ROOT)
  message(FATAL_ERROR "DUMMY_ROOT was not set")
endif()

add_executable(dummy main.c)

enable_testing()
add_test(NAME dummy COMMAND dummy)

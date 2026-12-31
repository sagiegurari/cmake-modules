# Sets a variable in the parent scope by name.
macro(UTILS_SET_PARENT_SCOPE variable_name variable_value)
  set(${variable_name} "${variable_value}" PARENT_SCOPE)
endmacro(UTILS_SET_PARENT_SCOPE)

# Downloads a git repository
#
# Params:
# * URL - Git repo URL
# * REPO_NAME - Git repo name
# * [TAG_NAME] - Optional git tag name
function(utils_git_clone)
  set(one_value_args URL REPO_NAME TAG_NAME)
  cmake_parse_arguments(
    UTILS_GIT_CLONE "" "${one_value_args}" "" ${ARGN})

  message(
    "Cloning Git Repository: ${UTILS_GIT_CLONE_REPO_NAME} "
    "URL: ${UTILS_GIT_CLONE_URL} "
    "Tag: ${UTILS_GIT_CLONE_TAG_NAME}"
  )

  if(NOT EXISTS "${UTILS_GIT_CLONE_REPO_NAME}/.git")
    execute_process(
      COMMAND git clone
        ${UTILS_GIT_CLONE_URL}
        ${UTILS_GIT_CLONE_REPO_NAME}
      RESULT_VARIABLE UTILS_GIT_CLONE_RESULT
    )
    if(NOT UTILS_GIT_CLONE_RESULT EQUAL 0)
      message(
        FATAL_ERROR
        "Failed to clone ${UTILS_GIT_CLONE_URL}")
    endif()
  endif()

  if(UTILS_GIT_CLONE_TAG_NAME)
    execute_process(
      COMMAND git fetch --tags
      WORKING_DIRECTORY ${UTILS_GIT_CLONE_REPO_NAME}
      RESULT_VARIABLE UTILS_GIT_CLONE_RESULT
    )
    if(NOT UTILS_GIT_CLONE_RESULT EQUAL 0)
      message(
        FATAL_ERROR
        "Failed to fetch tags for "
        "${UTILS_GIT_CLONE_REPO_NAME}")
    endif()

    # Accept both "1.2.3" and "v1.2.3" tag names
    execute_process(
      COMMAND git checkout
        "tags/${UTILS_GIT_CLONE_TAG_NAME}"
      WORKING_DIRECTORY ${UTILS_GIT_CLONE_REPO_NAME}
      RESULT_VARIABLE UTILS_GIT_CLONE_RESULT
      OUTPUT_QUIET ERROR_QUIET
    )
    if(NOT UTILS_GIT_CLONE_RESULT EQUAL 0)
      execute_process(
        COMMAND git checkout
          "tags/v${UTILS_GIT_CLONE_TAG_NAME}"
        WORKING_DIRECTORY ${UTILS_GIT_CLONE_REPO_NAME}
        RESULT_VARIABLE UTILS_GIT_CLONE_RESULT
      )
    endif()
    if(NOT UTILS_GIT_CLONE_RESULT EQUAL 0)
      message(
        FATAL_ERROR
        "Failed to checkout tag "
        "${UTILS_GIT_CLONE_TAG_NAME} in "
        "${UTILS_GIT_CLONE_REPO_NAME}")
    endif()
  endif()
endfunction(utils_git_clone)

# Sets a variable in the parent scope by name.
macro(UTILS_SET_PARENT_SCOPE variable_name variable_value)
  set(${variable_name} "${variable_value}" PARENT_SCOPE)
endmacro(UTILS_SET_PARENT_SCOPE)

# Downloads a git repository
#
# Params:
# * REPO_USERNAME - Github repo user name
# * REPO_NAME - Github repo name
# * [TAG_NAME] - Optional git tag name
function(utils_github_clone_repo)
  set(one_value_args REPO_USERNAME REPO_NAME TAG_NAME)
  cmake_parse_arguments(
    UTILS_GITHUB_CLONE_REPO
    "" "${one_value_args}" "" ${ARGN})

  string(
    CONCAT repo_url
    "https://github.com/"
    "${UTILS_GITHUB_CLONE_REPO_REPO_USERNAME}/"
    "${UTILS_GITHUB_CLONE_REPO_REPO_NAME}.git")
  utils_git_clone(
    URL "${repo_url}"
    REPO_NAME ${UTILS_GITHUB_CLONE_REPO_REPO_NAME}
    TAG_NAME ${UTILS_GITHUB_CLONE_REPO_TAG_NAME}
  )
endfunction(utils_github_clone_repo)

# Sets variables to an external library.
#
# Params:
# * NAME - Library name
# * PATH - Library path
function(utils_set_standard_external_lib_variables)
  set(one_value_args NAME PATH)
  cmake_parse_arguments(
    UTILS_SET_STANDARD_EXTERNAL_LIB_VARIABLES
    "" "${one_value_args}" "" ${ARGN})

  string(
    TOUPPER
    "${UTILS_SET_STANDARD_EXTERNAL_LIB_VARIABLES_NAME}"
    X_EXTERNAL_LIB_NAME)
  set(
    X_EXTERNAL_LIB_NAME_ROOT
    "${UTILS_SET_STANDARD_EXTERNAL_LIB_VARIABLES_PATH}")
  file(
    GLOB X_EXTERNAL_LIB_NAME_SOURCES
    "${X_EXTERNAL_LIB_NAME_ROOT}/src/*.c*")
  set(
    X_EXTERNAL_LIB_NAME_INCLUDE
    "${X_EXTERNAL_LIB_NAME_ROOT}/include")

  set(
    X_EXTERNAL_LIB_NAME
    "${X_EXTERNAL_LIB_NAME}" PARENT_SCOPE)
  UTILS_SET_PARENT_SCOPE(
    "${X_EXTERNAL_LIB_NAME}_ROOT" "${X_EXTERNAL_LIB_NAME_ROOT}")
  UTILS_SET_PARENT_SCOPE(
    "${X_EXTERNAL_LIB_NAME}_SOURCES" "${X_EXTERNAL_LIB_NAME_SOURCES}")
  UTILS_SET_PARENT_SCOPE(
    "${X_EXTERNAL_LIB_NAME}_INCLUDE" "${X_EXTERNAL_LIB_NAME_INCLUDE}")
endfunction(utils_set_standard_external_lib_variables)

# Downloads an external repo from github and sets variables to
# the external library source and header directories (if they
# are structured as expected).
#
# Params:
# * REPO_USERNAME - Github repo user name
# * REPO_NAME - Github repo name
# * [TAG_NAME] - Optional git tag name
# * LIBRARY_NAME - Library name
# * LIBRARY_PARENT_DIRECTORY - Library parent directory
function(utils_add_external_github_lib)
  set(
    one_value_args
    REPO_USERNAME REPO_NAME TAG_NAME
    LIBRARY_NAME LIBRARY_PARENT_DIRECTORY)
  cmake_parse_arguments(
    UTILS_ADD_EXTERNAL_GITHUB_LIB
    "" "${one_value_args}" "" ${ARGN})

  message(
    "Adding External Library: "
    "${UTILS_ADD_EXTERNAL_GITHUB_LIB_LIBRARY_NAME} "
    "Github Repository: "
    "${UTILS_ADD_EXTERNAL_GITHUB_LIB_REPO_USERNAME}/"
    "${UTILS_ADD_EXTERNAL_GITHUB_LIB_REPO_NAME} "
    "Tag: ${UTILS_ADD_EXTERNAL_GITHUB_LIB_TAG_NAME}"
  )

  utils_github_clone_repo(
    REPO_USERNAME
      ${UTILS_ADD_EXTERNAL_GITHUB_LIB_REPO_USERNAME}
    REPO_NAME ${UTILS_ADD_EXTERNAL_GITHUB_LIB_REPO_NAME}
    TAG_NAME ${UTILS_ADD_EXTERNAL_GITHUB_LIB_TAG_NAME}
  )

  string(
    CONCAT library_path
    "${UTILS_ADD_EXTERNAL_GITHUB_LIB_LIBRARY_PARENT_DIRECTORY}"
    "/${UTILS_ADD_EXTERNAL_GITHUB_LIB_REPO_NAME}")
  utils_set_standard_external_lib_variables(
    NAME ${UTILS_ADD_EXTERNAL_GITHUB_LIB_LIBRARY_NAME}
    PATH "${library_path}"
  )
  # proxy variables
  UTILS_SET_PARENT_SCOPE(
    "${X_EXTERNAL_LIB_NAME}_ROOT"
    "${${X_EXTERNAL_LIB_NAME}_ROOT}")
  UTILS_SET_PARENT_SCOPE(
    "${X_EXTERNAL_LIB_NAME}_SOURCES"
    "${${X_EXTERNAL_LIB_NAME}_SOURCES}")
  UTILS_SET_PARENT_SCOPE(
    "${X_EXTERNAL_LIB_NAME}_INCLUDE"
    "${${X_EXTERNAL_LIB_NAME}_INCLUDE}")

  message("External Library Variables:")
  message(
    "${X_EXTERNAL_LIB_NAME}_ROOT "
    "${X_EXTERNAL_LIB_NAME_ROOT}")
  message(
    "${X_EXTERNAL_LIB_NAME}_SOURCES "
    "${X_EXTERNAL_LIB_NAME_SOURCES}")
  message(
    "${X_EXTERNAL_LIB_NAME}_INCLUDE "
    "${X_EXTERNAL_LIB_NAME_INCLUDE}")
endfunction(utils_add_external_github_lib)

# Adds a test target/s with the given name/s.
# Tests are expected to be located at the tests directory and
# should be named as "test_<test name>.c"
# In addition, the CMAKE_PROJECT_NAME variable is expected to
# be defined.
#
# Params:
# * NAME - Test name/s
# * ADDITIONAL_SOURCES - Additional test sources
# * COMPILATION_FLAGS - Compilation flags
# * BINARY_DIRECTORY - Binary directory
# * LIBRARIES - Additional test libraries
function(utils_setup_c_test)
  set(one_value_args COMPILATION_FLAGS BINARY_DIRECTORY)
  set(multi_value_args NAME ADDITIONAL_SOURCES LIBRARIES)
  cmake_parse_arguments(
    UTILS_SETUP_C_TEST
    "" "${one_value_args}" "${multi_value_args}" ${ARGN})

  foreach(test_name ${UTILS_SETUP_C_TEST_NAME})
    message("Adding Test: ${test_name}")
    add_executable(
      test_${test_name}
      tests/test_${test_name}.c
      ${UTILS_SETUP_C_TEST_ADDITIONAL_SOURCES})
    target_link_libraries(
      test_${test_name}
      ${CMAKE_PROJECT_NAME}
      ${UTILS_SETUP_C_TEST_LIBRARIES})
    if(UTILS_SETUP_C_TEST_COMPILATION_FLAGS)
      separate_arguments(
        TEST_COMPILATION_FLAGS_LIST UNIX_COMMAND
        "${UTILS_SETUP_C_TEST_COMPILATION_FLAGS}")
      target_compile_options(
        test_${test_name} PRIVATE
        ${TEST_COMPILATION_FLAGS_LIST})
    endif()
    add_test(
      NAME ${test_name}
      WORKING_DIRECTORY
        ${UTILS_SETUP_C_TEST_BINARY_DIRECTORY}
      COMMAND test_${test_name}
    )
  endforeach(test_name)
endfunction(utils_setup_c_test)

# Adds test targets for all test files found under the tests
# directory.
# Tests are expected to be located at the tests directory and
# should be named as "test_<test name>.c"
# In addition, the CMAKE_PROJECT_NAME variable is expected to
# be defined.
#
# Params:
# * ADDITIONAL_SOURCES - Additional test sources
# * COMPILATION_FLAGS - Compilation flags
# * BINARY_DIRECTORY - Binary directory
# * LIBRARIES - Additional test libraries
function(utils_setup_c_all_tests)
  set(one_value_args COMPILATION_FLAGS BINARY_DIRECTORY)
  set(multi_value_args ADDITIONAL_SOURCES LIBRARIES)
  cmake_parse_arguments(
    UTILS_SETUP_C_ALL_TESTS
    "" "${one_value_args}" "${multi_value_args}" ${ARGN})

  file(
    GLOB TEST_FILES
    LIST_DIRECTORIES false
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_*.c"
  )

  foreach(test_file ${TEST_FILES})
    get_filename_component(test_name ${test_file} NAME_WE)
    string(REGEX REPLACE "^test_" "" test_name ${test_name})

    list(APPEND TEST_NAMES ${test_name})
  endforeach(test_file)

  message("Found Tests: ${TEST_NAMES}")

  utils_setup_c_test(
    NAME ${TEST_NAMES}
    ADDITIONAL_SOURCES
      "${UTILS_SETUP_C_ALL_TESTS_ADDITIONAL_SOURCES}"
    COMPILATION_FLAGS
      "${UTILS_SETUP_C_ALL_TESTS_COMPILATION_FLAGS}"
    BINARY_DIRECTORY
      "${UTILS_SETUP_C_ALL_TESTS_BINARY_DIRECTORY}"
    LIBRARIES ${UTILS_SETUP_C_ALL_TESTS_LIBRARIES}
  )
endfunction(utils_setup_c_all_tests)

# Adds test targets for all test files found under the tests
# directory.
# Tests are expected to be located at the tests directory and
# should be named as "test_<test name>.c"
# In addition, the CMAKE_PROJECT_NAME variable is expected to
# be defined.
#
# Params:
# * SOURCES - Test sources
# * COMPILATION_FLAGS - Compilation flags
function(utils_setup_test_lib)
  set(one_value_args COMPILATION_FLAGS)
  set(multi_value_args SOURCES)
  cmake_parse_arguments(
    UTILS_SETUP_TEST_LIB
    "" "${one_value_args}" "${multi_value_args}" ${ARGN})

  add_library("Test" STATIC ${UTILS_SETUP_TEST_LIB_SOURCES})
  target_link_libraries("Test" ${CMAKE_PROJECT_NAME})
  if(UTILS_SETUP_TEST_LIB_COMPILATION_FLAGS)
    separate_arguments(
      TEST_LIB_COMPILATION_FLAGS_LIST UNIX_COMMAND
      "${UTILS_SETUP_TEST_LIB_COMPILATION_FLAGS}")
    target_compile_options(
      "Test" PRIVATE
      ${TEST_LIB_COMPILATION_FLAGS_LIST})
  endif()
endfunction(utils_setup_test_lib)

# Adds linter target.
#
# Params:
# * INCLUDE_DIRECTORY
# * SOURCES - The sources to check
# * WORKING_DIRECTORY
# * [ALL] - FALSE for not ALL, otherwise any value
#   (including undefined) is by default ALL
function(utils_cppcheck)
  set(one_value_args INCLUDE_DIRECTORY WORKING_DIRECTORY ALL)
  set(multi_value_args SOURCES)
  cmake_parse_arguments(
    UTILS_CPPCHECK
    "" "${one_value_args}" "${multi_value_args}" ${ARGN})

  find_program(UTILS_CPPCHECK_PROGRAM NAMES cppcheck)

  if(UTILS_CPPCHECK_PROGRAM)
    # Probe at configure time: a broken cppcheck install
    # (e.g. missing cfg files) should warn and skip instead
    # of failing the build.
    file(
      WRITE "${CMAKE_BINARY_DIR}/cppcheck_probe.c"
      "int main(void) { return 0; }\n")
    execute_process(
      COMMAND ${UTILS_CPPCHECK_PROGRAM}
        --enable=all --error-exitcode=1
        "${CMAKE_BINARY_DIR}/cppcheck_probe.c"
      RESULT_VARIABLE UTILS_CPPCHECK_PROBE_RESULT
      OUTPUT_QUIET
      ERROR_VARIABLE UTILS_CPPCHECK_PROBE_ERROR)

    if(NOT UTILS_CPPCHECK_PROBE_RESULT EQUAL 0)
      message(
        WARNING
        "cppcheck probe failed, skipping cppcheck "
        "target: ${UTILS_CPPCHECK_PROBE_ERROR}")
      return()
    endif()
    if("${UTILS_CPPCHECK_ALL}" STREQUAL "FALSE")
      set(all_arg)
    else()
      set(all_arg ALL)
    endif()

    add_custom_target(
      cppcheck ${all_arg}
      ${UTILS_CPPCHECK_PROGRAM}
      --enable=all --inline-suppr --error-exitcode=1
      --suppress=missingIncludeSystem
      -I ${UTILS_CPPCHECK_INCLUDE_DIRECTORY}
      ${UTILS_CPPCHECK_SOURCES}
      WORKING_DIRECTORY "${UTILS_CPPCHECK_WORKING_DIRECTORY}"
      COMMENT "Running cppcheck")
  endif()
endfunction(utils_cppcheck)

# Adds formatter target.
#
# Params:
# * CONFIG_FILE - The uncrustify cfg
# * SOURCES - The sources to format
# * [ALL] - FALSE for not ALL, otherwise any value
#   (including undefined) is by default ALL
function(utils_uncrustify)
  set(one_value_args CONFIG_FILE ALL)
  set(multi_value_args SOURCES)
  cmake_parse_arguments(
    UTILS_UNCRUSTIFY
    "" "${one_value_args}" "${multi_value_args}" ${ARGN})

  find_program(UTILS_UNCRUSTIFY_PROGRAM NAMES uncrustify)

  if(UTILS_UNCRUSTIFY_PROGRAM)
    execute_process(
      COMMAND ${UTILS_UNCRUSTIFY_PROGRAM} --version
      RESULT_VARIABLE UTILS_UNCRUSTIFY_PROBE_RESULT
      OUTPUT_QUIET
      ERROR_VARIABLE UTILS_UNCRUSTIFY_PROBE_ERROR)

    if(NOT UTILS_UNCRUSTIFY_PROBE_RESULT EQUAL 0)
      message(
        WARNING
        "uncrustify probe failed, skipping uncrustify "
        "target: ${UTILS_UNCRUSTIFY_PROBE_ERROR}")
      return()
    endif()
    if("${UTILS_UNCRUSTIFY_ALL}" STREQUAL "FALSE")
      set(all_arg)
    else()
      set(all_arg ALL)
    endif()

    add_custom_target(
      uncrustify ${all_arg}
      ${UTILS_UNCRUSTIFY_PROGRAM}
      -c ${UTILS_UNCRUSTIFY_CONFIG_FILE}
      --no-backup ${UTILS_UNCRUSTIFY_SOURCES}
      COMMENT "Running uncrustify")
  endif()
endfunction(utils_uncrustify)

# Increments the build file (or creates a new one is
# does not exist) and sets the variable to the new value.
# This can be wrapped via add_custom_command to a standalone
# cmake file that can trigger this function.
#
# Params:
# * BUILD_NUMBER_FILE - The path to the build number file
# * NAME - The variable name to hold the new build number
function(utils_build_file_increment)
  set(one_value_args BUILD_NUMBER_FILE NAME)
  cmake_parse_arguments(
    UTILS_BUILD_FILE_INCREMENT
    "" "${one_value_args}" "" ${ARGN})

  if(EXISTS ${UTILS_BUILD_FILE_INCREMENT_BUILD_NUMBER_FILE})
    file(
      READ
      ${UTILS_BUILD_FILE_INCREMENT_BUILD_NUMBER_FILE}
      BUILD_NUMBER)
    string(STRIP "${BUILD_NUMBER}" BUILD_NUMBER)
    math(EXPR BUILD_NUMBER "${BUILD_NUMBER}+1")
  else()
    set(BUILD_NUMBER "1")
  endif()

  message("Build Number: ${BUILD_NUMBER}")

  file(
    WRITE
    ${UTILS_BUILD_FILE_INCREMENT_BUILD_NUMBER_FILE}
    "${BUILD_NUMBER}")

  set(
    ${UTILS_BUILD_FILE_INCREMENT_NAME}
    "${BUILD_NUMBER}" PARENT_SCOPE)
endfunction(utils_build_file_increment)

# Runs xxd on the given file to generate a C header content,
# wraps it with header macros and writes it to a file.
#
# Params:
# * INPUT_RAW_FILE - The input file to invoke the xxd on
# * OUTPUT_HEADER_FILE - The output header file that will
#   hold the generated content
# * HEADER_NAME - Used in the header def macro
# * ROOT_DIRECTORY - Used to get relative path to output
#   file which impacts header content
function(utils_xxd)
  set(
    one_value_args
    INPUT_RAW_FILE OUTPUT_HEADER_FILE
    HEADER_NAME ROOT_DIRECTORY)
  cmake_parse_arguments(
    UTILS_XXD "" "${one_value_args}" "" ${ARGN})

  get_filename_component(
    ROOT_DIRECTORY
    "${UTILS_XXD_ROOT_DIRECTORY}" ABSOLUTE)
  file(
    RELATIVE_PATH INPUT_RAW_FILE
    "${ROOT_DIRECTORY}" "${UTILS_XXD_INPUT_RAW_FILE}")

  message("Running xxd for file: ${INPUT_RAW_FILE}")

  execute_process(
    COMMAND "xxd" "-i" "${INPUT_RAW_FILE}"
    WORKING_DIRECTORY "${ROOT_DIRECTORY}"
    OUTPUT_VARIABLE HEADER_CONTENT
    RESULT_VARIABLE UTILS_XXD_RESULT
  )
  if(NOT UTILS_XXD_RESULT EQUAL 0)
    message(
      FATAL_ERROR
      "Failed to run xxd on ${INPUT_RAW_FILE}")
  endif()

  string(
    CONCAT HEADER_CONTENT
    "#ifndef ${UTILS_XXD_HEADER_NAME}_H\n"
    "#define ${UTILS_XXD_HEADER_NAME}_H\n"
    "${HEADER_CONTENT}\n#endif\n")

  if(EXISTS ${UTILS_XXD_OUTPUT_HEADER_FILE})
    file(READ ${UTILS_XXD_OUTPUT_HEADER_FILE} OLD_CONTENT)
    if(NOT "${HEADER_CONTENT}" STREQUAL "${OLD_CONTENT}")
      file(
        WRITE ${UTILS_XXD_OUTPUT_HEADER_FILE}
        "${HEADER_CONTENT}")
    endif()
  else()
    file(
      WRITE ${UTILS_XXD_OUTPUT_HEADER_FILE}
      "${HEADER_CONTENT}")
  endif()

  message(
    "Created Header File: "
    "${UTILS_XXD_OUTPUT_HEADER_FILE}\n"
    "Content:\n${HEADER_CONTENT}"
  )
endfunction(utils_xxd)

# Runs xxd on all provided files and generate a C header
# file for them.
#
# Params:
# * INPUT_RAW_FILES - All files to run xxd on
# * ROOT_DIRECTORY - Used to get relative path to output
#   file which impacts header content
function(utils_xxd_all)
  set(one_value_args ROOT_DIRECTORY)
  set(multi_value_args INPUT_RAW_FILES)
  cmake_parse_arguments(
    UTILS_XXD_ALL
    "" "${one_value_args}" "${multi_value_args}" ${ARGN})

  foreach(INPUT_RAW_FILE ${UTILS_XXD_ALL_INPUT_RAW_FILES})
    get_filename_component(
      OUTPUT_DIRECTORY ${INPUT_RAW_FILE} DIRECTORY)
    get_filename_component(
      BASE_FILENAME ${INPUT_RAW_FILE} NAME_WLE)
    string(
      CONCAT OUTPUT_HEADER_FILE
      "${OUTPUT_DIRECTORY}/${BASE_FILENAME}"
      "_resource_template.h")
    string(
      TOUPPER
      "${BASE_FILENAME}_resource_template" HEADER_NAME)

    message(
      "XXD Args\n"
      "Raw File: ${INPUT_RAW_FILE}\n"
      "Output Header File: ${OUTPUT_HEADER_FILE}\n"
      "Header Name: ${HEADER_NAME}\n"
      "Root Directory: ${UTILS_XXD_ALL_ROOT_DIRECTORY}"
    )

    utils_xxd(
      INPUT_RAW_FILE "${INPUT_RAW_FILE}"
      OUTPUT_HEADER_FILE "${OUTPUT_HEADER_FILE}"
      HEADER_NAME "${HEADER_NAME}"
      ROOT_DIRECTORY "${UTILS_XXD_ALL_ROOT_DIRECTORY}"
    )
  endforeach(INPUT_RAW_FILE)
endfunction(utils_xxd_all)

# Reads the example source file and pushes the content into
# a marked block inside the README.md file wrapped with code
# block characters.
# It will search for prefix and suffix:
# <!-- example source start -->
# <!-- example source end -->
# and push the content in between.
# This can be wrapped via add_custom_command to a standalone
# cmake file that can trigger this function.
#
# Params:
# * EXAMPLE_FILE - The path to the example source file
# * DOCUMENT_FILE - The path to the document file to modify
# * SOURCE_TYPE - The type of source syntax for the markdown
#   code block
function(utils_embed_example_source_in_readme)
  set(one_value_args EXAMPLE_FILE DOCUMENT_FILE SOURCE_TYPE)
  cmake_parse_arguments(
    UTILS_EMBED_EXAMPLE_SOURCE_IN_README
    "" "${one_value_args}" "" ${ARGN})

  if(
    EXISTS
      ${UTILS_EMBED_EXAMPLE_SOURCE_IN_README_EXAMPLE_FILE}
    AND
    EXISTS
      ${UTILS_EMBED_EXAMPLE_SOURCE_IN_README_DOCUMENT_FILE}
  )
    file(
      READ
      ${UTILS_EMBED_EXAMPLE_SOURCE_IN_README_EXAMPLE_FILE}
      EXAMPLE_SOURCE)
    file(
      READ
      ${UTILS_EMBED_EXAMPLE_SOURCE_IN_README_DOCUMENT_FILE}
      README_CONTENT)

    string(STRIP "${EXAMPLE_SOURCE}" EXAMPLE_SOURCE)

    string(
      CONCAT MARKDOWN_SOURCE
      "<!-- example source start -->\n```"
      "${UTILS_EMBED_EXAMPLE_SOURCE_IN_README_SOURCE_TYPE}"
      "\n"
      "${EXAMPLE_SOURCE}"
      "\n```\n<!-- example source end -->")
    string(
      CONCAT example_regex
      "<!-- example source start -->.*"
      "<!-- example source end -->")
    string(
      REGEX REPLACE
      "${example_regex}"
      "CMAKE_EXAMPLE_SOURCE_INJECT"
      README_CONTENT "${README_CONTENT}")
    string(
      REPLACE "CMAKE_EXAMPLE_SOURCE_INJECT"
      "${MARKDOWN_SOURCE}"
      README_CONTENT "${README_CONTENT}")

    file(
      WRITE
      ${UTILS_EMBED_EXAMPLE_SOURCE_IN_README_DOCUMENT_FILE}
      "${README_CONTENT}")
  endif()
endfunction(utils_embed_example_source_in_readme)

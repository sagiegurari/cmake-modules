# Internal helpers shared by the public functions below.

# Sets a variable in the parent scope by name.
macro(UTILS_SET_PARENT_SCOPE variable_name variable_value)
  set(${variable_name} "${variable_value}" PARENT_SCOPE)
endmacro(UTILS_SET_PARENT_SCOPE)

# Parses keyword arguments into <prefix>_<keyword> variables.
macro(UTILS_PARSE_ARGUMENTS prefix one_value_args multi_value_args)
  cmake_parse_arguments(
    ${prefix} "" "${one_value_args}" "${multi_value_args}" ${ARGN})
endmacro(UTILS_PARSE_ARGUMENTS)

# Fails with the given message unless result is 0.
function(utils_check_result result)
  if(NOT result EQUAL 0)
    message(FATAL_ERROR ${ARGN})
  endif()
endfunction(utils_check_result)

# Reads a file into the named variable in the parent scope.
function(utils_read_file file_path variable_name)
  file(READ ${file_path} file_content)
  UTILS_SET_PARENT_SCOPE(${variable_name} "${file_content}")
endfunction(utils_read_file)

# Writes content to a file only when it changed.
function(utils_write_file_if_changed file_path file_content)
  if(EXISTS ${file_path})
    utils_read_file(${file_path} old_content)
    if("${file_content}" STREQUAL "${old_content}")
      return()
    endif()
  endif()
  file(WRITE ${file_path} "${file_content}")
endfunction(utils_write_file_if_changed)

# Sets the <lib>_ROOT/_SOURCES/_INCLUDE parent variables from
# the <source_prefix>_ROOT/_SOURCES/_INCLUDE variables.
macro(UTILS_SET_EXTERNAL_LIB_PARENT_VARS source_prefix)
  foreach(suffix ROOT SOURCES INCLUDE)
    UTILS_SET_PARENT_SCOPE(
      "${X_EXTERNAL_LIB_NAME}_${suffix}"
      "${${source_prefix}_${suffix}}")
  endforeach(suffix)
endmacro(UTILS_SET_EXTERNAL_LIB_PARENT_VARS)

# Applies a space separated compilation flags string to a target.
macro(UTILS_APPLY_COMPILATION_FLAGS target compilation_flags)
  if(compilation_flags)
    separate_arguments(
      compilation_flags_list UNIX_COMMAND "${compilation_flags}")
    target_compile_options(
      ${target} PRIVATE ${compilation_flags_list})
  endif()
endmacro(UTILS_APPLY_COMPILATION_FLAGS)

# Sets all_arg to ALL unless the given value is FALSE.
macro(UTILS_SET_ALL_ARG all_value)
  if("${all_value}" STREQUAL "FALSE")
    set(all_arg)
  else()
    set(all_arg ALL)
  endif()
endmacro(UTILS_SET_ALL_ARG)

# Finds a program and probes it with the given arguments.
# Sets probe_ok to FALSE when the program is missing or the
# probe fails, so callers can skip their target instead of
# failing the build on a broken tool installation.
macro(UTILS_FIND_AND_PROBE_PROGRAM program_name program_variable)
  find_program(${program_variable} NAMES ${program_name})
  set(probe_ok FALSE)
  if(${program_variable})
    execute_process(
      COMMAND ${${program_variable}} ${ARGN}
      RESULT_VARIABLE probe_result
      OUTPUT_QUIET
      ERROR_VARIABLE probe_error)
    if(probe_result EQUAL 0)
      set(probe_ok TRUE)
    else()
      message(
        WARNING
        "${program_name} probe failed, skipping "
        "${program_name} target: ${probe_error}")
    endif()
  endif()
endmacro(UTILS_FIND_AND_PROBE_PROGRAM)

# Downloads a git repository
#
# Params:
# * URL - Git repo URL
# * REPO_NAME - Git repo name
# * [TAG_NAME] - Optional git tag name
function(utils_git_clone)
  set(one_value_args URL REPO_NAME TAG_NAME)
  UTILS_PARSE_ARGUMENTS(
    UTILS_GIT_CLONE "${one_value_args}" "" ${ARGN})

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
    utils_check_result(
      ${UTILS_GIT_CLONE_RESULT}
      "Failed to clone ${UTILS_GIT_CLONE_URL}")
  endif()

  if(UTILS_GIT_CLONE_TAG_NAME)
    execute_process(
      COMMAND git fetch --tags
      WORKING_DIRECTORY ${UTILS_GIT_CLONE_REPO_NAME}
      RESULT_VARIABLE UTILS_GIT_CLONE_RESULT
    )
    utils_check_result(
      ${UTILS_GIT_CLONE_RESULT}
      "Failed to fetch tags for "
      "${UTILS_GIT_CLONE_REPO_NAME}")

    # Accept both "1.2.3" and "v1.2.3" tag names
    foreach(
      tag_name IN ITEMS
      "${UTILS_GIT_CLONE_TAG_NAME}"
      "v${UTILS_GIT_CLONE_TAG_NAME}")
      execute_process(
        COMMAND git checkout "tags/${tag_name}"
        WORKING_DIRECTORY ${UTILS_GIT_CLONE_REPO_NAME}
        RESULT_VARIABLE UTILS_GIT_CLONE_RESULT
        OUTPUT_QUIET ERROR_QUIET
      )
      if(UTILS_GIT_CLONE_RESULT EQUAL 0)
        break()
      endif()
    endforeach(tag_name)
    utils_check_result(
      ${UTILS_GIT_CLONE_RESULT}
      "Failed to checkout tag "
      "${UTILS_GIT_CLONE_TAG_NAME} in "
      "${UTILS_GIT_CLONE_REPO_NAME}")
  endif()
endfunction(utils_git_clone)

# Downloads a github repository
#
# Params:
# * REPO_USERNAME - Github repo user name
# * REPO_NAME - Github repo name
# * [TAG_NAME] - Optional git tag name
function(utils_github_clone_repo)
  set(one_value_args REPO_USERNAME REPO_NAME TAG_NAME)
  UTILS_PARSE_ARGUMENTS(
    UTILS_GITHUB_CLONE_REPO "${one_value_args}" "" ${ARGN})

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
  UTILS_PARSE_ARGUMENTS(
    UTILS_SET_STANDARD_EXTERNAL_LIB_VARIABLES
    "${one_value_args}" "" ${ARGN})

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

  UTILS_SET_PARENT_SCOPE(
    X_EXTERNAL_LIB_NAME "${X_EXTERNAL_LIB_NAME}")
  UTILS_SET_EXTERNAL_LIB_PARENT_VARS(X_EXTERNAL_LIB_NAME)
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
  UTILS_PARSE_ARGUMENTS(
    UTILS_ADD_EXTERNAL_GITHUB_LIB
    "${one_value_args}" "" ${ARGN})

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
  # proxy variables to the parent scope
  UTILS_SET_EXTERNAL_LIB_PARENT_VARS(${X_EXTERNAL_LIB_NAME})

  message("External Library Variables:")
  foreach(suffix ROOT SOURCES INCLUDE)
    message(
      "${X_EXTERNAL_LIB_NAME}_${suffix} "
      "${${X_EXTERNAL_LIB_NAME}_${suffix}}")
  endforeach(suffix)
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
  UTILS_PARSE_ARGUMENTS(
    UTILS_SETUP_C_TEST
    "${one_value_args}" "${multi_value_args}" ${ARGN})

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
    UTILS_APPLY_COMPILATION_FLAGS(
      test_${test_name}
      "${UTILS_SETUP_C_TEST_COMPILATION_FLAGS}")
    add_test(
      NAME ${test_name}
      WORKING_DIRECTORY
        ${UTILS_SETUP_C_TEST_BINARY_DIRECTORY}
      COMMAND test_${test_name}
    )
  endforeach(test_name)
endfunction(utils_setup_c_test)

# Adds test targets for all test files found under the tests
# directory, see utils_setup_c_test for the conventions.
#
# Params:
# * ADDITIONAL_SOURCES - Additional test sources
# * COMPILATION_FLAGS - Compilation flags
# * BINARY_DIRECTORY - Binary directory
# * LIBRARIES - Additional test libraries
function(utils_setup_c_all_tests)
  set(one_value_args COMPILATION_FLAGS BINARY_DIRECTORY)
  set(multi_value_args ADDITIONAL_SOURCES LIBRARIES)
  UTILS_PARSE_ARGUMENTS(
    UTILS_SETUP_C_ALL_TESTS
    "${one_value_args}" "${multi_value_args}" ${ARGN})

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

# Adds a static test library linked to the main project.
# The CMAKE_PROJECT_NAME variable is expected to be defined.
#
# Params:
# * SOURCES - Test sources
# * COMPILATION_FLAGS - Compilation flags
function(utils_setup_test_lib)
  set(one_value_args COMPILATION_FLAGS)
  set(multi_value_args SOURCES)
  UTILS_PARSE_ARGUMENTS(
    UTILS_SETUP_TEST_LIB
    "${one_value_args}" "${multi_value_args}" ${ARGN})

  add_library("Test" STATIC ${UTILS_SETUP_TEST_LIB_SOURCES})
  target_link_libraries("Test" ${CMAKE_PROJECT_NAME})
  UTILS_APPLY_COMPILATION_FLAGS(
    "Test" "${UTILS_SETUP_TEST_LIB_COMPILATION_FLAGS}")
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
  UTILS_PARSE_ARGUMENTS(
    UTILS_CPPCHECK
    "${one_value_args}" "${multi_value_args}" ${ARGN})

  # Probe at configure time: a broken cppcheck install
  # (e.g. missing cfg files) should warn and skip instead
  # of failing the build.
  file(
    WRITE "${CMAKE_BINARY_DIR}/cppcheck_probe.c"
    "int main(void) { return 0; }\n")
  UTILS_FIND_AND_PROBE_PROGRAM(
    cppcheck UTILS_CPPCHECK_PROGRAM
    --enable=all --error-exitcode=1
    "${CMAKE_BINARY_DIR}/cppcheck_probe.c")
  if(NOT probe_ok)
    return()
  endif()

  UTILS_SET_ALL_ARG("${UTILS_CPPCHECK_ALL}")
  add_custom_target(
    cppcheck ${all_arg}
    ${UTILS_CPPCHECK_PROGRAM}
    --enable=all --inline-suppr --error-exitcode=1
    --suppress=missingIncludeSystem
    -I ${UTILS_CPPCHECK_INCLUDE_DIRECTORY}
    ${UTILS_CPPCHECK_SOURCES}
    WORKING_DIRECTORY "${UTILS_CPPCHECK_WORKING_DIRECTORY}"
    COMMENT "Running cppcheck")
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
  UTILS_PARSE_ARGUMENTS(
    UTILS_UNCRUSTIFY
    "${one_value_args}" "${multi_value_args}" ${ARGN})

  UTILS_FIND_AND_PROBE_PROGRAM(
    uncrustify UTILS_UNCRUSTIFY_PROGRAM --version)
  if(NOT probe_ok)
    return()
  endif()

  UTILS_SET_ALL_ARG("${UTILS_UNCRUSTIFY_ALL}")
  add_custom_target(
    uncrustify ${all_arg}
    ${UTILS_UNCRUSTIFY_PROGRAM}
    -c ${UTILS_UNCRUSTIFY_CONFIG_FILE}
    --no-backup ${UTILS_UNCRUSTIFY_SOURCES}
    COMMENT "Running uncrustify")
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
  UTILS_PARSE_ARGUMENTS(
    UTILS_BUILD_FILE_INCREMENT
    "${one_value_args}" "" ${ARGN})

  if(EXISTS ${UTILS_BUILD_FILE_INCREMENT_BUILD_NUMBER_FILE})
    utils_read_file(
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

  UTILS_SET_PARENT_SCOPE(
    ${UTILS_BUILD_FILE_INCREMENT_NAME} "${BUILD_NUMBER}")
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
  UTILS_PARSE_ARGUMENTS(
    UTILS_XXD "${one_value_args}" "" ${ARGN})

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
  utils_check_result(
    ${UTILS_XXD_RESULT}
    "Failed to run xxd on ${INPUT_RAW_FILE}")

  string(
    CONCAT HEADER_CONTENT
    "#ifndef ${UTILS_XXD_HEADER_NAME}_H\n"
    "#define ${UTILS_XXD_HEADER_NAME}_H\n"
    "${HEADER_CONTENT}\n#endif\n")

  utils_write_file_if_changed(
    ${UTILS_XXD_OUTPUT_HEADER_FILE} "${HEADER_CONTENT}")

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
  UTILS_PARSE_ARGUMENTS(
    UTILS_XXD_ALL
    "${one_value_args}" "${multi_value_args}" ${ARGN})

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
  UTILS_PARSE_ARGUMENTS(
    UTILS_EMBED_EXAMPLE_SOURCE_IN_README
    "${one_value_args}" "" ${ARGN})

  if(
    EXISTS
      ${UTILS_EMBED_EXAMPLE_SOURCE_IN_README_EXAMPLE_FILE}
    AND
    EXISTS
      ${UTILS_EMBED_EXAMPLE_SOURCE_IN_README_DOCUMENT_FILE}
  )
    utils_read_file(
      ${UTILS_EMBED_EXAMPLE_SOURCE_IN_README_EXAMPLE_FILE}
      EXAMPLE_SOURCE)
    utils_read_file(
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

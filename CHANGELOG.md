## CHANGELOG

### v0.5.4 (2026-12-31)

* Added GitHub Actions CI workflow for pushes to master and pull requests targeting master, configuring, building and testing a dummy C project that imports utils.cmake via CTest
* Added cmake-lint and cmake-format checks via cmakelang for src/utils.cmake and the dummy project
* Cleaned up src/utils.cmake for lint compliance (snake_case argument names, wrapped long lines and deduplicated helpers) with no behavior change
* Added CI badge to README

### v0.5.3 (2026-12-28)

* utils_cppcheck probes cppcheck at configure time and skips the target with a warning if the probe fails
* utils_uncrustify probes uncrustify at configure time and skips the target with a warning if the probe fails

### v0.5.2 (2026-12-28)

* Fix typo in external library log message
* Git clone/checkout failures are now fatal instead of silently ignored
* Tag checkout accepts both "1.2.3" and "v1.2.3" tag names
* Skip cloning when the repository already exists
* Test discovery uses the source directory and exact file names
* Compilation flags applied via target_compile_options instead of the deprecated COMPILE_FLAGS property
* Build number file content is stripped before incrementing
* xxd failures are now fatal and no longer require CMake 3.19+

### v0.5.1 (2023-09-21)

* New utils_embed_example_source_in_readme function

### v0.5.0 (2023-08-12)

* utils_uncrustify and utils_cppcheck now support optional ALL FALSE argument
* New utils_build_file_increment function
* New utils_xxd function
* New utils_xxd_all function

### v0.4.1 (2023-01-02)

* Setup tests now accepts additional library dependencies
* New cpp check function
* New uncrustify function

### v0.4.0 (2020-09-25)

* New utils_setup_c_all_tests function

### v0.3.0 (2020-08-23)

* Function utils_setup_c_test now supports a list of test names
* Tag name is now optional parameter

### v0.2.0 (2020-08-23)

* Changed all utilities to functions with named parameters

### v0.1.0 (2020-08-21)

* Initial Release

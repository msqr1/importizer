# Post-build script

get_property(runMode GLOBAL PROPERTY CMAKE_ROLE)
if(NOT runMode STREQUAL "SCRIPT")
  message(FATAL_ERROR "File must run in cmake -P script mode.")
endif()

if(NOT DEFINED BIN_PATH)
  message(FATAL_ERROR "Missing binary's path, specify with -DBIN_PATH=")
endif()

if(NOT DEFINED PREDICTABLE_DIR)
  message(FATAL_ERROR "Missing predictable directory, specify with -DPREDICTABLE_DIR=")
endif()

if(NOT DEFINED COMPILER)
  message(FATAL_ERROR "Missing compiler, specify with -DCOMPILER=")
endif()

if(NOT DEFINED PRE_EXCLUDE_REGEXES)
  message(FATAL_ERROR "Missing pre exclude regexes, specify with -DPRE_EXCLUDE_REGEXES=")
endif()

if(NOT DEFINED POST_EXCLUDE_REGEXES)
  message(FATAL_ERROR "Missing post exclude regexes, specify with -DPOST_EXCLUDE_REGEXES=")
endif()

if(NOT DEFINED EXTRA_SEARCH_DIRS)
  message(FATAL_ERROR "Missing extra search directories, specify with -DEXTRA_SEARCH_DIRS=")
endif()

if(POLICY CMP0205)
  cmake_policy(SET CMP0205 NEW)
endif()
if(POLICY CMP0207)
  cmake_policy(SET CMP0207 NEW)
endif()

cmake_path(GET BIN_PATH PARENT_PATH binDir)

# Windows has no rpath so we must symlink deps next to the binary post-build.
# To find linker-injected deps we ask the compiler driver for help.
if(WIN32)
  execute_process(
    COMMAND "${COMPILER}" --print-resource-dir
    OUTPUT_VARIABLE resourceDir
    OUTPUT_STRIP_TRAILING_WHITESPACE
    COMMAND_ERROR_IS_FATAL ANY
  )
  file(GLOB clangLibDirs "${resourceDir}/lib/*")
  list(APPEND EXTRA_SEARCH_DIRS ${clangLibDirs})

  file(GET_RUNTIME_DEPENDENCIES
    RESOLVED_DEPENDENCIES_VAR deps
    EXECUTABLES "${BIN_PATH}"
    PRE_EXCLUDE_REGEXES ${PRE_EXCLUDE_REGEXES}
    POST_EXCLUDE_REGEXES ${POST_EXCLUDE_REGEXES}
    DIRECTORIES ${EXTRA_SEARCH_DIRS}
  )

  foreach(dep IN LISTS deps)
    cmake_path(GET dep FILENAME depName)

    # When deps are next to the binary (from previous runs of this script),
    # file(GET_RUNTIME_DEPENDENCIES) resolves to them so symlinking would be to the same file (bad).
    if(NOT dep STREQUAL "${binDir}/${depName}")
      file(CREATE_LINK "${dep}" "${binDir}/${depName}" SYMBOLIC)
    endif()
  endforeach()
endif()

file(CREATE_LINK "${binDir}" "${PREDICTABLE_DIR}" SYMBOLIC)

add_executable(test-tool
  Driver.cc
  E2E.cc
  Doctest.cc
  Unit.cc
  MemFS.cc
  FSTest.cc
  GlobTest.cc
  ConfigTest.cc
)
require(test-tool PRIVATE LLVM Clang doctest)
target_link_libraries(test-tool PRIVATE
  common-config
  utils-lib
  importizer-lib
)
usePCH(test-tool)

add_custom_target(test-tool-post-build ALL
  COMMAND "${CMAKE_COMMAND}"
    "-DBIN_PATH=$<TARGET_FILE:importizer>"
    "-DPREDICTABLE_DIR=${CMAKE_BINARY_DIR}/importizer"
    "-DCOMPILER=${CMAKE_CXX_COMPILER}"
    "-DPRE_EXCLUDE_REGEXES=${preExcludeRegexes}"
    "-DPOST_EXCLUDE_REGEXES=${postExcludeRegexes}"
    "-DEXTRA_SEARCH_DIRS=${extraSearchDirs}"
    -P "${scriptsDir}/PostBuild.cmake"
  VERBATIM
  USES_TERMINAL
)
add_dependencies(test-tool-post-build test-tool)

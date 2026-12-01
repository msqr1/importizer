# Library for testing
add_library(importizer-lib
  Config.cc
  Main.cc
  PP.cc
  AST.cc
  Frontend.cc
  ClangDiag.cc
)
target_link_libraries(importizer-lib PRIVATE
  common-config
  utils-lib
)
require(importizer-lib PRIVATE LLVM Clang)
usePCH(importizer-lib)

# Executable for users
add_executable(importizer
  Driver.cc
)
target_link_libraries(importizer PRIVATE
  common-config
  utils-lib
  importizer-lib
)
require(importizer PRIVATE LLVM)
usePCH(importizer)

add_custom_target(importizer-post-build ALL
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
add_dependencies(importizer-post-build importizer)

install(
  TARGETS importizer
  CONFIGURATIONS Debug
  DESTINATION .
  RUNTIME_DEPENDENCIES
  PRE_EXCLUDE_REGEXES ${preExcludeRegexes}
  POST_EXCLUDE_REGEXES ${postExcludeRegexes}
  DIRECTORIES ${extraSearchDirs}
)

# Release build should not have any dependencies (standalone)
install(
  TARGETS importizer
  CONFIGURATIONS Release
  DESTINATION .
)
install(CODE "
set(binPath \"\${CMAKE_INSTALL_PREFIX}/$<TARGET_FILE_NAME:importizer>\")
include(\"${scriptsDir}/PostInstall.cmake\")
")

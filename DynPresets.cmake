set(arch $ENV{IMPORTIZER_ARCH})

set(compileOpts)

if(arch STREQUAL "amd64")
  list(APPEND compileOpts -fcf-protection=full)
elseif(arch STREQUAL "arm64")
  list(APPEND compileOpts -mbranch-protection=standard)
endif()

if(LINUX)
  list(APPEND compileOpts -fstack-clash-protection)
  add_link_options("LINKER:-z,nodlopen,-z,noexecstack,-z,relro,-z,now")
elseif(WIN32)
  set(CMAKE_MSVC_RUNTIME_LIBRARY MultiThreaded)
endif()

list(APPEND compileOpts
  -fno-omit-frame-pointer
  -fno-delete-null-pointer-checks
  -fno-strict-aliasing
  -fstrict-flex-arrays=3
  -ftrivial-auto-var-init=zero
  -fvisibility=hidden
  -fstack-protector-all
)

add_compile_options("$<$<COMPILE_LANGUAGE:C,CXX>:${compileOpts}>")

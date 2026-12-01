// Diagnostics utility functions

#pragma once
#include <llvm/ADT/StringRef.h>
#include <llvm/Support/Error.h>
#include <llvm/Support/FormatVariadic.h>
#include <llvm/Support/WithColor.h>
#include <llvm/Support/raw_ostream.h>
#include <cassert>
#include <system_error>

// Signify that an error has occured, but no further action required. Usually used for calling into
// APIs that already logged their own errors.
class EmptyErr : public llvm::ErrorInfo<EmptyErr> {
public:
  static char ID;

  EmptyErr() = default;
  void log(llvm::raw_ostream &stream) const noexcept override;
  [[nodiscard]] auto convertToErrorCode() const noexcept -> std::error_code override;
};

class LogConfig {
  char const *prog_;
  llvm::raw_ostream *stream_;

public:
  LogConfig() = default;
  void set(char const *prog, llvm::raw_ostream *stream) noexcept;
  void set(LogConfig const &cfg) noexcept;
  [[nodiscard]] auto prog() const noexcept -> char const *;
  [[nodiscard]] auto stream() const noexcept -> llvm::raw_ostream *;
} extern globalLogCfg; // NOLINT(cppcoreguidelines-avoid-non-const-global-variables)

// Log an error to the global output stream
template <typename... Ts> void logErr(char const *fmt, Ts &&...args) noexcept {
  llvm::WithColor::error(*globalLogCfg.stream(), globalLogCfg.prog());
  llvm::WithColor{*globalLogCfg.stream(), llvm::raw_ostream::Colors::SAVEDCOLOR, true}
      << llvm::formatv(fmt, std::forward<Ts>(args)...) << '\n';
}

// Log a warning to the global output stream
template <typename... Ts> void logWarning(char const *fmt, Ts &&...args) noexcept {
  llvm::WithColor::warning(*globalLogCfg.stream(), globalLogCfg.prog());
  llvm::WithColor{*globalLogCfg.stream(), llvm::raw_ostream::Colors::SAVEDCOLOR, true}
      << llvm::formatv(fmt, std::forward<Ts>(args)...) << '\n';
}

// Lambda class that just logs the error if it's not an EmptyErr.
class ErrorLogger {
public:
  // Adding noexcept fails llvm::handleError signature check.
  auto operator()(llvm::ErrorInfoBase const &errInfo) const -> llvm::Error;
};

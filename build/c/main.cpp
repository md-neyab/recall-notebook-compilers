// The compiler of the pack: clang's compile step (-cc1) and the WebAssembly linker, and
// nothing else of LLVM. The first word says which one: "clang" or "wasm-ld".
#include "clang/CodeGen/CodeGenAction.h"
#include "clang/CodeGen/ObjectFilePCHContainerWriter.h"
#include "clang/Frontend/CompilerInstance.h"
#include "clang/Frontend/CompilerInvocation.h"
#include "clang/Frontend/FrontendActions.h"
#include "clang/Frontend/TextDiagnosticBuffer.h"
#include "clang/Serialization/ObjectFilePCHContainerReader.h"
#include "lld/Common/Driver.h"
#include "llvm/Support/CommandLine.h"
#include "llvm/Support/ErrorHandling.h"
#include "llvm/Support/TargetSelect.h"
#include "llvm/Support/VirtualFileSystem.h"
#include "llvm/Support/raw_ostream.h"
#include <cstdlib>
#include <cstring>

LLD_HAS_DRIVER(wasm)
using namespace clang;

// 70 is clang's own number for "the compiler broke", so the phone can tell it from a wrong answer.
static void broke(void *, const char *message, bool) {
  llvm::errs() << "fatal error: error in backend: " << message << "\n";
  llvm::errs().flush();
  _Exit(70);
}

static int compile(llvm::ArrayRef<const char *> args) {
  auto containers = std::make_shared<PCHContainerOperations>();
  containers->registerWriter(std::make_unique<ObjectFilePCHContainerWriter>());
  containers->registerReader(std::make_unique<ObjectFilePCHContainerReader>());
  DiagnosticOptions options;
  auto *buffer = new TextDiagnosticBuffer;
  DiagnosticsEngine early(DiagnosticIDs::create(), options, buffer);
  auto invocation = std::make_shared<CompilerInvocation>();
  bool good = CompilerInvocation::CreateFromArgs(*invocation, args, early, "clang");
  CompilerInstance clang(std::move(invocation), std::move(containers));
  clang.createVirtualFileSystem(llvm::vfs::getRealFileSystem(), buffer);
  clang.createDiagnostics();
  llvm::install_fatal_error_handler(broke);
  buffer->FlushDiagnostics(clang.getDiagnostics());
  if (!good) return 71;
  std::vector<const char *> more{"clang"};
  for (const std::string &arg : clang.getFrontendOpts().LLVMArgs) more.push_back(arg.c_str());
  more.push_back(nullptr);
  llvm::cl::ParseCommandLineOptions(more.size() - 1, more.data());
  if (clang.getFrontendOpts().ProgramAction == frontend::GeneratePCH) {
    GeneratePCHAction action;
    return clang.ExecuteAction(action) ? 0 : 1;
  }
  EmitObjAction action;
  return clang.ExecuteAction(action) ? 0 : 1;
}

int main(int count, char **words) {
  LLVMInitializeWebAssemblyTargetInfo();
  LLVMInitializeWebAssemblyTarget();
  LLVMInitializeWebAssemblyTargetMC();
  LLVMInitializeWebAssemblyAsmPrinter();
  LLVMInitializeWebAssemblyAsmParser();
  llvm::ArrayRef<const char *> args(words, count);
  int code = std::strcmp(args[0], "wasm-ld") == 0 ? !lld::wasm::link(args, llvm::outs(), llvm::errs(), false, false)
                                                   : compile(args.slice(2)); // "clang" "-cc1" ...
  llvm::outs().flush();
  llvm::errs().flush();
  _Exit(code); // No tidying up: the memory goes away with the instance.
}

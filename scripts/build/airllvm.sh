#!/bin/sh
# SPDX-License-Identifier: MIT
# airllvm.sh: air-runtime/libLLVM.dylib -> $VERMILION_OUT/air-runtime/. The Metal plugin reads a shader's AIR bitcode
# with the LLVM C API of this library. macOS ships that LLVM inside GPUCompiler.framework, only in the dyld shared cache
# (no file a symlink could point to), so this is an empty x86_64 dylib that re-exports it. Uses the SDK's .tbd stub.
. "$(dirname "$0")/lib.sh"
SDK=$(xcrun --show-sdk-path)
TBD=$(ls "$SDK"/System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/[0-9]*/Libraries/libLLVM.tbd | tail -1)
mkdir -p "$OUT/air-runtime"
echo "" | xcrun clang -x c - -dynamiclib -arch x86_64 -mmacosx-version-min=26.0 -install_name libLLVM.dylib \
  -Wl,-reexport_library,"$TBD" -o "$OUT/air-runtime/libLLVM.dylib"
sign "$OUT/air-runtime/libLLVM.dylib"
echo "built $OUT/air-runtime/libLLVM.dylib"

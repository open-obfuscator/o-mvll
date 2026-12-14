//
// This file is distributed under the Apache License v2.0. See LICENSE for
// details.
//

// REQUIRES: aarch64-registered-target && android_abi

// RUN: env OMVLL_CONFIG=%S/config_all.py clang++ -target aarch64-linux-android -fpass-plugin=%libOMVLL -O1 -fexceptions -fno-discard-value-names -S -emit-llvm %s -o - | FileCheck %s

// The normal edge of an invoke bypasses the dispatcher, so the pass reroutes
// every one of them through a '.normal_split' trampoline. Missing one lets a
// block observe a state that is not its own label, which the relative
// transitions turn into a jump to the dispatcher's trap block.

// CHECK:      invoke void @{{.*}}
// CHECK-NEXT:         to label %.normal_split{{[0-9]*}} unwind
// CHECK:      invoke void @{{.*}}
// CHECK-NEXT:         to label %.normal_split{{[0-9]*}} unwind
// CHECK-NOT:  invoke

void mayThrow(int);
void mayThrowToo(int);

struct Guard {
  int V;
  Guard(int X);
  ~Guard();
};

// Both invokes share a normal destination, so the pass has to walk past the
// first predecessor to reach the second.
int sum(int N) {
  Guard G(N);
  int Acc = 0;
  for (int I = 0; I < N; ++I) {
    if (I & 1)
      mayThrow(I);
    else
      mayThrowToo(I);
    Acc += I;
  }
  return Acc;
}

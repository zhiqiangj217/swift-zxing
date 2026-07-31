# ZXing-C++ source

- Project: ZXing-C++
- Upstream: https://github.com/zxing-cpp/zxing-cpp
- Release: 3.1.1 (`v3.1.1`)
- Source directory: `core/src`
- License: Apache-2.0; the license text is included at the package root

The files below `Vendor/zxing-cpp/core/src` are copied unchanged from the
upstream release. `Version.h` is the only additional file in that directory; it
is generated from upstream's `core/Version.h.in` with readers, legacy writers,
and every built-in format enabled. The libzint directory and upstream C/C++
wrapper translation units are excluded in `Package.swift`.

`CZXing.cpp` and `include/CZXing.h` implement the package-owned C ABI used by the
Swift target. Keeping that ABI outside the vendor directory makes upstream
updates mechanically reviewable.

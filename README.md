# swift-zxing

`swift-zxing` is a cross-platform Swift wrapper around ZXing-C++. It builds the
vendored ZXing-C++ core directly, so applications do not need a system ZXing
installation or a runtime helper executable.

```swift
import ZXing

let image = try BarcodeWriter.encode(
    "Hello, ZXing",
    format: .qrCode,
    options: WriterOptions(scale: 4, addQuietZone: true)
)

let barcodes = try BarcodeReader.read(image)
print(barcodes.first?.text ?? "No barcode found")
```

The public product is `ZXing`. It supports Linux and Apple platforms wherever
SwiftPM can compile C++20 code.

## Upstream

The package vendors the unmodified `core/src` tree from ZXing-C++ 3.1.1. SwiftPM
excludes ZXing-C++'s optional libzint backend and upstream wrappers; the legacy
writers and all readers remain enabled. See
[`Sources/CZXing/UPSTREAM.md`](Sources/CZXing/UPSTREAM.md) for provenance and
update instructions.

ZXing-C++ and this package are distributed under the Apache License 2.0. See
[`LICENSE`](LICENSE).

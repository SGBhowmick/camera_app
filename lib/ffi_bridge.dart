import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:ffi/ffi.dart';

// 1. Define the function signature in Dart, matching the C++ function.
typedef ProcessImageNative =
    Void Function(Pointer<Uint8> plane0, Int32 width, Int32 height);
typedef ProcessImageDart =
    void Function(Pointer<Uint8> plane0, int width, int height);

class FfiBridge {
  static final FfiBridge _instance = FfiBridge._internal();
  factory FfiBridge() => _instance;

  late ProcessImageDart processImage;

  FfiBridge._internal() {
    // 2. Load the dynamic library.
    // The name 'image_processor' comes from our CMakeLists.txt.
    final dylib = Platform.isAndroid
        ? DynamicLibrary.open("libimage_processor.so")
        : DynamicLibrary.open(
            "image_processor.framework/image_processor",
          ); // Example for iOS

    // 3. Look up the function in the library.
    processImage = dylib
        .lookup<NativeFunction<ProcessImageNative>>('process_image')
        .asFunction<ProcessImageDart>();
  }

  // Helper function to process the CameraImage
  void processCameraImage(CameraImage image) {
    // We only need the pointer to the first plane, as our C++ code calculates the rest.
    final plane0 = image.planes[0].bytes.toPointer();
    processImage(plane0, image.width, image.height);
  }
}

// Extension to easily get a pointer from a byte list
extension Uint8ListPointer on Uint8List {
  Pointer<Uint8> toPointer() {
    final p = calloc<Uint8>(length);
    p.asTypedList(length).setAll(0, this);
    return p;
  }
}

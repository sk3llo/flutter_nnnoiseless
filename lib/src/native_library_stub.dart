import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show ExternalLibrary, ExternalLibraryLoaderConfig;

/// Web has no native library; the caller loads the wasm bundle itself.
Future<ExternalLibrary?> nativeLibrary(
  ExternalLibraryLoaderConfig config,
) async => null;

import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge.dart'
    show loadExternalLibrary;
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show ExternalLibrary, ExternalLibraryLoaderConfig;

/// Finds the Rust library on iOS and macOS, or returns null to let
/// flutter_rust_bridge's default loader handle the platform.
///
/// On Apple platforms cargokit links the Rust code into this plugin's own
/// pod (`flutter_nnnoiseless`), but the default loader only looks for a
/// `rust_lib_flutter_nnnoiseless.framework`, which never exists, so it fails.
/// This is done here rather than in the generated `frb_generated.dart`, which
/// codegen overwrites.
Future<ExternalLibrary?> nativeLibrary(
  ExternalLibraryLoaderConfig config,
) async {
  if (!Platform.isIOS && !Platform.isMacOS) return null;

  // Pods built as dynamic frameworks (`use_frameworks!`, Flutter's default).
  try {
    return ExternalLibrary.open(
      'flutter_nnnoiseless.framework/flutter_nnnoiseless',
    );
  } catch (_) {}

  // A library built outside the app, e.g. rust/target/release under
  // `flutter test` on a Mac.
  try {
    return await loadExternalLibrary(config);
  } catch (_) {}

  // Last resort: an app that links the Rust library into its own binary.
  // Statically linked pods (`use_frameworks! :linkage => :static`) do not
  // link it today, so they fail here with a symbol-lookup error.
  return ExternalLibrary.process(iKnowHowToUseIt: true);
}

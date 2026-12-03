Pod::Spec.new do |s|
  s.name             = 'flutter_nnnoiseless'
  s.version          = '1.4.2'
  s.summary          = 'Real-time and batch audio noise reduction for Flutter.'
  s.description      = <<-DESC
Real-time and batch audio noise reduction for Flutter. A port of the
nnnoiseless Rust crate (RNNoise), powered by Flutter Rust Bridge.
                       DESC
  s.homepage         = 'https://github.com/sk3llo/flutter_nnnoiseless'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Anton Karpenko' => 'kapraton@gmail.com' }

  # Classes/ only holds an empty C file so CocoaPods builds a framework;
  # the Rust library is built and force-loaded by the script phase below.
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '12.0'
  s.swift_version = '5.0'

  s.script_phase = {
    :name => 'Build Rust library',
    # Arguments to build_pod.sh: path to the `rust` folder, Rust library name.
    :script => <<-'SCRIPT',
set -e
sh "$PODS_TARGET_SRCROOT/../cargokit/build_pod.sh" ../rust rust_lib_flutter_nnnoiseless
# Linker flags for the app target (see user_target_xcconfig below). A
# dynamic framework already contains the Rust code, so the app needs none.
# A static pod is only archived, which drops the -force_load below, so the
# app links the Rust library itself. Dart finds its functions with dlsym
# only, so each one is marked as required (-u), or -dead_strip removes it.
RSP="${BUILT_PRODUCTS_DIR}/rust_app_link_flags.rsp"
LIB="${BUILT_PRODUCTS_DIR}/librust_lib_flutter_nnnoiseless.a"
if [ "$MACH_O_TYPE" = "staticlib" ]; then
  xcrun nm -gUj "$LIB" 2>/dev/null | grep '^_frb' | sort -u | sed 's/^/-Wl,-u,/' > "$RSP"
  if [ ! -s "$RSP" ]; then
    echo "error: no frb symbols found in $LIB" >&2
    exit 1
  fi
  printf '"%s"\n' "$LIB" >> "$RSP"
else
  : > "$RSP"
fi
SCRIPT
    :execution_position => :before_compile,
    :input_files => ['${BUILT_PRODUCTS_DIR}/cargokit_phony'],
    # Let XCode know that the static library referenced in -force_load below is
    # created by this build step.
    :output_files => [
      "${BUILT_PRODUCTS_DIR}/librust_lib_flutter_nnnoiseless.a",
      "${BUILT_PRODUCTS_DIR}/rust_app_link_flags.rsp",
    ],
  }
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    # Flutter.framework does not contain a i386 slice.
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'OTHER_LDFLAGS' => '-force_load ${BUILT_PRODUCTS_DIR}/librust_lib_flutter_nnnoiseless.a',
  }
  # Read by clang as a response file when the app links: empty for dynamic
  # frameworks, the Rust library and its entry points for static pods
  # (`use_frameworks! :linkage => :static`, or no use_frameworks!).
  s.user_target_xcconfig = {
    'OTHER_LDFLAGS' => '"@${PODS_CONFIGURATION_BUILD_DIR}/flutter_nnnoiseless/rust_app_link_flags.rsp"',
  }
end

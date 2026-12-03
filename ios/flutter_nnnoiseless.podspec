Pod::Spec.new do |s|
  s.name             = 'flutter_nnnoiseless'
  s.version          = '1.4.3'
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
    # First argument is relative path to the `rust` folder, second is name of rust library
    :script => 'sh "$PODS_TARGET_SRCROOT/../cargokit/build_pod.sh" ../rust rust_lib_flutter_nnnoiseless',
    :execution_position => :before_compile,
    :input_files => ['${BUILT_PRODUCTS_DIR}/cargokit_phony'],
    # Let XCode know that the static library referenced in -force_load below is
    # created by this build step.
    :output_files => ["${BUILT_PRODUCTS_DIR}/librust_lib_flutter_nnnoiseless.a"],
  }
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    # Flutter.framework does not contain a i386 slice.
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'OTHER_LDFLAGS' => '-force_load ${BUILT_PRODUCTS_DIR}/librust_lib_flutter_nnnoiseless.a',
  }
end
Pod::Spec.new do |s|
  s.name             = 'RustCore'
  s.version          = '0.1.0'
  s.summary          = 'Static XCFramework FFI bindings for project_core_ffi.'
  s.description      = 'Links compiled Rust static libraries into the iOS Flutter runner.'
  s.homepage         = 'https://github.com/NuIIX-org/template-rust-flutter'
  s.license          = { :file => '../../LICENSE' }
  s.author           = { 'Maksim Abramov' => 'maksimabramov858@gmail.com' }
  s.source           = { :path => '.' }
  s.platform         = :ios, '13.0'
  s.vendored_frameworks = 'Frameworks/ProjectCore.xcframework'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version    = '5.0'
end

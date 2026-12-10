Pod::Spec.new do |s|
  s.name = 'slow-module'
  s.version = '1.0.0'
  s.summary = 'Native module with a slow method'
  s.homepage = 'https://example.com'
  s.license = 'MIT'
  s.author = 'example'
  s.platforms = { :ios => '16.4' }
  s.source = { :path => '.' }
  s.source_files = '*.{h,m,mm}'
  install_modules_dependencies(s)
end

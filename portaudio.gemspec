# frozen_string_literal: true

require_relative "lib/portaudio/version"

Gem::Specification.new do |spec|
  spec.name = "portaudio"
  spec.version = PortAudio::VERSION
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]

  spec.summary = "Complete PortAudio V19 binding for Ruby"
  spec.description = "PortAudio V19 binding with both low-level C API mapping and high-level Ruby wrappers."
  spec.homepage = "https://github.com/ydah/portaudio"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).select do |f|
      File.file?(File.join(__dir__, f))
    end.reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ .gitignore .rspec spec/reports/])
    end
  end

  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "ffi", ">= 1.15"

  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rubocop", "~> 1.75"
end

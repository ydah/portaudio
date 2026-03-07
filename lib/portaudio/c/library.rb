# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    extend FFI::Library

    class << self
      attr_reader :load_error

      def default_library_names
        case RbConfig::CONFIG["host_os"]
        when /darwin/i
          ["libportaudio.dylib", "libportaudio.2.dylib"]
        when /linux/i
          ["libportaudio.so", "libportaudio.so.2"]
        when /mingw|mswin/i
          ["portaudio.dll", "libportaudio.dll", "libportaudio-2.dll", "portaudio_x64.dll"]
        else
          ["libportaudio.so"]
        end
      end

      def library_candidates
        [PortAudio::Configuration.library_path, *default_library_names].compact.uniq
      end

      def loaded?
        @loaded == true
      end

      def reset_library!
        @loaded = false
        @load_error = nil
      end

      def load_library!
        @load_error = nil
        ffi_lib(*library_candidates)
        @loaded = true
      rescue LoadError, FFI::NotFoundError => e
        @loaded = false
        @load_error = e
      end

      def ensure_library_loaded!
        return if loaded?

        load_library!
        return if loaded?

        raise PortAudio::LibraryNotLoadedError, library_error_message
      end

      def library_error_message
        prefix = "Could not load PortAudio shared library."
        return prefix unless @load_error

        "#{prefix} #{@load_error.class}: #{@load_error.message}"
      end
    end

    module BindingHelpers
      def define_lazy_functions(signatures)
        @ffi_signatures = signatures
        @ffi_bound = false

        signatures.each do |signature|
          ruby_name = signature.fetch(:ruby_name, signature.fetch(:c_name).to_sym)

          define_singleton_method(ruby_name) do |*args|
            ensure_ffi_bound!
            public_send(ffi_alias_name(ruby_name), *args)
          end
        end
      end

      def define_unsupported_functions(signatures, message)
        signatures.each do |signature|
          ruby_name = signature.fetch(:ruby_name, signature.fetch(:c_name).to_sym)
          define_singleton_method(ruby_name) do |*_args|
            raise PortAudio::UnsupportedFunctionError, message
          end
        end
      end

      def ensure_ffi_bound!
        return if @ffi_bound

        PortAudio::C.ensure_library_loaded!
        ffi_lib(*PortAudio::C.library_candidates)

        @ffi_signatures.each { |signature| attach_signature(signature) }
        @ffi_bound = true
      end

      private

      def attach_signature(signature)
        c_name = signature.fetch(:c_name)
        ruby_name = signature.fetch(:ruby_name, c_name.to_sym)
        args = signature.fetch(:args)
        returns = signature.fetch(:returns)
        options = signature.fetch(:options, {})

        attach_function(ffi_alias_name(ruby_name), c_name, args, returns, **options)
      rescue FFI::NotFoundError => e
        define_singleton_method(ffi_alias_name(ruby_name)) do |*_args|
          raise PortAudio::UnsupportedFunctionError, "Function #{c_name} is unavailable: #{e.message}"
        end
      end

      def ffi_alias_name(ruby_name)
        :"__ffi_#{ruby_name}"
      end
    end

    load_library!
  end
end

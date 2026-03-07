# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module JACK
        extend FFI::Library
        extend PortAudio::C::BindingHelpers

        SUPPORTED = !/mingw|mswin/i.match?(RbConfig::CONFIG["host_os"])

        SIGNATURES = [
          { c_name: :PaJack_SetClientName, args: [:string], returns: :int },
          { c_name: :PaJack_GetClientName, args: [:pointer], returns: :int }
        ].freeze

        if SUPPORTED
          define_lazy_functions(SIGNATURES)
        else
          define_unsupported_functions(SIGNATURES, "JACK extension is unavailable on Windows")
        end
      end
    end
  end
end

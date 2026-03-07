# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module PulseAudio
        extend FFI::Library
        extend PortAudio::C::BindingHelpers

        SUPPORTED = /linux/i.match?(RbConfig::CONFIG["host_os"])

        SIGNATURES = [
          { c_name: :PaPulseAudio_RenameSource, args: %i[pointer string], returns: :int },
          { c_name: :PaPulseAudio_RenameSink, args: %i[pointer string], returns: :int }
        ].freeze

        if SUPPORTED
          define_lazy_functions(SIGNATURES)
        else
          define_unsupported_functions(SIGNATURES, "PulseAudio extension is available only on Linux")
        end
      end
    end
  end
end

# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module ALSA
        extend FFI::Library
        extend PortAudio::C::BindingHelpers

        SUPPORTED = /linux/i.match?(RbConfig::CONFIG["host_os"])

        class PaAlsaStreamInfo < FFI::Struct
          layout :size, :ulong,
                 :hostApiType, :int,
                 :version, :ulong,
                 :deviceString, :string
        end

        SIGNATURES = [
          { c_name: :PaAlsa_InitializeStreamInfo, args: [:pointer], returns: :void },
          { c_name: :PaAlsa_EnableRealtimeScheduling, args: %i[pointer int], returns: :void },
          { c_name: :PaAlsa_GetStreamInputCard, args: %i[pointer pointer], returns: :int },
          { c_name: :PaAlsa_GetStreamOutputCard, args: %i[pointer pointer], returns: :int },
          { c_name: :PaAlsa_SetNumPeriods, args: [:int], returns: :void },
          { c_name: :PaAlsa_SetRetriesBusy, args: [:int], returns: :void },
          { c_name: :PaAlsa_SetLibraryPathName, args: [:string], returns: :void }
        ].freeze

        if SUPPORTED
          define_lazy_functions(SIGNATURES)
        else
          define_unsupported_functions(SIGNATURES, "ALSA extension is available only on Linux")
        end
      end
    end
  end
end

# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module ASIO
        extend FFI::Library
        extend PortAudio::C::BindingHelpers

        SUPPORTED = /mingw|mswin/i.match?(RbConfig::CONFIG["host_os"])

        PA_ASIO_USE_CHANNEL_SELECTORS = 0x01

        class PaAsioStreamInfo < FFI::Struct
          layout :size, :ulong,
                 :hostApiType, :int,
                 :version, :ulong,
                 :flags, :ulong,
                 :channelSelectors, :pointer
        end

        SIGNATURES = [
          {
            c_name: :PaAsio_GetAvailableBufferSizes,
            args: %i[int pointer pointer pointer pointer],
            returns: :int
          },
          {
            c_name: :PaAsio_GetAvailableBufferSizes,
            ruby_name: :PaAsio_GetAvailableLatencyValues,
            args: %i[int pointer pointer pointer pointer],
            returns: :int
          },
          { c_name: :PaAsio_ShowControlPanel, args: %i[int pointer], returns: :int },
          { c_name: :PaAsio_GetInputChannelName, args: %i[int int pointer], returns: :int },
          { c_name: :PaAsio_GetOutputChannelName, args: %i[int int pointer], returns: :int },
          { c_name: :PaAsio_SetStreamSampleRate, args: %i[pointer double], returns: :int }
        ].freeze

        if SUPPORTED
          define_lazy_functions(SIGNATURES)
        else
          define_unsupported_functions(SIGNATURES, "ASIO extension is available only on Windows")
        end
      end
    end
  end
end

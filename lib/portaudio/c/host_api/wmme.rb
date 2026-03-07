# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module WMME
        extend FFI::Library
        extend PortAudio::C::BindingHelpers

        SUPPORTED = /mingw|mswin/i.match?(RbConfig::CONFIG["host_os"])

        PA_WIN_MME_USE_LOW_LEVEL_LATENCY_PARAMETERS = 0x01
        PA_WIN_MME_USE_MULTIPLE_DEVICES = 0x02
        PA_WIN_MME_USE_CHANNEL_MASK = 0x04
        PA_WIN_MME_DONT_THROTTLE_OVERLOADED_PROCESSING_THREAD = 0x08
        PA_WIN_MME_WAVE_FORMAT_DOLBY_AC3_SPDIF = 0x10
        PA_WIN_MME_WAVE_FORMAT_WMA_SPDIF = 0x20

        class PaWinMmeDeviceAndChannelCount < FFI::Struct
          layout :device, :int,
                 :channelCount, :int
        end

        class PaWinMmeStreamInfo < FFI::Struct
          layout :size, :ulong,
                 :hostApiType, :int,
                 :version, :ulong,
                 :flags, :ulong,
                 :framesPerBuffer, :ulong,
                 :bufferCount, :ulong,
                 :devices, :pointer,
                 :deviceCount, :ulong,
                 :channelMask, :ulong
        end

        SIGNATURES = [
          { c_name: :PaWinMME_GetStreamInputHandleCount, args: [:pointer], returns: :int },
          { c_name: :PaWinMME_GetStreamInputHandle, args: %i[pointer int], returns: :pointer },
          { c_name: :PaWinMME_GetStreamOutputHandleCount, args: [:pointer], returns: :int },
          { c_name: :PaWinMME_GetStreamOutputHandle, args: %i[pointer int], returns: :pointer }
        ].freeze

        if SUPPORTED
          define_lazy_functions(SIGNATURES)
        else
          define_unsupported_functions(SIGNATURES, "WMME extension is available only on Windows")
        end
      end
    end
  end
end

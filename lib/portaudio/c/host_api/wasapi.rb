# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module WASAPI
        extend FFI::Library
        extend PortAudio::C::BindingHelpers

        SUPPORTED = /mingw|mswin/i.match?(RbConfig::CONFIG["host_os"])

        PA_WASAPI_EXCLUSIVE = 0x00000001
        PA_WASAPI_REDIRECT = 0x00000002
        PA_WASAPI_USE_CHANNEL_MASK = 0x00000004
        PA_WASAPI_POLLED = 0x00000008
        PA_WASAPI_THREAD_PRIORITY = 0x00000010

        PA_WASAPI_THREAD_PRIORITY_VALUES = [
          :eThreadPriorityNone, 0,
          :eThreadPriorityAudio, 1,
          :eThreadPriorityCapture, 2,
          :eThreadPriorityDistribution, 3,
          :eThreadPriorityGames, 4,
          :eThreadPriorityPlayback, 5,
          :eThreadPriorityProAudio, 6,
          :eThreadPriorityWindowManager, 7
        ].freeze

        PaWasapiThreadPriority = enum(:pa_wasapi_thread_priority, PA_WASAPI_THREAD_PRIORITY_VALUES)

        class PaWasapiStreamInfo < FFI::Struct
          layout :size, :ulong,
                 :hostApiType, :int,
                 :version, :ulong,
                 :flags, :ulong,
                 :channelMask, :ulong,
                 :hostProcessorOutput, :pointer,
                 :hostProcessorInput, :pointer,
                 :threadPriority, :int
        end

        SIGNATURES = [
          { c_name: :PaWasapi_GetDeviceDefaultFormat, args: %i[pointer int], returns: :int },
          { c_name: :PaWasapi_GetDeviceRole, args: [:int], returns: :int },
          { c_name: :PaWasapi_IsLoopback, args: [:int], returns: :int },
          { c_name: :PaWasapi_GetFramesPerHostBuffer, args: [:pointer], returns: :uint }
        ].freeze

        if SUPPORTED
          define_lazy_functions(SIGNATURES)
        else
          define_unsupported_functions(SIGNATURES, "WASAPI extension is available only on Windows")
        end
      end
    end
  end
end

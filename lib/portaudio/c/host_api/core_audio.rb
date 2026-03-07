# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module CoreAudio
        extend FFI::Library
        extend PortAudio::C::BindingHelpers

        SUPPORTED = /darwin/i.match?(RbConfig::CONFIG["host_os"])

        PA_MAC_CORE_CHANGE_DEVICE_PARAMETERS = 0x01
        PA_MAC_CORE_FAIL_IF_CONVERSION_REQUIRED = 0x02
        PA_MAC_CORE_CONVERSION_QUALITY_MIN = 0x0100
        PA_MAC_CORE_CONVERSION_QUALITY_MEDIUM = 0x0200
        PA_MAC_CORE_CONVERSION_QUALITY_LOW = 0x0300
        PA_MAC_CORE_CONVERSION_QUALITY_HIGH = 0x0400
        PA_MAC_CORE_CONVERSION_QUALITY_MAX = 0x0000
        PA_MAC_CORE_PLAY_NICE = 0x00
        PA_MAC_CORE_PRO = 0x01
        PA_MAC_CORE_MINIMIZE_CPU_BUT_PLAY_NICE = 0x0100
        PA_MAC_CORE_MINIMIZE_CPU = 0x0101

        class PaMacCoreStreamInfo < FFI::Struct
          layout :size, :ulong,
                 :hostApiType, :int,
                 :version, :ulong,
                 :flags, :ulong,
                 :channelMap, :pointer,
                 :channelMapSize, :ulong
        end

        SIGNATURES = [
          { c_name: :PaMacCore_SetupStreamInfo, args: %i[pointer ulong], returns: :void },
          { c_name: :PaMacCore_SetupChannelMap, args: %i[pointer pointer ulong], returns: :void },
          { c_name: :PaMacCore_GetBufferSizeRange, args: %i[int pointer pointer], returns: :int },
          { c_name: :PaMacCore_GetStreamInputDevice, args: [:pointer], returns: :uint },
          { c_name: :PaMacCore_GetStreamOutputDevice, args: [:pointer], returns: :uint },
          { c_name: :PaMacCore_GetChannelName, args: %i[int int int], returns: :string },
          { c_name: :PaMacCore_GetOSWorkgroup, args: %i[int pointer], returns: :int }
        ].freeze

        if SUPPORTED
          define_lazy_functions(SIGNATURES)
        else
          define_unsupported_functions(SIGNATURES, "CoreAudio extension is available only on macOS")
        end
      end
    end
  end
end

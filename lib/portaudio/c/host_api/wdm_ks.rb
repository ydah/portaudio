# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module WDMKS
        extend FFI::Library

        SUPPORTED = /mingw|mswin/i.match?(RbConfig::CONFIG["host_os"])

        MAX_PATH = 260

        PA_WIN_WDMKS_OVERRIDE_FRAMESIZE = 0x01
        PA_WIN_WDMKS_USE_GIVEN_CHANNEL_MASK = 0x02

        PA_WDMKS_TYPE_VALUES = [
          :Type_kNotUsed, 0,
          :Type_kWaveCyclic, 1,
          :Type_kWaveRT, 2,
          :Type_kCnt, 3
        ].freeze

        PA_WDMKS_SUBTYPE_VALUES = [
          :SubType_kUnknown, 0,
          :SubType_kNotification, 1,
          :SubType_kPolled, 2,
          :SubType_kCnt, 3
        ].freeze

        PaWDMKSType = enum(:pa_wdmks_type, PA_WDMKS_TYPE_VALUES)
        PaWDMKSSubType = enum(:pa_wdmks_sub_type, PA_WDMKS_SUBTYPE_VALUES)

        WDMKS_TYPE_SYMBOL_TO_CODE = PA_WDMKS_TYPE_VALUES.each_slice(2).to_h.freeze
        WDMKS_TYPE_CODE_TO_SYMBOL = WDMKS_TYPE_SYMBOL_TO_CODE.invert.freeze
        WDMKS_SUBTYPE_SYMBOL_TO_CODE = PA_WDMKS_SUBTYPE_VALUES.each_slice(2).to_h.freeze
        WDMKS_SUBTYPE_CODE_TO_SYMBOL = WDMKS_SUBTYPE_SYMBOL_TO_CODE.invert.freeze

        class PaWinWDMKSInfo < FFI::Struct
          layout :size, :ulong,
                 :hostApiType, :int,
                 :version, :ulong,
                 :flags, :ulong,
                 :noOfPackets, :uint,
                 :channelMask, :uint
        end

        class PaWinWDMKSDeviceInfo < FFI::Struct
          layout :filterPath, [:ushort, MAX_PATH],
                 :topologyPath, [:ushort, MAX_PATH],
                 :streamingType, :int,
                 :deviceProductGuid, [:uchar, 16]
        end

        class PaWDMKSDirectionSpecificStreamInfo < FFI::Struct
          layout :device, :int,
                 :channels, :uint,
                 :framesPerHostBuffer, :uint,
                 :endpointPinId, :int,
                 :muxNodeId, :int,
                 :streamingSubType, :int
        end

        class PaWDMKSSpecificStreamInfo < FFI::Struct
          layout :input, PaWDMKSDirectionSpecificStreamInfo.by_value,
                 :output, PaWDMKSDirectionSpecificStreamInfo.by_value
        end
      end
    end
  end
end

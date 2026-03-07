# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module DirectSound
        SUPPORTED = /mingw|mswin/i.match?(RbConfig::CONFIG["host_os"])

        PA_WIN_DIRECT_SOUND_USE_LOW_LEVEL_LATENCY_PARAMETERS = 0x01
        PA_WIN_DIRECT_SOUND_USE_CHANNEL_MASK = 0x04

        class PaWinDirectSoundStreamInfo < FFI::Struct
          layout :size, :ulong,
                 :hostApiType, :int,
                 :version, :ulong,
                 :flags, :ulong,
                 :framesPerBuffer, :ulong,
                 :channelMask, :ulong
        end
      end
    end
  end
end

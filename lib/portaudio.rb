# frozen_string_literal: true

require "thread"

require_relative "portaudio/version"
require_relative "portaudio/configuration"
require_relative "portaudio/error"

require_relative "portaudio/c/library"
require_relative "portaudio/c/constants"
require_relative "portaudio/c/enums"
require_relative "portaudio/c/structs"
require_relative "portaudio/c/functions"
require_relative "portaudio/c/host_api/alsa"
require_relative "portaudio/c/host_api/asio"
require_relative "portaudio/c/host_api/core_audio"
require_relative "portaudio/c/host_api/direct_sound"
require_relative "portaudio/c/host_api/jack"
require_relative "portaudio/c/host_api/pulse_audio"
require_relative "portaudio/c/host_api/wave_format"
require_relative "portaudio/c/host_api/wasapi"
require_relative "portaudio/c/host_api/wdm_ks"
require_relative "portaudio/c/host_api/wmme"
require_relative "portaudio/stream_parameters_builder"
require_relative "portaudio/device"
require_relative "portaudio/host_api"
require_relative "portaudio/stream"
require_relative "portaudio/blocking_stream"
require_relative "portaudio/buffer"

module PortAudio
  class << self
    def init
      lifecycle_mutex.synchronize do
        check_error!(C::Functions.Pa_Initialize) if @init_count.zero?
        @init_count += 1
      end
    end

    def terminate
      lifecycle_mutex.synchronize do
        return 0 if @init_count.zero?

        @init_count -= 1
        check_error!(C::Functions.Pa_Terminate) if @init_count.zero?
        @init_count
      end
    end

    def with_portaudio
      init
      return yield
    ensure
      terminate
    end

    def initialized?
      lifecycle_mutex.synchronize { @init_count.positive? }
    end

    def init_count
      lifecycle_mutex.synchronize { @init_count }
    end

    def check_error!(code)
      Error.raise_for_error(code)
    end

    private

    def lifecycle_mutex
      @mutex ||= Mutex.new
    end
  end

  @init_count = 0
end

Portaudio = PortAudio unless defined?(Portaudio)

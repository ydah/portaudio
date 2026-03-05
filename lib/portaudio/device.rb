# frozen_string_literal: true

module PortAudio
  class Device
    attr_reader :index,
                :name,
                :host_api_index,
                :max_input_channels,
                :max_output_channels,
                :default_low_input_latency,
                :default_low_output_latency,
                :default_high_input_latency,
                :default_high_output_latency,
                :default_sample_rate

    class << self
      def count
        count = C::Functions.Pa_GetDeviceCount
        PortAudio.check_error!(count)
      end

      def all
        count.times.map { |index| new(index) }
      end

      def default_input
        index = C::Functions.Pa_GetDefaultInputDevice
        return nil if index == C::Constants::PA_NO_DEVICE

        new(index)
      end

      def default_output
        index = C::Functions.Pa_GetDefaultOutputDevice
        return nil if index == C::Constants::PA_NO_DEVICE

        new(index)
      end

      def find_by_name(pattern)
        matcher = pattern.is_a?(Regexp) ? pattern : /#{Regexp.escape(pattern.to_s)}/i
        all.select { |device| device.name.match?(matcher) }
      end
    end

    def initialize(index)
      @index = Integer(index)
      ptr = C::Functions.Pa_GetDeviceInfo(@index)
      raise DeviceNotFoundError, "Device #{@index} not found" if ptr.null?

      assign_info(C::Structs::PaDeviceInfo.new(ptr))
    end

    def host_api
      PortAudio::HostAPI.new(@host_api_index)
    end

    def input?
      @max_input_channels.positive?
    end

    def output?
      @max_output_channels.positive?
    end

    def to_s
      "#<PortAudio::Device index=#{@index} name=#{@name.inspect} " \
        "in=#{@max_input_channels} out=#{@max_output_channels} " \
        "rate=#{@default_sample_rate}>"
    end
    alias inspect to_s

    private

    def assign_info(info)
      @name = info[:name]
      @host_api_index = info[:hostApi]
      @max_input_channels = info[:maxInputChannels]
      @max_output_channels = info[:maxOutputChannels]
      @default_low_input_latency = info[:defaultLowInputLatency]
      @default_low_output_latency = info[:defaultLowOutputLatency]
      @default_high_input_latency = info[:defaultHighInputLatency]
      @default_high_output_latency = info[:defaultHighOutputLatency]
      @default_sample_rate = info[:defaultSampleRate]
    end
  end
end

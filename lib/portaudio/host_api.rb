# frozen_string_literal: true

module PortAudio
  class HostAPI
    attr_reader :index,
                :type,
                :name,
                :device_count,
                :default_input_device_index,
                :default_output_device_index

    class << self
      def count
        count = C::Functions.Pa_GetHostApiCount
        PortAudio.check_error!(count)
      end

      def all
        count.times.map { |index| new(index) }
      end

      def default
        index = C::Functions.Pa_GetDefaultHostApi
        PortAudio.check_error!(index)
        new(index)
      end

      def find_by_type(type_id)
        type_value = resolve_type_id(type_id)
        index = C::Functions.Pa_HostApiTypeIdToHostApiIndex(type_value)
        PortAudio.check_error!(index)
        new(index)
      end

      private

      def resolve_type_id(type_id)
        return type_id if type_id.is_a?(Integer)

        resolved = C::Enums::HOST_API_TYPE_SYMBOL_TO_CODE[type_id]
        return resolved if resolved

        raise ArgumentError, "Unknown host API type: #{type_id.inspect}"
      end
    end

    def initialize(index)
      @index = Integer(index)
      ptr = C::Functions.Pa_GetHostApiInfo(@index)
      raise Error, "HostAPI #{@index} not found" if ptr.null?

      assign_info(C::Structs::PaHostApiInfo.new(ptr))
    end

    def devices
      @device_count.times.map do |host_device_index|
        global_index = C::Functions.Pa_HostApiDeviceIndexToDeviceIndex(@index, host_device_index)
        PortAudio.check_error!(global_index)
        PortAudio::Device.new(global_index)
      end
    end

    def default_input_device
      return nil if @default_input_device_index == C::Constants::PA_NO_DEVICE

      PortAudio::Device.new(@default_input_device_index)
    end

    def default_output_device
      return nil if @default_output_device_index == C::Constants::PA_NO_DEVICE

      PortAudio::Device.new(@default_output_device_index)
    end

    def type_symbol
      @type
    end

    private

    def assign_info(info)
      @type = C::Enums::HOST_API_TYPE_CODE_TO_SYMBOL[info[:type]] || info[:type]
      @name = info[:name]
      @device_count = info[:deviceCount]
      @default_input_device_index = info[:defaultInputDevice]
      @default_output_device_index = info[:defaultOutputDevice]
    end
  end
end

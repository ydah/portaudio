# frozen_string_literal: true

module PortAudio
  class StreamParametersBuilder
    class << self
      def build(params)
        return nil if params.nil?

        stream_params = C::Structs::PaStreamParameters.new
        stream_params[:device] = resolve_device_index(params.fetch(:device))
        stream_params[:channelCount] = Integer(params.fetch(:channels, 1))
        stream_params[:sampleFormat] = resolve_sample_format(params.fetch(:format, :float32))
        stream_params[:suggestedLatency] = Float(params.fetch(:latency, 0.0))
        stream_params[:hostApiSpecificStreamInfo] = resolve_host_api_stream_info(params[:host_api_stream_info])
        stream_params
      end

      def resolve_sample_format(format)
        return format if format.is_a?(Integer)

        resolved = C::Constants::SYMBOL_TO_SAMPLE_FORMAT[format]
        return resolved if resolved

        raise ArgumentError, "Unknown sample format: #{format.inspect}"
      end

      def sample_size_for(format)
        format_value = resolve_sample_format(format)

        size = C::Constants::SAMPLE_SIZE[format_value]
        return size if size

        code = C::Functions.Pa_GetSampleSize(format_value)
        PortAudio.check_error!(code)
        code
      end

      private

      def resolve_device_index(device)
        return device.index if device.respond_to?(:index)

        Integer(device)
      end

      def resolve_host_api_stream_info(value)
        return FFI::Pointer::NULL if value.nil?
        return value if value.is_a?(FFI::Pointer)

        if value.respond_to?(:pointer)
          pointer = value.pointer
          return pointer if pointer.is_a?(FFI::Pointer)
        end

        raise ArgumentError, "host_api_stream_info must be FFI::Pointer-compatible"
      end
    end
  end
end

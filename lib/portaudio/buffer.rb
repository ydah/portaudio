# frozen_string_literal: true

module PortAudio
  class Buffer
    attr_reader :frames, :channels, :format

    def initialize(frames:, channels:, format: :float32)
      @frames = Integer(frames)
      @channels = Integer(channels)
      @format = format
      @sample_format = StreamParametersBuilder.resolve_sample_format(format)
      @sample_size = StreamParametersBuilder.sample_size_for(@sample_format)
      @data = FFI::MemoryPointer.new(:char, bytesize)
    end

    def pointer
      @data
    end

    def bytesize
      @frames * @channels * @sample_size
    end

    def to_float_array
      total_samples = @frames * @channels

      case @sample_format
      when C::Constants::PA_FLOAT32
        @data.read_array_of_float(total_samples)
      when C::Constants::PA_INT16
        @data.read_array_of_int16(total_samples).map { |sample| sample / 32_768.0 }
      when C::Constants::PA_INT32
        @data.read_array_of_int32(total_samples).map { |sample| sample / 2_147_483_648.0 }
      else
        raise ArgumentError, "Unsupported format for to_float_array: #{@format.inspect}"
      end
    end

    def write_floats(floats)
      case @sample_format
      when C::Constants::PA_FLOAT32
        @data.write_array_of_float(floats.map(&:to_f))
      when C::Constants::PA_INT16
        int_samples = floats.map { |sample| (sample.to_f * 32_767).round.clamp(-32_768, 32_767) }
        @data.write_array_of_int16(int_samples)
      when C::Constants::PA_INT32
        int_samples = floats.map { |sample| (sample.to_f * 2_147_483_647).round.clamp(-2_147_483_648, 2_147_483_647) }
        @data.write_array_of_int32(int_samples)
      else
        raise ArgumentError, "Unsupported format for write_floats: #{@format.inspect}"
      end

      self
    end

    def clear
      @data.put_bytes(0, "\x00" * bytesize)
      self
    end
  end
end

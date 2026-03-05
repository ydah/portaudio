# frozen_string_literal: true

module PortAudio
  class BlockingStream
    attr_reader :sample_rate,
                :frames_per_buffer,
                :input_channels,
                :output_channels,
                :input_format,
                :output_format,
                :last_warning

    def initialize(
      input: nil,
      output: nil,
      sample_rate:,
      frames_per_buffer: 1024,
      flags: C::Constants::PA_NO_FLAG
    )
      @stream_ptr = FFI::MemoryPointer.new(:pointer)
      @input_channels = Integer(input&.fetch(:channels, 1) || 0)
      @output_channels = Integer(output&.fetch(:channels, 1) || 0)
      @input_format = input&.fetch(:format, :float32)
      @output_format = output&.fetch(:format, :float32)
      @sample_rate = Float(sample_rate)
      @frames_per_buffer = Integer(frames_per_buffer)

      code = C::Functions.Pa_OpenStream(
        @stream_ptr,
        pointer_or_null(StreamParametersBuilder.build(input)),
        pointer_or_null(StreamParametersBuilder.build(output)),
        @sample_rate,
        @frames_per_buffer,
        Integer(flags),
        nil,
        FFI::Pointer::NULL
      )
      PortAudio.check_error!(code)

      @handle = @stream_ptr.read_pointer
      @last_warning = nil
    end

    def start
      PortAudio.check_error!(C::Functions.Pa_StartStream(handle))
    end

    def stop
      PortAudio.check_error!(C::Functions.Pa_StopStream(handle))
    end

    def abort
      PortAudio.check_error!(C::Functions.Pa_AbortStream(handle))
    end

    def close
      return if closed?

      PortAudio.check_error!(C::Functions.Pa_CloseStream(handle))
      @handle = nil
    end

    def closed?
      @handle.nil?
    end

    def active?
      return false if closed?

      C::Functions.Pa_IsStreamActive(handle) == 1
    end

    def stopped?
      return true if closed?

      C::Functions.Pa_IsStreamStopped(handle) == 1
    end

    def read(frames = @frames_per_buffer, strict: Configuration.strict_warnings)
      ensure_input_stream!

      frame_count = Integer(frames)
      sample_size = StreamParametersBuilder.sample_size_for(@input_format)
      byte_size = frame_count * @input_channels * sample_size
      buffer = FFI::MemoryPointer.new(:char, byte_size)

      code = C::Functions.Pa_ReadStream(handle, buffer, frame_count)
      handle_stream_result(code, strict: strict)
      buffer.read_bytes(byte_size)
    end

    def write(data, frames = nil, strict: Configuration.strict_warnings)
      ensure_output_stream!

      payload = coerce_output_data(data)
      sample_size = StreamParametersBuilder.sample_size_for(@output_format)
      frame_count = frames || (payload.bytesize / (@output_channels * sample_size))
      pointer = FFI::MemoryPointer.new(:char, payload.bytesize)
      pointer.put_bytes(0, payload)

      code = C::Functions.Pa_WriteStream(handle, pointer, Integer(frame_count))
      handle_stream_result(code, strict: strict)
      frame_count
    end

    def read_available
      C::Functions.Pa_GetStreamReadAvailable(handle)
    end

    def write_available
      C::Functions.Pa_GetStreamWriteAvailable(handle)
    end

    def each_frame(frames = @frames_per_buffer, strict: Configuration.strict_warnings)
      return enum_for(:each_frame, frames, strict: strict) unless block_given?

      loop do
        yield read(frames, strict: strict)
      end
    end

    private

    def pointer_or_null(stream_parameters)
      return FFI::Pointer::NULL if stream_parameters.nil?

      stream_parameters.pointer
    end

    def coerce_output_data(data)
      return pack_array_data(data) if data.is_a?(Array)
      return data if data.is_a?(String)

      raise ArgumentError, "write data must be String or Array"
    end

    def pack_array_data(array)
      case StreamParametersBuilder.resolve_sample_format(@output_format)
      when C::Constants::PA_FLOAT32
        array.pack("e*")
      when C::Constants::PA_INT16
        array.map { |value| (Float(value) * 32_767).round.clamp(-32_768, 32_767) }.pack("s<*")
      when C::Constants::PA_INT32
        array.map { |value| (Float(value) * 2_147_483_647).round.clamp(-2_147_483_648, 2_147_483_647) }.pack("l<*")
      when C::Constants::PA_INT8
        array.map { |value| (Float(value) * 127).round.clamp(-128, 127) }.pack("c*")
      when C::Constants::PA_UINT8
        array.map { |value| (Float(value) * 255).round.clamp(0, 255) }.pack("C*")
      else
        raise ArgumentError, "Array write is unsupported for format #{@output_format.inspect}"
      end
    end

    def handle_stream_result(code, strict:)
      @last_warning = nil

      return code if code >= 0
      return PortAudio.check_error!(code) if strict || !Error.warning_code?(code)

      @last_warning = code
      code
    end

    def ensure_input_stream!
      return if @input_channels.positive?

      raise CannotReadFromOutputOnlyStreamError, "input stream is not configured"
    end

    def ensure_output_stream!
      return if @output_channels.positive?

      raise CannotWriteToInputOnlyStreamError, "output stream is not configured"
    end

    def handle
      raise StreamStoppedError, "stream is closed" if @handle.nil?

      @handle
    end
  end
end

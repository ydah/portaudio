# frozen_string_literal: true

module PortAudio
  class Stream
    attr_reader :sample_rate, :input_latency, :output_latency, :callback_error

    def self.open(callback: nil, **opts, &block)
      unless callback.nil?
        stream = new(**opts, &callback)
        return stream unless block

        begin
          stream.start
          block.call(stream)
        ensure
          stream.close
        end

        return nil
      end

      return new(**opts, &block)
    end

    def initialize(input: nil, output: nil, sample_rate:, frames_per_buffer: 0, flags: C::Constants::PA_NO_FLAG, &callback)
      raise ArgumentError, "callback block is required" unless callback

      @callback = callback
      @stream_ptr = FFI::MemoryPointer.new(:pointer)
      @input_params = StreamParametersBuilder.build(input)
      @output_params = StreamParametersBuilder.build(output)
      @ffi_callback = build_ffi_callback

      code = C::Functions.Pa_OpenStream(
        @stream_ptr,
        pointer_or_null(@input_params),
        pointer_or_null(@output_params),
        Float(sample_rate),
        Integer(frames_per_buffer),
        Integer(flags),
        @ffi_callback,
        FFI::Pointer::NULL
      )
      PortAudio.check_error!(code)

      @handle = @stream_ptr.read_pointer
      refresh_stream_info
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

    def time
      C::Functions.Pa_GetStreamTime(handle)
    end

    def cpu_load
      C::Functions.Pa_GetStreamCpuLoad(handle)
    end

    def on_finished(&block)
      raise ArgumentError, "block is required" unless block

      @finished_callback = block
      @ffi_finished_callback = FFI::Function.new(:void, [:pointer]) do |_user_data|
        @finished_callback.call
      end

      PortAudio.check_error!(
        C::Functions.Pa_SetStreamFinishedCallback(handle, @ffi_finished_callback)
      )
    end

    private

    def pointer_or_null(stream_parameters)
      return FFI::Pointer::NULL if stream_parameters.nil?

      stream_parameters.pointer
    end

    def build_ffi_callback
      FFI::Function.new(:int, %i[pointer pointer ulong pointer ulong pointer]) do |input_ptr, output_ptr, frame_count, time_info_ptr, status_flags, user_data|
        invoke_callback(input_ptr, output_ptr, frame_count, time_info_ptr, status_flags, user_data)
      end
    end

    def invoke_callback(input_ptr, output_ptr, frame_count, time_info_ptr, status_flags, user_data)
      time_info = if time_info_ptr.null?
                    nil
                  else
                    C::Structs::PaStreamCallbackTimeInfo.new(time_info_ptr)
                  end

      result = @callback.call(input_ptr, output_ptr, frame_count, time_info, status_flags, user_data)
      callback_result_to_code(result)
    rescue StandardError => e
      @callback_error = e
      C::Enums::STREAM_CALLBACK_RESULT_SYMBOL_TO_CODE[:paAbort]
    end

    def callback_result_to_code(result)
      case result
      when Symbol
        normalized = normalize_result_symbol(result)
        C::Enums::STREAM_CALLBACK_RESULT_SYMBOL_TO_CODE.fetch(normalized) do
          raise ArgumentError, "Unknown callback result: #{result.inspect}"
        end
      when Integer
        result
      else
        C::Enums::STREAM_CALLBACK_RESULT_SYMBOL_TO_CODE[:paContinue]
      end
    end

    def normalize_result_symbol(symbol)
      case symbol
      when :continue
        :paContinue
      when :complete
        :paComplete
      when :abort
        :paAbort
      else
        symbol
      end
    end

    def refresh_stream_info
      ptr = C::Functions.Pa_GetStreamInfo(handle)
      return if ptr.null?

      info = C::Structs::PaStreamInfo.new(ptr)
      @sample_rate = info[:sampleRate]
      @input_latency = info[:inputLatency]
      @output_latency = info[:outputLatency]
    end

    def handle
      raise StreamStoppedError, "stream is closed" if @handle.nil?

      @handle
    end
  end
end

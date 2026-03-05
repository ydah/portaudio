# frozen_string_literal: true

module PortAudio
  class Error < StandardError
    class << self
      def raise_for_error(code)
        return code if code.nil? || code >= 0

        message = error_message(code)
        klass = ERROR_MAP.fetch(code, Error)

        if klass == HostApiError
          host_info = last_host_error_info
          raise klass.new(code, message, host_info)
        end

        raise klass, "[#{code}] #{message}"
      end

      def warning_code?(code)
        WARNING_CODES.include?(code)
      end

      private

      def error_message(code)
        PortAudio::C::Functions.Pa_GetErrorText(code)
      rescue StandardError
        "Unknown PortAudio error"
      end

      def last_host_error_info
        ptr = PortAudio::C::Functions.Pa_GetLastHostErrorInfo
        return {} if ptr.nil? || ptr.null?

        info = PortAudio::C::Structs::PaHostErrorInfo.new(ptr)
        {
          host_api_type: PortAudio::C::Enums::HOST_API_TYPE_CODE_TO_SYMBOL[info[:hostApiType]] || info[:hostApiType],
          error_code: info[:errorCode],
          error_text: info[:errorText]
        }
      rescue StandardError
        {}
      end
    end
  end

  class LibraryNotLoadedError < Error; end
  class UnsupportedFunctionError < Error; end

  class NotInitializedError < Error; end
  class InvalidChannelCountError < Error; end
  class InvalidSampleRateError < Error; end
  class InvalidDeviceError < Error; end
  class InvalidFlagError < Error; end
  class FormatNotSupportedError < Error; end
  class BadIODeviceCombinationError < Error; end
  class InsufficientMemoryError < Error; end
  class BufferTooBigError < Error; end
  class BufferTooSmallError < Error; end
  class NullCallbackError < Error; end
  class BadStreamPointerError < Error; end
  class TimedOutError < Error; end
  class InternalError < Error; end
  class DeviceUnavailableError < Error; end
  class IncompatibleHostApiSpecificStreamInfoError < Error; end
  class StreamError < Error; end
  class StreamStoppedError < StreamError; end
  class StreamNotStoppedError < StreamError; end
  class InputOverflowError < StreamError; end
  class OutputUnderflowError < StreamError; end
  class HostApiNotFoundError < Error; end
  class InvalidHostApiError < Error; end
  class CannotReadFromCallbackStreamError < StreamError; end
  class CannotWriteToCallbackStreamError < StreamError; end
  class CannotReadFromOutputOnlyStreamError < StreamError; end
  class CannotWriteToInputOnlyStreamError < StreamError; end
  class IncompatibleStreamHostApiError < StreamError; end
  class BadBufferPointerError < Error; end
  class CannotInitializeRecursivelyError < Error; end
  class DeviceNotFoundError < Error; end

  class HostApiError < Error
    attr_reader :code, :host_error_info

    def initialize(code, message, host_error_info = {})
      @code = code
      @host_error_info = host_error_info
      details = host_error_info.empty? ? nil : "host=#{host_error_info.inspect}"
      super(["[#{code}] #{message}", details].compact.join(" "))
    end
  end

  ERROR_MAP = {
    -10000 => NotInitializedError,
    -9999 => HostApiError,
    -9998 => InvalidChannelCountError,
    -9997 => InvalidSampleRateError,
    -9996 => InvalidDeviceError,
    -9995 => InvalidFlagError,
    -9994 => FormatNotSupportedError,
    -9993 => BadIODeviceCombinationError,
    -9992 => InsufficientMemoryError,
    -9991 => BufferTooBigError,
    -9990 => BufferTooSmallError,
    -9989 => NullCallbackError,
    -9988 => BadStreamPointerError,
    -9987 => TimedOutError,
    -9986 => InternalError,
    -9985 => DeviceUnavailableError,
    -9984 => IncompatibleHostApiSpecificStreamInfoError,
    -9983 => StreamStoppedError,
    -9982 => StreamNotStoppedError,
    -9981 => InputOverflowError,
    -9980 => OutputUnderflowError,
    -9979 => HostApiNotFoundError,
    -9978 => InvalidHostApiError,
    -9977 => CannotReadFromCallbackStreamError,
    -9976 => CannotWriteToCallbackStreamError,
    -9975 => CannotReadFromOutputOnlyStreamError,
    -9974 => CannotWriteToInputOnlyStreamError,
    -9973 => IncompatibleStreamHostApiError,
    -9972 => BadBufferPointerError,
    -9971 => CannotInitializeRecursivelyError
  }.freeze

  WARNING_CODES = [
    -9981,
    -9980
  ].freeze
end

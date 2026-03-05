# frozen_string_literal: true

require "ffi"

module PortAudio
  module C
    module Enums
      extend FFI::Library

      PA_ERROR_CODE_VALUES = [
        :paNoError, 0,
        :paNotInitialized, -10000,
        :paUnanticipatedHostError, -9999,
        :paInvalidChannelCount, -9998,
        :paInvalidSampleRate, -9997,
        :paInvalidDevice, -9996,
        :paInvalidFlag, -9995,
        :paSampleFormatNotSupported, -9994,
        :paBadIODeviceCombination, -9993,
        :paInsufficientMemory, -9992,
        :paBufferTooBig, -9991,
        :paBufferTooSmall, -9990,
        :paNullCallback, -9989,
        :paBadStreamPtr, -9988,
        :paTimedOut, -9987,
        :paInternalError, -9986,
        :paDeviceUnavailable, -9985,
        :paIncompatibleHostApiSpecificStreamInfo, -9984,
        :paStreamIsStopped, -9983,
        :paStreamIsNotStopped, -9982,
        :paInputOverflowed, -9981,
        :paOutputUnderflowed, -9980,
        :paHostApiNotFound, -9979,
        :paInvalidHostApi, -9978,
        :paCanNotReadFromACallbackStream, -9977,
        :paCanNotWriteToACallbackStream, -9976,
        :paCanNotReadFromAnOutputOnlyStream, -9975,
        :paCanNotWriteToAnInputOnlyStream, -9974,
        :paIncompatibleStreamHostApi, -9973,
        :paBadBufferPtr, -9972,
        :paCanNotInitializeRecursively, -9971
      ].freeze

      PA_HOST_API_TYPE_VALUES = [
        :paInDevelopment, 0,
        :paDirectSound, 1,
        :paMME, 2,
        :paASIO, 3,
        :paSoundManager, 4,
        :paCoreAudio, 5,
        :paOSS, 7,
        :paALSA, 8,
        :paAL, 9,
        :paBeOS, 10,
        :paWDMKS, 11,
        :paJACK, 12,
        :paWASAPI, 13,
        :paAudioScienceHPI, 14,
        :paAudioIO, 15,
        :paPulseAudio, 16,
        :paSndio, 17
      ].freeze

      PA_STREAM_CALLBACK_RESULT_VALUES = [
        :paContinue, 0,
        :paComplete, 1,
        :paAbort, 2
      ].freeze

      PaErrorCode = enum(:pa_error_code, PA_ERROR_CODE_VALUES)
      PaHostApiTypeId = enum(:pa_host_api_type_id, PA_HOST_API_TYPE_VALUES)
      PaStreamCallbackResult = enum(:pa_stream_callback_result, PA_STREAM_CALLBACK_RESULT_VALUES)

      ERROR_CODE_SYMBOL_TO_CODE = PA_ERROR_CODE_VALUES.each_slice(2).to_h.freeze
      ERROR_CODE_CODE_TO_SYMBOL = ERROR_CODE_SYMBOL_TO_CODE.invert.freeze

      HOST_API_TYPE_SYMBOL_TO_CODE = PA_HOST_API_TYPE_VALUES.each_slice(2).to_h.freeze
      HOST_API_TYPE_CODE_TO_SYMBOL = HOST_API_TYPE_SYMBOL_TO_CODE.invert.freeze

      STREAM_CALLBACK_RESULT_SYMBOL_TO_CODE = PA_STREAM_CALLBACK_RESULT_VALUES.each_slice(2).to_h.freeze
      STREAM_CALLBACK_RESULT_CODE_TO_SYMBOL = STREAM_CALLBACK_RESULT_SYMBOL_TO_CODE.invert.freeze
    end
  end
end

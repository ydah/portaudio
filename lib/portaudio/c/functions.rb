# frozen_string_literal: true

require "ffi"

module PortAudio
  module C
    module Functions
      extend FFI::Library
      extend PortAudio::C::BindingHelpers

      PaStreamCallback = callback(
        :pa_stream_callback,
        %i[pointer pointer ulong pointer ulong pointer],
        :int
      )

      PaStreamFinishedCallback = callback(
        :pa_stream_finished_callback,
        [:pointer],
        :void
      )

      # Let the audio thread enter Ruby while PortAudio waits for callbacks.
      SIGNATURES = [
        { c_name: :Pa_GetVersion, args: [], returns: :int },
        { c_name: :Pa_GetVersionText, args: [], returns: :string },
        { c_name: :Pa_GetVersionInfo, args: [], returns: :pointer },

        { c_name: :Pa_Initialize, args: [], returns: :int },
        { c_name: :Pa_Terminate, args: [], returns: :int, options: { blocking: true } },

        { c_name: :Pa_GetHostApiCount, args: [], returns: :int },
        { c_name: :Pa_GetDefaultHostApi, args: [], returns: :int },
        { c_name: :Pa_GetHostApiInfo, args: [:int], returns: :pointer },
        { c_name: :Pa_HostApiTypeIdToHostApiIndex, args: [:int], returns: :int },
        { c_name: :Pa_HostApiDeviceIndexToDeviceIndex, args: %i[int int], returns: :int },

        { c_name: :Pa_GetErrorText, args: [:int], returns: :string },
        { c_name: :Pa_GetLastHostErrorInfo, args: [], returns: :pointer },

        { c_name: :Pa_GetDeviceCount, args: [], returns: :int },
        { c_name: :Pa_GetDefaultInputDevice, args: [], returns: :int },
        { c_name: :Pa_GetDefaultOutputDevice, args: [], returns: :int },
        { c_name: :Pa_GetDeviceInfo, args: [:int], returns: :pointer },

        { c_name: :Pa_IsFormatSupported, args: %i[pointer pointer double], returns: :int },
        {
          c_name: :Pa_OpenStream,
          args: %i[pointer pointer pointer double ulong ulong pa_stream_callback pointer],
          returns: :int
        },
        {
          c_name: :Pa_OpenDefaultStream,
          args: %i[pointer int int ulong double ulong pa_stream_callback pointer],
          returns: :int
        },
        { c_name: :Pa_CloseStream, args: [:pointer], returns: :int, options: { blocking: true } },
        {
          c_name: :Pa_SetStreamFinishedCallback,
          args: %i[pointer pa_stream_finished_callback],
          returns: :int
        },
        { c_name: :Pa_StartStream, args: [:pointer], returns: :int, options: { blocking: true } },
        { c_name: :Pa_StopStream, args: [:pointer], returns: :int, options: { blocking: true } },
        { c_name: :Pa_AbortStream, args: [:pointer], returns: :int, options: { blocking: true } },
        { c_name: :Pa_IsStreamStopped, args: [:pointer], returns: :int },
        { c_name: :Pa_IsStreamActive, args: [:pointer], returns: :int },
        { c_name: :Pa_GetStreamInfo, args: [:pointer], returns: :pointer },
        { c_name: :Pa_GetStreamTime, args: [:pointer], returns: :double },
        { c_name: :Pa_GetStreamCpuLoad, args: [:pointer], returns: :double },

        {
          c_name: :Pa_ReadStream,
          args: %i[pointer pointer ulong],
          returns: :int,
          options: { blocking: true }
        },
        {
          c_name: :Pa_WriteStream,
          args: %i[pointer pointer ulong],
          returns: :int,
          options: { blocking: true }
        },
        { c_name: :Pa_GetStreamReadAvailable, args: [:pointer], returns: :long },
        { c_name: :Pa_GetStreamWriteAvailable, args: [:pointer], returns: :long },

        { c_name: :Pa_GetSampleSize, args: [:ulong], returns: :int },
        { c_name: :Pa_Sleep, args: [:long], returns: :void, options: { blocking: true } }
      ].freeze

      define_lazy_functions(SIGNATURES)
    end
  end
end

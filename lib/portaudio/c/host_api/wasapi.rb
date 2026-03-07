# frozen_string_literal: true

require "ffi"
require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module WASAPI
        extend FFI::Library
        extend PortAudio::C::BindingHelpers

        SUPPORTED = /mingw|mswin/i.match?(RbConfig::CONFIG["host_os"])

        PA_WASAPI_EXCLUSIVE = 0x00000001
        PA_WASAPI_REDIRECT_HOST_PROCESSOR = 0x00000002
        PA_WASAPI_REDIRECT = PA_WASAPI_REDIRECT_HOST_PROCESSOR
        PA_WASAPI_USE_CHANNEL_MASK = 0x00000004
        PA_WASAPI_POLLED = 0x00000008
        PA_WASAPI_POLLING = PA_WASAPI_POLLED
        PA_WASAPI_THREAD_PRIORITY = 0x00000010
        PA_WASAPI_EXPLICIT_SAMPLE_FORMAT = 0x00000020
        PA_WASAPI_AUTO_CONVERT = 0x00000040
        PA_WASAPI_PASSTHROUGH = 0x00000080

        PA_WASAPI_STREAM_STATE_ERROR = 0x00000001
        PA_WASAPI_STREAM_STATE_THREAD_PREPARE = 0x00000002
        PA_WASAPI_STREAM_STATE_THREAD_START = 0x00000004
        PA_WASAPI_STREAM_STATE_THREAD_STOP = 0x00000008

        PA_WASAPI_THREAD_PRIORITY_VALUES = [
          :eThreadPriorityNone, 0,
          :eThreadPriorityAudio, 1,
          :eThreadPriorityCapture, 2,
          :eThreadPriorityDistribution, 3,
          :eThreadPriorityGames, 4,
          :eThreadPriorityPlayback, 5,
          :eThreadPriorityProAudio, 6,
          :eThreadPriorityWindowManager, 7
        ].freeze

        PA_WASAPI_DEVICE_ROLE_VALUES = [
          :eRoleRemoteNetworkDevice, 0,
          :eRoleSpeakers, 1,
          :eRoleLineLevel, 2,
          :eRoleHeadphones, 3,
          :eRoleMicrophone, 4,
          :eRoleHeadset, 5,
          :eRoleHandset, 6,
          :eRoleUnknownDigitalPassthrough, 7,
          :eRoleSPDIF, 8,
          :eRoleHDMI, 9,
          :eRoleUnknownFormFactor, 10
        ].freeze

        PA_WASAPI_JACK_CONNECTION_TYPE_VALUES = [
          :eJackConnTypeUnknown, 0,
          :eJackConnType3Point5mm, 1,
          :eJackConnTypeQuarter, 2,
          :eJackConnTypeAtapiInternal, 3,
          :eJackConnTypeRCA, 4,
          :eJackConnTypeOptical, 5,
          :eJackConnTypeOtherDigital, 6,
          :eJackConnTypeOtherAnalog, 7,
          :eJackConnTypeMultichannelAnalogDIN, 8,
          :eJackConnTypeXlrProfessional, 9,
          :eJackConnTypeRJ11Modem, 10,
          :eJackConnTypeCombination, 11
        ].freeze

        PA_WASAPI_JACK_GEO_LOCATION_VALUES = [
          :eJackGeoLocUnk, 0,
          :eJackGeoLocRear, 1,
          :eJackGeoLocFront, 2,
          :eJackGeoLocLeft, 3,
          :eJackGeoLocRight, 4,
          :eJackGeoLocTop, 5,
          :eJackGeoLocBottom, 6,
          :eJackGeoLocRearPanel, 7,
          :eJackGeoLocRiser, 8,
          :eJackGeoLocInsideMobileLid, 9,
          :eJackGeoLocDrivebay, 10,
          :eJackGeoLocHDMI, 11,
          :eJackGeoLocOutsideMobileLid, 12,
          :eJackGeoLocATAPI, 13,
          :eJackGeoLocReserved5, 14,
          :eJackGeoLocReserved6, 15
        ].freeze

        PA_WASAPI_JACK_GEN_LOCATION_VALUES = [
          :eJackGenLocPrimaryBox, 0,
          :eJackGenLocInternal, 1,
          :eJackGenLocSeparate, 2,
          :eJackGenLocOther, 3
        ].freeze

        PA_WASAPI_JACK_PORT_CONNECTION_VALUES = [
          :eJackPortConnJack, 0,
          :eJackPortConnIntegratedDevice, 1,
          :eJackPortConnBothIntegratedAndJack, 2,
          :eJackPortConnUnknown, 3
        ].freeze

        PA_WASAPI_STREAM_CATEGORY_VALUES = [
          :eAudioCategoryOther, 0,
          :eAudioCategoryCommunications, 3,
          :eAudioCategoryAlerts, 4,
          :eAudioCategorySoundEffects, 5,
          :eAudioCategoryGameEffects, 6,
          :eAudioCategoryGameMedia, 7,
          :eAudioCategoryGameChat, 8,
          :eAudioCategorySpeech, 9,
          :eAudioCategoryMovie, 10,
          :eAudioCategoryMedia, 11
        ].freeze

        PA_WASAPI_STREAM_OPTION_VALUES = [
          :eStreamOptionNone, 0,
          :eStreamOptionRaw, 1,
          :eStreamOptionMatchFormat, 2
        ].freeze

        PA_WASAPI_PASSTHROUGH_FORMAT_VALUES = [
          :ePassthroughFormatPcmIec60958, 0x00000000,
          :ePassthroughFormatDolbyDigital, 0x00920000,
          :ePassthroughFormatMpeg1, 0x00030cea,
          :ePassthroughFormatMpeg3, 0x00040cea,
          :ePassthroughFormatMpeg2, 0x00050cea,
          :ePassthroughFormatAac, 0x00060cea,
          :ePassthroughFormatDts, 0x00080cea,
          :ePassthroughFormatDolbyDigitalPlus, 0x000a0cea,
          :ePassthroughFormatDolbyDigitalPlusAtmos, 0x010a0cea,
          :ePassthroughFormatDtsHd, 0x000b0cea,
          :ePassthroughFormatDtsXE1, 0x010b0cea,
          :ePassthroughFormatDtsXE2, 0x030b0cea,
          :ePassthroughFormatDolbyMlp, 0x000c0cea,
          :ePassthroughFormatDolbyMat20, 0x010c0cea,
          :ePassthroughFormatDolbyMat21, 0x030c0cea,
          :ePassthroughFormatWmaPro, 0x01640000,
          :ePassthroughFormatAtrac, 0x00080cea,
          :ePassthroughFormatOneBitAudio, 0x00090cea,
          :ePassthroughFormatDst, 0x000d0cea
        ].freeze

        PaWasapiThreadPriority = enum(:pa_wasapi_thread_priority, PA_WASAPI_THREAD_PRIORITY_VALUES)
        PaWasapiDeviceRole = enum(:pa_wasapi_device_role, PA_WASAPI_DEVICE_ROLE_VALUES)
        PaWasapiJackConnectionType = enum(:pa_wasapi_jack_connection_type, PA_WASAPI_JACK_CONNECTION_TYPE_VALUES)
        PaWasapiJackGeoLocation = enum(:pa_wasapi_jack_geo_location, PA_WASAPI_JACK_GEO_LOCATION_VALUES)
        PaWasapiJackGenLocation = enum(:pa_wasapi_jack_gen_location, PA_WASAPI_JACK_GEN_LOCATION_VALUES)
        PaWasapiJackPortConnection = enum(:pa_wasapi_jack_port_connection, PA_WASAPI_JACK_PORT_CONNECTION_VALUES)
        PaWasapiStreamCategory = enum(:pa_wasapi_stream_category, PA_WASAPI_STREAM_CATEGORY_VALUES)
        PaWasapiStreamOption = enum(:pa_wasapi_stream_option, PA_WASAPI_STREAM_OPTION_VALUES)
        PaWasapiPassthroughFormat = enum(:pa_wasapi_passthrough_format, PA_WASAPI_PASSTHROUGH_FORMAT_VALUES)

        THREAD_PRIORITY_SYMBOL_TO_CODE = PA_WASAPI_THREAD_PRIORITY_VALUES.each_slice(2).to_h.freeze
        THREAD_PRIORITY_CODE_TO_SYMBOL = THREAD_PRIORITY_SYMBOL_TO_CODE.invert.freeze
        DEVICE_ROLE_SYMBOL_TO_CODE = PA_WASAPI_DEVICE_ROLE_VALUES.each_slice(2).to_h.freeze
        DEVICE_ROLE_CODE_TO_SYMBOL = DEVICE_ROLE_SYMBOL_TO_CODE.invert.freeze

        PaWasapiHostProcessorCallback = callback(
          :pa_wasapi_host_processor_callback,
          %i[pointer long pointer long pointer],
          :void
        )

        PaWasapiStreamStateCallback = callback(
          :pa_wasapi_stream_state_callback,
          %i[pointer uint uint pointer],
          :void
        )

        class PaWasapiJackDescription < FFI::Struct
          layout :channelMapping, :ulong,
                 :color, :ulong,
                 :connectionType, :int,
                 :geoLocation, :int,
                 :genLocation, :int,
                 :portConnection, :int,
                 :isConnected, :uint
        end

        class PaWasapiStreamPassthrough < FFI::Struct
          layout :formatId, :int,
                 :encodedSamplesPerSec, :uint,
                 :encodedChannelCount, :uint,
                 :averageBytesPerSec, :uint
        end

        class PaWasapiStreamInfo < FFI::Struct
          layout :size, :ulong,
                 :hostApiType, :int,
                 :version, :ulong,
                 :flags, :ulong,
                 :channelMask, :ulong,
                 :hostProcessorOutput, :pointer,
                 :hostProcessorInput, :pointer,
                 :threadPriority, :int,
                 :streamCategory, :int,
                 :streamOption, :int,
                 :passthrough, PaWasapiStreamPassthrough.by_value
        end

        SIGNATURES = [
          { c_name: :PaWasapi_GetAudioClient, args: %i[pointer pointer int], returns: :int },
          { c_name: :PaWasapi_UpdateDeviceList, args: [], returns: :int },
          { c_name: :PaWasapi_GetDeviceCurrentFormat, args: %i[pointer pointer uint int], returns: :int },
          { c_name: :PaWasapi_GetDeviceDefaultFormat, args: %i[pointer uint int], returns: :int },
          { c_name: :PaWasapi_GetDeviceMixFormat, args: %i[pointer uint int], returns: :int },
          { c_name: :PaWasapi_GetDeviceRole, args: [:int], returns: :int },
          { c_name: :PaWasapi_GetIMMDevice, args: %i[int pointer], returns: :int },
          { c_name: :PaWasapi_IsLoopback, args: [:int], returns: :int },
          { c_name: :PaWasapi_ThreadPriorityBoost, args: %i[pointer pa_wasapi_thread_priority], returns: :int },
          { c_name: :PaWasapi_ThreadPriorityRevert, args: [:pointer], returns: :int },
          { c_name: :PaWasapi_GetFramesPerHostBuffer, args: %i[pointer pointer pointer], returns: :int },
          { c_name: :PaWasapi_GetJackCount, args: %i[int pointer], returns: :int },
          { c_name: :PaWasapi_GetJackDescription, args: %i[int int pointer], returns: :int },
          {
            c_name: :PaWasapi_SetStreamStateHandler,
            args: %i[pointer pa_wasapi_stream_state_callback pointer],
            returns: :int
          },
          { c_name: :PaWasapiWinrt_SetDefaultDeviceId, args: %i[pointer int], returns: :int },
          {
            c_name: :PaWasapiWinrt_PopulateDeviceList,
            args: %i[pointer pointer pointer uint int],
            returns: :int
          }
        ].freeze

        if SUPPORTED
          define_lazy_functions(SIGNATURES)
        else
          define_unsupported_functions(SIGNATURES, "WASAPI extension is available only on Windows")
        end
      end
    end
  end
end

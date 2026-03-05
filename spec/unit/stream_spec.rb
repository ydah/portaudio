# frozen_string_literal: true

RSpec.describe PortAudio::Stream do
  let(:stream_info) do
    info = PortAudio::C::Structs::PaStreamInfo.new
    info[:sampleRate] = 48_000.0
    info[:inputLatency] = 0.01
    info[:outputLatency] = 0.02
    info
  end

  before do
    allow(PortAudio::C::Functions).to receive(:Pa_OpenStream) do |stream_ptr, *_rest|
      stream_ptr.write_pointer(FFI::Pointer.new(12_345))
      0
    end
    allow(PortAudio::C::Functions).to receive(:Pa_GetStreamInfo).and_return(stream_info.pointer)
    allow(PortAudio::C::Functions).to receive(:Pa_StartStream).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_StopStream).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_AbortStream).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_CloseStream).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_IsStreamActive).and_return(1)
    allow(PortAudio::C::Functions).to receive(:Pa_IsStreamStopped).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_GetStreamTime).and_return(1.5)
    allow(PortAudio::C::Functions).to receive(:Pa_GetStreamCpuLoad).and_return(0.3)
    allow(PortAudio::C::Functions).to receive(:Pa_SetStreamFinishedCallback).and_return(0)
  end

  it "opens, controls and closes a callback stream" do
    stream = described_class.new(sample_rate: 48_000.0) { :paContinue }

    expect(stream.sample_rate).to eq(48_000.0)
    expect(stream.active?).to eq(true)

    stream.start
    stream.stop
    stream.abort
    stream.close

    expect(stream.closed?).to eq(true)
  end

  it "converts callback symbols to native callback result values" do
    stream = described_class.new(sample_rate: 48_000.0) { :complete }
    callback = stream.instance_variable_get(:@ffi_callback)
    time_info = PortAudio::C::Structs::PaStreamCallbackTimeInfo.new

    result = callback.call(
      FFI::Pointer::NULL,
      FFI::Pointer::NULL,
      64,
      time_info.pointer,
      0,
      FFI::Pointer::NULL
    )

    expect(result).to eq(PortAudio::C::Enums::STREAM_CALLBACK_RESULT_SYMBOL_TO_CODE[:paComplete])
  end

  it "aborts when callback raises" do
    stream = described_class.new(sample_rate: 48_000.0) { raise "callback failure" }
    callback = stream.instance_variable_get(:@ffi_callback)

    result = callback.call(
      FFI::Pointer::NULL,
      FFI::Pointer::NULL,
      64,
      FFI::Pointer::NULL,
      0,
      FFI::Pointer::NULL
    )

    expect(result).to eq(PortAudio::C::Enums::STREAM_CALLBACK_RESULT_SYMBOL_TO_CODE[:paAbort])
    expect(stream.callback_error.message).to eq("callback failure")
  end
end

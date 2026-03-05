# frozen_string_literal: true

RSpec.describe PortAudio::BlockingStream do
  before do
    allow(PortAudio::C::Functions).to receive(:Pa_OpenStream) do |stream_ptr, *_rest|
      stream_ptr.write_pointer(FFI::Pointer.new(22_222))
      0
    end
    allow(PortAudio::C::Functions).to receive(:Pa_StartStream).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_StopStream).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_AbortStream).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_CloseStream).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_IsStreamActive).and_return(1)
    allow(PortAudio::C::Functions).to receive(:Pa_IsStreamStopped).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_GetStreamReadAvailable).and_return(64)
    allow(PortAudio::C::Functions).to receive(:Pa_GetStreamWriteAvailable).and_return(64)
    allow(PortAudio::C::Functions).to receive(:Pa_GetSampleSize).and_return(4)
  end

  it "reads data from input stream" do
    expected = [0.1, -0.1].pack("e*")
    allow(PortAudio::C::Functions).to receive(:Pa_ReadStream) do |_stream, buffer, _frames|
      buffer.put_bytes(0, expected)
      0
    end

    stream = described_class.new(input: { device: 0, channels: 1, format: :float32 }, sample_rate: 48_000.0)
    result = stream.read(2)

    expect(result).to eq(expected)
  end

  it "writes array data to output stream" do
    written = nil
    allow(PortAudio::C::Functions).to receive(:Pa_WriteStream) do |_stream, buffer, frames|
      written = buffer.read_bytes(4)
      expect(frames).to eq(2)
      0
    end

    stream = described_class.new(output: { device: 0, channels: 1, format: :int16 }, sample_rate: 44_100.0)
    frames = stream.write([1.0, -1.0], 2)

    expect(frames).to eq(2)
    expect(written.bytesize).to eq(4)
  end

  it "stores warning codes when strict mode is off" do
    allow(PortAudio::C::Functions).to receive(:Pa_ReadStream).and_return(-9981)

    stream = described_class.new(input: { device: 0, channels: 1, format: :float32 }, sample_rate: 44_100.0)
    stream.read(1, strict: false)

    expect(stream.last_warning).to eq(-9981)
  end

  it "raises warning codes when strict mode is on" do
    allow(PortAudio::C::Functions).to receive(:Pa_ReadStream).and_return(-9981)

    stream = described_class.new(input: { device: 0, channels: 1, format: :float32 }, sample_rate: 44_100.0)

    expect do
      stream.read(1, strict: true)
    end.to raise_error(PortAudio::InputOverflowError)
  end
end

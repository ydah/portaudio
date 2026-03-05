# frozen_string_literal: true

RSpec.describe PortAudio::Buffer do
  before do
    allow(PortAudio::C::Functions).to receive(:Pa_GetSampleSize).and_return(4)
  end

  it "writes and reads float32 values" do
    buffer = described_class.new(frames: 2, channels: 1, format: :float32)
    buffer.write_floats([0.5, -0.5])

    data = buffer.to_float_array
    expect(data[0]).to be_within(0.001).of(0.5)
    expect(data[1]).to be_within(0.001).of(-0.5)
  end

  it "converts int16 to float array" do
    buffer = described_class.new(frames: 2, channels: 1, format: :int16)
    buffer.write_floats([1.0, -1.0])

    data = buffer.to_float_array
    expect(data[0]).to be_within(0.01).of(1.0)
    expect(data[1]).to be_within(0.01).of(-1.0)
  end
end

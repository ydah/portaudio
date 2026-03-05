# frozen_string_literal: true

RSpec.describe PortAudio::Device do
  def build_device_info(name: "Built-in Output", host_api: 0, input: 1, output: 2)
    info = PortAudio::C::Structs::PaDeviceInfo.new
    name_ptr = FFI::MemoryPointer.from_string(name)
    @allocated_strings ||= []
    @allocated_strings << name_ptr

    info.pointer.put_pointer(info.class.offset_of(:name), name_ptr)
    info[:hostApi] = host_api
    info[:maxInputChannels] = input
    info[:maxOutputChannels] = output
    info[:defaultLowInputLatency] = 0.01
    info[:defaultLowOutputLatency] = 0.02
    info[:defaultHighInputLatency] = 0.1
    info[:defaultHighOutputLatency] = 0.2
    info[:defaultSampleRate] = 44_100.0
    info
  end

  before do
    allow(PortAudio::C::Functions).to receive(:Pa_GetDeviceCount).and_return(2)
    allow(PortAudio::C::Functions).to receive(:Pa_GetDefaultInputDevice).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_GetDefaultOutputDevice).and_return(1)
    allow(PortAudio::C::Functions).to receive(:Pa_GetDeviceInfo).and_return(build_device_info.pointer)
  end

  it "reads device count" do
    expect(described_class.count).to eq(2)
  end

  it "builds a device from native info" do
    device = described_class.new(0)

    expect(device.index).to eq(0)
    expect(device.name).to eq("Built-in Output")
    expect(device.input?).to eq(true)
    expect(device.output?).to eq(true)
  end

  it "filters by device name" do
    devices = described_class.find_by_name("built")

    expect(devices.size).to eq(2)
  end

  it "returns nil when default device does not exist" do
    allow(PortAudio::C::Functions).to receive(:Pa_GetDefaultInputDevice)
      .and_return(PortAudio::C::Constants::PA_NO_DEVICE)

    expect(described_class.default_input).to be_nil
  end
end

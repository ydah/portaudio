# frozen_string_literal: true

RSpec.describe PortAudio::HostAPI do
  def build_host_api_info
    info = PortAudio::C::Structs::PaHostApiInfo.new
    name_ptr = FFI::MemoryPointer.from_string("Core Audio")
    @allocated_strings ||= []
    @allocated_strings << name_ptr

    info[:type] = PortAudio::C::Enums::HOST_API_TYPE_SYMBOL_TO_CODE[:paCoreAudio]
    info.pointer.put_pointer(info.class.offset_of(:name), name_ptr)
    info[:deviceCount] = 2
    info[:defaultInputDevice] = 0
    info[:defaultOutputDevice] = 1
    info
  end

  before do
    allow(PortAudio::C::Functions).to receive(:Pa_GetHostApiCount).and_return(1)
    allow(PortAudio::C::Functions).to receive(:Pa_GetDefaultHostApi).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_GetHostApiInfo).and_return(build_host_api_info.pointer)
    allow(PortAudio::C::Functions).to receive(:Pa_HostApiTypeIdToHostApiIndex).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_HostApiDeviceIndexToDeviceIndex) { |_host, idx| idx }

    device_info = PortAudio::C::Structs::PaDeviceInfo.new
    device_name_ptr = FFI::MemoryPointer.from_string("Device")
    @allocated_strings ||= []
    @allocated_strings << device_name_ptr

    device_info.pointer.put_pointer(device_info.class.offset_of(:name), device_name_ptr)
    device_info[:hostApi] = 0
    device_info[:maxInputChannels] = 1
    device_info[:maxOutputChannels] = 1
    device_info[:defaultSampleRate] = 48_000.0
    allow(PortAudio::C::Functions).to receive(:Pa_GetDeviceInfo).and_return(device_info.pointer)
  end

  it "reads all host APIs" do
    expect(described_class.all.map(&:name)).to eq(["Core Audio"])
  end

  it "finds host api by type symbol" do
    host_api = described_class.find_by_type(:paCoreAudio)

    expect(host_api.type).to eq(:paCoreAudio)
  end

  it "lists mapped devices" do
    host_api = described_class.default

    expect(host_api.devices.size).to eq(2)
  end
end

# frozen_string_literal: true

RSpec.describe PortAudio::C::HostAPI::WASAPI do
  it "exposes all configured API method entry points" do
    described_class::SIGNATURES.each do |signature|
      expect(described_class).to respond_to(signature.fetch(:ruby_name, signature[:c_name]))
    end
  end

  it "defines WASAPI-specific constants, callbacks, and structs" do
    expect(described_class::PA_WASAPI_EXPLICIT_SAMPLE_FORMAT).to eq(0x20)
    expect(described_class::PA_WASAPI_AUTO_CONVERT).to eq(0x40)
    expect(described_class::PA_WASAPI_PASSTHROUGH).to eq(0x80)
    expect(described_class::DEVICE_ROLE_CODE_TO_SYMBOL[9]).to eq(:eRoleHDMI)
    expect(described_class::THREAD_PRIORITY_SYMBOL_TO_CODE[:eThreadPriorityProAudio]).to eq(6)
    expect(described_class.const_defined?(:PaWasapiHostProcessorCallback)).to eq(true)
    expect(described_class.const_defined?(:PaWasapiStreamStateCallback)).to eq(true)
    expect(described_class.const_defined?(:PaWasapiJackDescription)).to eq(true)
    expect(described_class.const_defined?(:PaWasapiStreamPassthrough)).to eq(true)
    expect(described_class::PaWasapiStreamInfo.members).to include(
      :streamCategory,
      :streamOption,
      :passthrough
    )
  end

  it "uses corrected signatures for format and buffer helpers" do
    default_format = described_class::SIGNATURES.find { |signature| signature[:c_name] == :PaWasapi_GetDeviceDefaultFormat }
    frames_per_host_buffer = described_class::SIGNATURES.find { |signature| signature[:c_name] == :PaWasapi_GetFramesPerHostBuffer }

    expect(default_format[:args]).to eq(%i[pointer uint int])
    expect(frames_per_host_buffer[:args]).to eq(%i[pointer pointer pointer])
  end
end

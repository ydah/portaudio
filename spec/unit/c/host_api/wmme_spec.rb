# frozen_string_literal: true

RSpec.describe PortAudio::C::HostAPI::WMME do
  it "exposes all configured API method entry points" do
    described_class::SIGNATURES.each do |signature|
      expect(described_class).to respond_to(signature.fetch(:ruby_name, signature[:c_name]))
    end
  end

  it "defines WMME-specific constants and structs" do
    expect(described_class::PA_WIN_MME_USE_MULTIPLE_DEVICES).to eq(0x02)
    expect(described_class::PA_WIN_MME_WAVE_FORMAT_WMA_SPDIF).to eq(0x20)
    expect(described_class.const_defined?(:PaWinMmeDeviceAndChannelCount)).to eq(true)
    expect(described_class.const_defined?(:PaWinMmeStreamInfo)).to eq(true)
  end
end

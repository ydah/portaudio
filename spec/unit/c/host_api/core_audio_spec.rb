# frozen_string_literal: true

RSpec.describe PortAudio::C::HostAPI::CoreAudio do
  it "exposes all configured API method entry points" do
    described_class::SIGNATURES.each do |signature|
      expect(described_class).to respond_to(signature.fetch(:ruby_name, signature[:c_name]))
    end
  end

  it "defines CoreAudio conversion and preset constants" do
    expect(described_class::PA_MAC_CORE_CONVERSION_QUALITY_MEDIUM).to eq(0x0200)
    expect(described_class::PA_MAC_CORE_CONVERSION_QUALITY_LOW).to eq(0x0300)
    expect(described_class::PA_MAC_CORE_PLAY_NICE).to eq(0x00)
    expect(described_class::PA_MAC_CORE_PRO).to eq(0x01)
    expect(described_class::PA_MAC_CORE_MINIMIZE_CPU_BUT_PLAY_NICE).to eq(0x0100)
    expect(described_class::PA_MAC_CORE_MINIMIZE_CPU).to eq(0x0101)
  end
end

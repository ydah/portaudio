# frozen_string_literal: true

RSpec.describe PortAudio::C::HostAPI::WDMKS do
  it "defines WDMKS-specific constants and structs" do
    expect(described_class::PA_WIN_WDMKS_OVERRIDE_FRAMESIZE).to eq(0x01)
    expect(described_class::PA_WIN_WDMKS_USE_GIVEN_CHANNEL_MASK).to eq(0x02)
    expect(described_class::WDMKS_TYPE_SYMBOL_TO_CODE[:Type_kWaveRT]).to eq(2)
    expect(described_class::WDMKS_SUBTYPE_CODE_TO_SYMBOL[1]).to eq(:SubType_kNotification)
    expect(described_class.const_defined?(:PaWinWDMKSInfo)).to eq(true)
    expect(described_class.const_defined?(:PaWinWDMKSDeviceInfo)).to eq(true)
    expect(described_class.const_defined?(:PaWDMKSSpecificStreamInfo)).to eq(true)
  end
end

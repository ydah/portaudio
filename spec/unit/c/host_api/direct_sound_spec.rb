# frozen_string_literal: true

RSpec.describe PortAudio::C::HostAPI::DirectSound do
  it "defines DirectSound-specific constants and structs" do
    expect(described_class::PA_WIN_DIRECT_SOUND_USE_LOW_LEVEL_LATENCY_PARAMETERS).to eq(0x01)
    expect(described_class::PA_WIN_DIRECT_SOUND_USE_CHANNEL_MASK).to eq(0x04)
    expect(described_class.const_defined?(:PaWinDirectSoundStreamInfo)).to eq(true)
  end
end

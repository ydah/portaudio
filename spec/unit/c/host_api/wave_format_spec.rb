# frozen_string_literal: true

RSpec.describe PortAudio::C::HostAPI::WaveFormat do
  it "exposes all configured API method entry points" do
    described_class::SIGNATURES.each do |signature|
      expect(described_class).to respond_to(signature.fetch(:ruby_name, signature[:c_name]))
    end
  end

  it "defines wave format constants and structs" do
    expect(described_class::PAWIN_SPEAKER_STEREO).to eq(
      described_class::PAWIN_SPEAKER_FRONT_LEFT | described_class::PAWIN_SPEAKER_FRONT_RIGHT
    )
    expect(described_class::PAWIN_WAVE_FORMAT_PCM).to eq(1)
    expect(described_class.const_defined?(:PaWinWaveFormat)).to eq(true)
  end
end

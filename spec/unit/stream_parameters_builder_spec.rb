# frozen_string_literal: true

RSpec.describe PortAudio::StreamParametersBuilder do
  describe ".build" do
    it "builds PaStreamParameters from a hash" do
      device = instance_double(PortAudio::Device, index: 7)

      params = described_class.build(
        device: device,
        channels: 2,
        format: :int16,
        latency: 0.25
      )

      expect(params[:device]).to eq(7)
      expect(params[:channelCount]).to eq(2)
      expect(params[:sampleFormat]).to eq(PortAudio::C::Constants::PA_INT16)
      expect(params[:suggestedLatency]).to eq(0.25)
    end
  end

  describe ".resolve_sample_format" do
    it "accepts symbol and integer formats" do
      expect(described_class.resolve_sample_format(:float32)).to eq(PortAudio::C::Constants::PA_FLOAT32)
      expect(described_class.resolve_sample_format(123)).to eq(123)
    end

    it "raises for unknown format" do
      expect { described_class.resolve_sample_format(:bad) }.to raise_error(ArgumentError)
    end
  end
end

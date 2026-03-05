# frozen_string_literal: true

RSpec.describe PortAudio::C::Constants do
  it "contains the sample size map" do
    expect(described_class::SAMPLE_SIZE[described_class::PA_FLOAT32]).to eq(4)
    expect(described_class::SAMPLE_SIZE[described_class::PA_INT16]).to eq(2)
  end

  it "maps sample format symbols" do
    expect(described_class::SYMBOL_TO_SAMPLE_FORMAT[:float32]).to eq(described_class::PA_FLOAT32)
    expect(described_class::SYMBOL_TO_SAMPLE_FORMAT[:int16]).to eq(described_class::PA_INT16)
  end
end

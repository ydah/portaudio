# frozen_string_literal: true

RSpec.describe PortAudio::C::Functions do
  it "exposes all configured API method entry points" do
    described_class::SIGNATURES.each do |signature|
      expect(described_class).to respond_to(signature[:c_name])
    end
  end

  it "defines callback types" do
    expect(described_class.const_defined?(:PaStreamCallback)).to eq(true)
    expect(described_class.const_defined?(:PaStreamFinishedCallback)).to eq(true)
  end
end

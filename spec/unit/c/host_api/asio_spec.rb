# frozen_string_literal: true

RSpec.describe PortAudio::C::HostAPI::ASIO do
  it "exposes all configured API method entry points" do
    described_class::SIGNATURES.each do |signature|
      expect(described_class).to respond_to(signature.fetch(:ruby_name, signature[:c_name]))
    end
  end

  it "defines ASIO-specific constants and structs" do
    expect(described_class::PA_ASIO_USE_CHANNEL_SELECTORS).to eq(0x01)
    expect(described_class.const_defined?(:PaAsioStreamInfo)).to eq(true)
  end
end

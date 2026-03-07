# frozen_string_literal: true

RSpec.describe PortAudio::C::HostAPI::PulseAudio do
  it "exposes all configured API method entry points" do
    described_class::SIGNATURES.each do |signature|
      expect(described_class).to respond_to(signature.fetch(:ruby_name, signature[:c_name]))
    end
  end
end

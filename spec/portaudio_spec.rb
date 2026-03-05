# frozen_string_literal: true

RSpec.describe PortAudio do
  before do
    described_class.instance_variable_set(:@init_count, 0)
    allow(PortAudio::C::Functions).to receive(:Pa_Initialize).and_return(0)
    allow(PortAudio::C::Functions).to receive(:Pa_Terminate).and_return(0)
  end

  it "has a version number" do
    expect(PortAudio::VERSION).not_to be_nil
  end

  it "keeps compatibility alias" do
    expect(Portaudio).to be(PortAudio)
  end

  it "increments and decrements init count safely" do
    described_class.init
    described_class.init

    expect(described_class.init_count).to eq(2)
    expect(PortAudio::C::Functions).to have_received(:Pa_Initialize).once

    described_class.terminate
    described_class.terminate

    expect(described_class.init_count).to eq(0)
    expect(PortAudio::C::Functions).to have_received(:Pa_Terminate).once
  end

  it "terminates in with_portaudio even when block raises" do
    expect do
      described_class.with_portaudio do
        raise "boom"
      end
    end.to raise_error("boom")

    expect(described_class.init_count).to eq(0)
    expect(PortAudio::C::Functions).to have_received(:Pa_Initialize).once
    expect(PortAudio::C::Functions).to have_received(:Pa_Terminate).once
  end
end

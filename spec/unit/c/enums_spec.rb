# frozen_string_literal: true

RSpec.describe PortAudio::C::Enums do
  it "maps known error symbols to codes" do
    expect(described_class::ERROR_CODE_SYMBOL_TO_CODE[:paNotInitialized]).to eq(-10_000)
    expect(described_class::ERROR_CODE_CODE_TO_SYMBOL[-9_985]).to eq(:paDeviceUnavailable)
  end

  it "maps known host api symbols to codes" do
    expect(described_class::HOST_API_TYPE_SYMBOL_TO_CODE[:paALSA]).to eq(8)
    expect(described_class::HOST_API_TYPE_CODE_TO_SYMBOL[5]).to eq(:paCoreAudio)
  end

  it "maps stream callback symbols" do
    expect(described_class::STREAM_CALLBACK_RESULT_SYMBOL_TO_CODE[:paContinue]).to eq(0)
    expect(described_class::STREAM_CALLBACK_RESULT_CODE_TO_SYMBOL[2]).to eq(:paAbort)
  end
end

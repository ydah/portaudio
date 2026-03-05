# frozen_string_literal: true

RSpec.describe PortAudio::Error do
  it "raises mapped error classes" do
    expect do
      PortAudio.check_error!(-9996)
    end.to raise_error(PortAudio::InvalidDeviceError, /-9996/)
  end

  it "raises host api error with additional information" do
    host_error = PortAudio::C::Structs::PaHostErrorInfo.new
    error_text_ptr = FFI::MemoryPointer.from_string("native host error")
    host_error[:hostApiType] = PortAudio::C::Enums::HOST_API_TYPE_SYMBOL_TO_CODE[:paALSA]
    host_error[:errorCode] = 123
    host_error.pointer.put_pointer(host_error.class.offset_of(:errorText), error_text_ptr)

    allow(PortAudio::C::Functions).to receive(:Pa_GetLastHostErrorInfo).and_return(host_error.pointer)

    expect do
      PortAudio.check_error!(-9999)
    end.to raise_error(PortAudio::HostApiError) { |error|
      expect(error.host_error_info[:error_code]).to eq(123)
      expect(error.host_error_info[:error_text]).to eq("native host error")
    }
  end

  it "recognizes warning level errors" do
    expect(described_class.warning_code?(-9981)).to eq(true)
    expect(described_class.warning_code?(-9980)).to eq(true)
    expect(described_class.warning_code?(-9996)).to eq(false)
  end
end

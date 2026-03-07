# frozen_string_literal: true

RSpec.describe PortAudio::C do
  describe ".default_library_names" do
    before do
      allow(RbConfig::CONFIG).to receive(:[]).and_call_original
      allow(RbConfig::CONFIG).to receive(:[]).with("host_os").and_return(host_os)
    end

    let(:host_os) { "mingw-ucrt" }

    it "includes common Windows PortAudio DLL names" do
      expect(described_class.default_library_names).to eq(
        ["portaudio.dll", "libportaudio.dll", "libportaudio-2.dll", "portaudio_x64.dll"]
      )
    end
  end
end

# frozen_string_literal: true

RSpec.describe "Device enumeration", :integration do
  it "enumerates devices on a real system" do
    skip "Set PORTAUDIO_RUN_INTEGRATION=1 to run integration specs" unless ENV["PORTAUDIO_RUN_INTEGRATION"] == "1"

    PortAudio.with_portaudio do
      expect(PortAudio::Device.all).to be_an(Array)
    end
  end
end

# frozen_string_literal: true

RSpec.describe "Blocking playback", :integration do
  it "opens and starts a blocking output stream" do
    skip "Set PORTAUDIO_RUN_INTEGRATION=1 to run integration specs" unless ENV["PORTAUDIO_RUN_INTEGRATION"] == "1"

    PortAudio.with_portaudio do
      default_device = PortAudio::Device.default_output
      skip "No default output device" unless default_device

      stream = PortAudio::BlockingStream.new(
        output: { device: default_device.index, channels: 1, format: :float32 },
        sample_rate: default_device.default_sample_rate,
        frames_per_buffer: 128
      )
      stream.start
      stream.stop
      stream.close
    end
  end
end

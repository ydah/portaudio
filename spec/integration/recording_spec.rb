# frozen_string_literal: true

RSpec.describe "Recording", :integration do
  it "reads from default input stream" do
    skip "Set PORTAUDIO_RUN_INTEGRATION=1 to run integration specs" unless ENV["PORTAUDIO_RUN_INTEGRATION"] == "1"

    PortAudio.with_portaudio do
      default_device = PortAudio::Device.default_input
      skip "No default input device" unless default_device

      stream = PortAudio::BlockingStream.new(
        input: { device: default_device.index, channels: 1, format: :float32 },
        sample_rate: default_device.default_sample_rate,
        frames_per_buffer: 128
      )

      stream.start
      chunk = stream.read(128)
      stream.stop
      stream.close

      expect(chunk.bytesize).to be > 0
    end
  end
end

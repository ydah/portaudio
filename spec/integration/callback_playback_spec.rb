# frozen_string_literal: true

RSpec.describe "Callback playback", :integration do
  it "opens callback stream and runs callback" do
    skip "Set PORTAUDIO_RUN_INTEGRATION=1 to run integration specs" unless ENV["PORTAUDIO_RUN_INTEGRATION"] == "1"

    PortAudio.with_portaudio do
      default_device = PortAudio::Device.default_output
      skip "No default output device" unless default_device

      played = false
      stream = PortAudio::Stream.new(
        output: { device: default_device.index, channels: 1, format: :float32 },
        sample_rate: default_device.default_sample_rate,
        frames_per_buffer: 128
      ) do |_in_ptr, out_ptr, frame_count, _time_info, _status, _user_data|
        out_ptr.put_array_of_float(0, Array.new(frame_count, 0.0))
        played = true
        :paContinue
      end

      stream.start
      40.times do
        PortAudio::C::Functions.Pa_Sleep(50)
        break if played
      end
      stream.stop
      stream.close
      expect(played).to be(true)
    end
  end
end

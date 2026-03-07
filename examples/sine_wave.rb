# frozen_string_literal: true

require "portaudio"

frequency = 440.0
phase = 0.0
duration_ms = 2_000

PortAudio.with_portaudio do
  output = PortAudio::Device.default_output
  unless output
    warn "No default output device available"
    next
  end

  sample_rate = output.default_sample_rate

  stream = PortAudio::Stream.new(
    output: { device: output.index, channels: 1, format: :float32 },
    sample_rate: sample_rate,
    frames_per_buffer: 256
  ) do |_in_ptr, out_ptr, frame_count, _time_info, _status, _user_data|
    samples = Array.new(frame_count) do
      value = Math.sin(phase * 2.0 * Math::PI)
      phase += frequency / sample_rate
      phase -= 1.0 if phase >= 1.0
      value
    end

    out_ptr.put_array_of_float(0, samples)
    :paContinue
  end

  begin
    stream.start
    PortAudio::C::Functions.Pa_Sleep(duration_ms)
  ensure
    stream.stop if stream.active?
    stream.close unless stream.closed?
  end
end

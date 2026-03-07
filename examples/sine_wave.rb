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
  remaining_frames = (sample_rate * (duration_ms / 1000.0)).round

  stream = PortAudio::Stream.new(
    output: { device: output.index, channels: 1, format: :float32 },
    sample_rate: sample_rate,
    frames_per_buffer: 256
  ) do |_in_ptr, out_ptr, frame_count, _time_info, _status, _user_data|
    samples = Array.new(frame_count) do
      next 0.0 unless remaining_frames.positive?

      value = Math.sin(phase * 2.0 * Math::PI)
      phase += frequency / sample_rate
      phase -= 1.0 if phase >= 1.0
      remaining_frames -= 1
      value
    end

    out_ptr.put_array_of_float(0, samples)
    remaining_frames.zero? ? :paComplete : :paContinue
  end

  begin
    stream.start
    sleep 0.1 while stream.active?
    raise stream.callback_error if stream.callback_error
  ensure
    stream.abort if stream.active?
    stream.close unless stream.closed?
  end
end

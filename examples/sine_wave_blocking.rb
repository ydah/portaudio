# frozen_string_literal: true

require "portaudio"

frequency = 440.0
phase = 0.0
duration_seconds = 2.0

PortAudio.with_portaudio do
  output = PortAudio::Device.default_output
  unless output
    warn "No default output device available"
    next
  end

  sample_rate = output.default_sample_rate
  frames = 256
  remaining_frames = (sample_rate * duration_seconds).round

  stream = PortAudio::BlockingStream.new(
    output: { device: output.index, channels: 1, format: :float32 },
    sample_rate: sample_rate,
    frames_per_buffer: frames
  )

  begin
    stream.start

    while remaining_frames.positive?
      frame_count = [remaining_frames, frames].min
      chunk = Array.new(frame_count) do
        value = Math.sin(phase * 2.0 * Math::PI)
        phase += frequency / sample_rate
        phase -= 1.0 if phase >= 1.0
        value
      end

      stream.write(chunk, frame_count)
      remaining_frames -= frame_count
    end
  ensure
    stream.stop if stream.active?
    stream.close unless stream.closed?
  end
end

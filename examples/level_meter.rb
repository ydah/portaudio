# frozen_string_literal: true

require "portaudio"

duration_seconds = 1.0

PortAudio.with_portaudio do
  input = PortAudio::Device.default_input
  unless input
    warn "No default input device available"
    next
  end

  frames = 256
  remaining_frames = (input.default_sample_rate * duration_seconds).round

  stream = PortAudio::BlockingStream.new(
    input: { device: input.index, channels: 1, format: :float32 },
    sample_rate: input.default_sample_rate,
    frames_per_buffer: frames
  )

  begin
    stream.start

    while remaining_frames.positive?
      frame_count = [remaining_frames, frames].min
      raw = stream.read(frame_count)
      samples = raw.unpack("e*")
      peak = samples.map(&:abs).max || 0.0
      bars = (peak * 50).round
      puts format("%0.3f %s", peak, "#" * bars)
      remaining_frames -= frame_count
    end
  ensure
    stream.stop if stream.active?
    stream.close unless stream.closed?
  end
end

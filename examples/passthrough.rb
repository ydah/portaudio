# frozen_string_literal: true

require "portaudio"

duration_seconds = 1.0

PortAudio.with_portaudio do
  input = PortAudio::Device.default_input
  output = PortAudio::Device.default_output
  unless input && output
    warn "No default input/output device available"
    next
  end

  sample_rate = [input.default_sample_rate, output.default_sample_rate].min
  frames = 256
  remaining_frames = (sample_rate * duration_seconds).round

  stream = PortAudio::BlockingStream.new(
    input: { device: input.index, channels: 1, format: :float32 },
    output: { device: output.index, channels: 1, format: :float32 },
    sample_rate: sample_rate,
    frames_per_buffer: frames
  )

  begin
    stream.start

    while remaining_frames.positive?
      frame_count = [remaining_frames, frames].min
      data = stream.read(frame_count)
      stream.write(data, frame_count)
      remaining_frames -= frame_count
    end
  ensure
    stream.stop if stream.active?
    stream.close unless stream.closed?
  end
end

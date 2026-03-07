# frozen_string_literal: true

require "portaudio"

duration_seconds = 1.0
output_path = "recording.raw.f32"

PortAudio.with_portaudio do
  input = PortAudio::Device.default_input
  unless input
    warn "No default input device available"
    next
  end

  sample_rate = input.default_sample_rate
  frames = 256
  remaining_frames = (sample_rate * duration_seconds).round

  stream = PortAudio::BlockingStream.new(
    input: { device: input.index, channels: 1, format: :float32 },
    sample_rate: sample_rate,
    frames_per_buffer: frames
  )

  raw = +""

  begin
    stream.start

    while remaining_frames.positive?
      frame_count = [remaining_frames, frames].min
      raw << stream.read(frame_count)
      remaining_frames -= frame_count
    end
  ensure
    stream.stop if stream.active?
    stream.close unless stream.closed?
  end

  File.binwrite(output_path, raw)
  puts "Wrote #{output_path} (#{raw.bytesize} bytes)"
end

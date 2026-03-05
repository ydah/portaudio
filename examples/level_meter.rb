# frozen_string_literal: true

require "portaudio"

PortAudio.with_portaudio do
  input = PortAudio::Device.default_input
  raise "No input device" unless input

  frames = 256

  stream = PortAudio::BlockingStream.new(
    input: { device: input.index, channels: 1, format: :float32 },
    sample_rate: input.default_sample_rate,
    frames_per_buffer: frames
  )

  stream.start

  50.times do
    raw = stream.read(frames)
    samples = raw.unpack("e*")
    peak = samples.map(&:abs).max || 0.0
    bars = (peak * 50).round
    puts format("%0.3f %s", peak, "#" * bars)
  end

  stream.stop
  stream.close
end

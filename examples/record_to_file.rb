# frozen_string_literal: true

require "portaudio"

PortAudio.with_portaudio do
  input = PortAudio::Device.default_input
  raise "No input device" unless input

  sample_rate = input.default_sample_rate
  frames = 256
  seconds = 1

  stream = PortAudio::BlockingStream.new(
    input: { device: input.index, channels: 1, format: :float32 },
    sample_rate: sample_rate,
    frames_per_buffer: frames
  )

  stream.start

  raw = +""
  (sample_rate / frames * seconds).to_i.times { raw << stream.read(frames) }

  stream.stop
  stream.close

  File.binwrite("recording.raw.f32", raw)
  puts "Wrote recording.raw.f32 (#{raw.bytesize} bytes)"
end

# frozen_string_literal: true

require "portaudio"

PortAudio.with_portaudio do
  input = PortAudio::Device.default_input
  output = PortAudio::Device.default_output
  raise "No input/output device" unless input && output

  sample_rate = [input.default_sample_rate, output.default_sample_rate].min
  frames = 256

  stream = PortAudio::BlockingStream.new(
    input: { device: input.index, channels: 1, format: :float32 },
    output: { device: output.index, channels: 1, format: :float32 },
    sample_rate: sample_rate,
    frames_per_buffer: frames
  )

  stream.start
  50.times do
    data = stream.read(frames)
    stream.write(data, frames)
  end
  stream.stop
  stream.close
end

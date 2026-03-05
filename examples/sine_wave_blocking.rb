# frozen_string_literal: true

require "portaudio"

frequency = 440.0
phase = 0.0

PortAudio.with_portaudio do
  output = PortAudio::Device.default_output
  raise "No output device" unless output

  sample_rate = output.default_sample_rate
  frames = 256

  stream = PortAudio::BlockingStream.new(
    output: { device: output.index, channels: 1, format: :float32 },
    sample_rate: sample_rate,
    frames_per_buffer: frames
  )

  stream.start

  (sample_rate / frames * 2).to_i.times do
    chunk = Array.new(frames) do
      value = Math.sin(phase * 2.0 * Math::PI)
      phase += frequency / sample_rate
      phase -= 1.0 if phase >= 1.0
      value
    end
    stream.write(chunk)
  end

  stream.stop
  stream.close
end

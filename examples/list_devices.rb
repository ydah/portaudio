# frozen_string_literal: true

require "portaudio"

PortAudio.with_portaudio do
  devices = PortAudio::Device.all

  if devices.empty?
    warn "No audio devices detected"
    next
  end

  devices.each do |device|
    puts format("%3d %-40s in=%2d out=%2d rate=%0.1f", device.index, device.name, device.max_input_channels,
                device.max_output_channels, device.default_sample_rate)
  end
end

# frozen_string_literal: true

require "portaudio"

PortAudio.with_portaudio do
  PortAudio::HostAPI.all.each do |api|
    puts "#{api.index}: #{api.name} (#{api.type}) devices=#{api.device_count}"
  end
end

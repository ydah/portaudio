# frozen_string_literal: true

require "portaudio"

PortAudio.with_portaudio do
  apis = PortAudio::HostAPI.all

  if apis.empty?
    warn "No host APIs detected"
    next
  end

  apis.each do |api|
    puts "#{api.index}: #{api.name} (#{api.type}) devices=#{api.device_count}"
  end
end

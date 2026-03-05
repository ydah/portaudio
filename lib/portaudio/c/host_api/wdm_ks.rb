# frozen_string_literal: true

require "rbconfig"

module PortAudio
  module C
    module HostAPI
      module WDMKS
        SUPPORTED = /mingw|mswin/i.match?(RbConfig::CONFIG["host_os"])
      end
    end
  end
end

# frozen_string_literal: true

module ::WerknetzPro
  class Engine < ::Rails::Engine
    engine_name PLUGIN_NAME
    isolate_namespace WerknetzPro
  end
end

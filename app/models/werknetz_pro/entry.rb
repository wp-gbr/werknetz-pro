# frozen_string_literal: true

module ::WerknetzPro
  class Entry < ::ActiveRecord::Base
    self.table_name = "werknetz_pro_entries"
    belongs_to :user
  end
end

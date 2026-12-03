# frozen_string_literal: true

module ::WerknetzPro
  # Speichert die Pro-Daten (Firmenprofil, Kunden, Angebote, Rechnungen, Termine …)
  # im Werknetz-Konto. Nur für Pro-Mitglieder – die Prüfung passiert hier auf dem Server.
  class SyncController < ::ApplicationController
    requires_plugin PLUGIN_NAME

    before_action :ensure_logged_in
    before_action :ensure_pro

    PREFIX = "wn-pro-"
    MAX_KEY_LENGTH = 120
    MAX_VALUE_BYTES = 4.megabytes
    MAX_KEYS = 300

    def show
      entries = Entry.where(user_id: current_user.id).pluck(:key, :value).to_h
      render json: { pro: true, entries: entries }
    end

    def update
      daten = JSON.parse(request.raw_post.presence || "{}")
      entries = daten["entries"].is_a?(Hash) ? daten["entries"] : {}
      deleted = daten["deleted"].is_a?(Array) ? daten["deleted"] : []

      entries.each do |key, value|
        raise Discourse::InvalidParameters.new(:entries) unless gueltiger_key?(key) && value.is_a?(String)
        raise Discourse::InvalidParameters.new(:entries) if value.bytesize > MAX_VALUE_BYTES
      end

      Entry.transaction do
        jetzt = Time.zone.now
        entries.each do |key, value|
          vorhanden = Entry.find_by(user_id: current_user.id, key: key)
          if vorhanden
            vorhanden.update!(value: value, updated_at: jetzt)
          else
            Entry.create!(user_id: current_user.id, key: key, value: value)
          end
        end
        keys = deleted.select { |k| gueltiger_key?(k) }
        Entry.where(user_id: current_user.id, key: keys).delete_all if keys.any?

        if Entry.where(user_id: current_user.id).count > MAX_KEYS
          raise Discourse::InvalidParameters.new(:entries)
        end
      end

      render json: success_json
    rescue JSON::ParserError
      raise Discourse::InvalidParameters.new(:body)
    end

    private

    def gueltiger_key?(key)
      key.is_a?(String) && key.start_with?(PREFIX) && key.length <= MAX_KEY_LENGTH
    end

    def ensure_pro
      raise Discourse::InvalidAccess.new unless ::WerknetzPro.pro?(current_user)
    end
  end
end

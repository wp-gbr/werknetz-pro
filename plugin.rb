# frozen_string_literal: true

# name: werknetz-pro
# about: Werknetz Pro – Speichern im Konto, serverseitige Pro-Sperre, Widerrufs- und Kündigungsfunktion
# version: 0.1.0
# authors: W&P GbR
# url: https://github.com/wp-gbr/werknetz-pro
# required_version: 3.3.0

enabled_site_setting :werknetz_pro_enabled

module ::WerknetzPro
  PLUGIN_NAME = "werknetz-pro"

  # Pro = Team (Admins/Moderatoren) oder Mitglied einer der Pro-Gruppen
  def self.pro?(user)
    return false if user.blank?
    return true if user.staff?

    namen = SiteSetting.werknetz_pro_group.to_s.split("|").map(&:strip).reject(&:blank?)
    return false if namen.empty?

    GroupUser.joins(:group).where(user_id: user.id, groups: { name: namen }).exists?
  end
end

require_relative "lib/werknetz_pro/engine"

after_initialize do
  # Für das Theme: ist der angemeldete Nutzer Pro? (serverseitig berechnet)
  add_to_serializer(:current_user, :werknetz_pro) { ::WerknetzPro.pro?(object) }
end

# frozen_string_literal: true

module ::WerknetzPro
  class Mailer < ::ActionMailer::Base
    def nachricht(to, subject, body)
      mail(
        to: to,
        from: SiteSetting.notification_email,
        subject: subject,
        body: body,
        content_type: "text/plain; charset=UTF-8",
      )
    end

    # Verschickt die Mail sofort; ein Mailfehler darf den Vorgang nicht abbrechen,
    # denn die Erklärung ist bereits gespeichert.
    def self.senden(to, subject, body)
      nachricht(to, subject, body).deliver_now
      true
    rescue StandardError => e
      Rails.logger.warn("[werknetz-pro] Mail an #{to} fehlgeschlagen: #{e.class}: #{e.message}")
      false
    end
  end
end

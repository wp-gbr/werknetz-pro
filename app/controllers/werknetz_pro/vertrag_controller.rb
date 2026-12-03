# frozen_string_literal: true

module ::WerknetzPro
  # Elektronische Kündigungs- (§ 312k BGB) und Widerrufsfunktion (§ 356a BGB).
  # Funktioniert auch ohne Anmeldung. Bestätigt den Eingang sofort per E-Mail
  # (Inhalt, Datum, Uhrzeit) und schickt eine Kopie an den Betreiber.
  class VertragController < ::ApplicationController
    requires_plugin PLUGIN_NAME

    skip_before_action :redirect_to_login_if_required, raise: false

    ARTEN = {
      "kuendigung" => "Kündigung",
      "widerruf" => "Widerruf",
    }.freeze

    # Grammatik: "deine Kündigung" / "deinen Widerruf", "Neue Kündigung" / "Neuer Widerruf"
    AKKUSATIV = { "kuendigung" => "deine Kündigung", "widerruf" => "deinen Widerruf" }.freeze
    GENITIV = { "kuendigung" => "deiner Kündigung", "widerruf" => "deines Widerrufs" }.freeze
    NEU = { "kuendigung" => "Neue Kündigung", "widerruf" => "Neuer Widerruf" }.freeze

    def create
      RateLimiter.new(nil, "werknetz-pro-vertrag-#{request.remote_ip}", 6, 1.hour).performed!

      art = params[:art].to_s
      raise Discourse::InvalidParameters.new(:art) unless ARTEN.key?(art)

      name = params[:name].to_s.strip[0, 200]
      email = params[:email].to_s.strip[0, 200]
      raise Discourse::InvalidParameters.new(:name) if name.blank?
      raise Discourse::InvalidParameters.new(:email) unless EmailAddressValidator.valid_value?(email)

      vertrag = params[:vertrag].to_s.strip[0, 200].presence || "Werknetz Pro"
      nachricht = params[:nachricht].to_s.strip[0, 2000]
      zeitpunkt =
        if art == "kuendigung"
          if params[:zeitpunkt].to_s == "ausserordentlich"
            "außerordentlich (aus wichtigem Grund)"
          else
            "ordentlich, zum nächstmöglichen Zeitpunkt"
          end
        end

      anfrage =
        Vertragsanfrage.create!(
          art: art,
          user_id: current_user&.id,
          name: name,
          email: email,
          vertrag: vertrag,
          zeitpunkt: zeitpunkt,
          nachricht: nachricht,
          ip_address: request.remote_ip,
        )

      zeit = anfrage.created_at.in_time_zone("Europe/Berlin").strftime("%d.%m.%Y um %H:%M:%S Uhr")
      bezeichnung = ARTEN[art]

      zeilen = []
      zeilen << "Hallo #{name},"
      zeilen << ""
      zeilen << "wir haben #{AKKUSATIV[art]} erhalten. Hier die Eingangsbestätigung:"
      zeilen << ""
      zeilen << "- Art: #{bezeichnung}"
      zeilen << "- Vertrag: #{vertrag}"
      zeilen << "- Zeitpunkt: #{zeitpunkt}" if zeitpunkt
      zeilen << "- Name: #{name}"
      zeilen << "- E-Mail: #{email}"
      zeilen << "- Benutzername: #{current_user.username}" if current_user
      zeilen << "- Nachricht: #{nachricht}" if nachricht.present?
      zeilen << "- Eingegangen am: #{zeit}"
      zeilen << "- Vorgangsnummer: #{anfrage.id}"
      zeilen << ""
      if art == "kuendigung"
        zeilen << "Wir bestätigen dir das genaue Vertragsende in Kürze gesondert."
      else
        zeilen << "Bereits gezahlte Beträge erstatten wir nach den Regeln der Widerrufsbelehrung innerhalb von 14 Tagen."
      end
      zeilen << ""
      zeilen << "Viele Grüße"
      zeilen << "W&P GbR – Werknetz"
      text = zeilen.join("\n")

      betreff = "Eingangsbestätigung #{GENITIV[art]} – Werknetz (Nr. #{anfrage.id})"
      mail_ok = Mailer.senden(email, betreff, text)

      kopie = SiteSetting.werknetz_pro_benachrichtigung_email.to_s.strip
      if EmailAddressValidator.valid_value?(kopie)
        Mailer.senden(kopie, "#{NEU[art]} (Nr. #{anfrage.id}) von #{name}", text)
      end

      render json: success_json.merge(nummer: anfrage.id, zeit: zeit, art: bezeichnung, mail: mail_ok)
    end
  end
end

module Localization
  extend ActiveSupport::Concern

  Language = Data.define(:code, :label, :flag)

  LANGUAGES = [
    Language.new("ko", "한국어", "kr"),
    Language.new("en", "English", "gb"),
    Language.new("ja", "日本語", "jp"),
    Language.new("zh-CN", "中文", "cn"),
    Language.new("fr", "Français", "fr"),
    Language.new("es", "Español", "es"),
    Language.new("de", "Deutsch", "de"),
    Language.new("pt-BR", "Português", "br"),
    Language.new("ru", "Русский", "ru")
  ].freeze

  included do
    around_action :switch_locale
  end

  private
    def switch_locale(&action)
      I18n.with_locale(current_locale, &action)
    end

    def current_locale
      supported_locale(cookies[:locale]) || locale_from_browser || I18n.default_locale
    end

    def supported_locale(code)
      LANGUAGES.map(&:code).find { |supported| supported == code }
    end

    # Accept-Language를 선호 순으로 보고 언어 부분(zh-TW의 zh)만 비교한다
    def locale_from_browser
      preferred = request.headers["Accept-Language"].to_s.split(",").map do |entry|
        tag, quality = entry.strip.split(/;\s*q=/)
        [ tag.to_s.split("-").first.to_s.downcase, quality ? quality.to_f : 1.0 ]
      end

      preferred.sort_by.with_index { |(_, quality), index| [ -quality, index ] }.each do |language, _|
        match = LANGUAGES.find { |supported| supported.code.split("-").first == language }
        return match.code if match
      end
      nil
    end
end

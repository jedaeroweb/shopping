require "test_helper"

class LocalizationTest < ActionDispatch::IntegrationTest
  test "every language has the same translation keys" do
    files = ->(code) { %W[config/locales/#{code}.yml config/locales/privacy.#{code}.yml] }
    keys = lambda do |code|
      files.(code).flat_map { |file| flatten_keys(YAML.load_file(Rails.root.join(file))[code]) }
                  .reject { |key| key.start_with?("number.") }.sort
    end

    Localization::LANGUAGES.each { |language| assert_equal keys.("ko"), keys.(language.code), language.code }
  end

  test "renders customer pages in every language with prices in won" do
    sign_in_as users(:one)
    users(:one).cart_items.create!(product: products(:shirt), quantity: 1)

    Localization::LANGUAGES.each do |language|
      patch locale_url, params: { code: language.code }
      [ root_url, product_url(products(:shirt)), cart_url, new_order_url, orders_url, edit_registration_url, privacy_url ].each do |url|
        get url
        assert_response :success
        assert_select "html[lang='#{language.code}']"
        assert_select ".language-menu button", Localization::LANGUAGES.size
      end
      get product_url(products(:shirt))
      assert_match(/₩|원/, css_select(".price").text, language.code)
    end
  end

  test "switching language returns to the same page and ignores unknown codes" do
    patch locale_url, params: { code: "en" }, headers: { "Referer" => new_session_url }
    assert_redirected_to new_session_url
    follow_redirect!
    assert_select "h1", "Sign in"

    patch locale_url, params: { code: "xx" }, headers: { "Referer" => "https://evil.example/" }
    assert_redirected_to root_url
    assert_equal "en", cookies[:locale]
  end

  test "follows the browser language until one is chosen" do
    { "fr-CA,en;q=0.8" => "fr", "xx, en;q=0.5, ja;q=0.9" => "ja", "zh-TW" => "zh-CN", "pt" => "pt-BR", "*" => "ko" }.each do |header, code|
      get root_url, headers: { "Accept-Language" => header }
      assert_select "html[lang='#{code}']"
    end
  end

  test "admin pages stay in Korean" do
    sign_in_as users(:admin)
    get admin_products_url, headers: { "Accept-Language" => "en" }

    assert_select "html[lang=ko]"
    assert_select ".language-menu", 0
  end

  test "footer shows the privacy link and address" do
    get root_url

    assert_select "footer a[href='#{privacy_path}']", "개인정보취급방침"
    assert_select "footer .language-menu[hidden]"
    assert_select "footer address", /Copyleft © 2020 Jedaeroweb/
  end

  private
    def flatten_keys(hash, prefix = nil)
      hash.flat_map do |key, value|
        path = [ prefix, key ].compact.join(".")
        value.is_a?(Hash) ? flatten_keys(value, path) : path
      end
    end
end

require "test_helper"

class LocalesTest < ActiveSupport::TestCase
  LOCALES_DIR = Rails.root.join("config/locales")

  test "every app locale defines the same keys as en" do
    reference = keys_for(:en)

    (I18n.available_locales - [:en]).each do |locale|
      keys = keys_for(locale)

      assert_empty reference - keys, "#{locale} is missing keys"
      assert_empty keys - reference, "#{locale} has keys not present in en"
    end
  end

  private

  def keys_for(locale)
    LOCALES_DIR.join(locale.to_s).glob("*.yml").flat_map do |file|
      data = YAML.safe_load_file(file, aliases: true).fetch(locale.to_s)
      flatten_keys(data)
    end.sort
  end

  def flatten_keys(hash, prefix = nil)
    hash.flat_map do |key, value|
      full_key = [prefix, key].compact.join(".")
      value.is_a?(Hash) ? flatten_keys(value, full_key) : [full_key]
    end
  end
end

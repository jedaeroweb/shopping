require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "rejects negative price and stock" do
    product = products(:shirt)
    product.assign_attributes(price: -1, stock: -1)

    assert_not product.valid?
    assert_equal %i[price stock], product.errors.attribute_names.sort
  end

  test "is sold out without stock" do
    assert products(:keyboard).sold_out?
    assert_not products(:shirt).sold_out?
  end
end

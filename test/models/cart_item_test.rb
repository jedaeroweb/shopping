require "test_helper"

class CartItemTest < ActiveSupport::TestCase
  test "quantity must be positive and within stock" do
    item = users(:one).cart_items.new(product: products(:shirt), quantity: 10)
    assert item.valid?

    [ 0, -1, 11 ].each do |quantity|
      item.quantity = quantity
      assert_not item.valid?, "#{quantity} should be invalid"
    end
  end
end

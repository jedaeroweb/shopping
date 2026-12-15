require "test_helper"

class ProductCategoryTest < ActiveSupport::TestCase
  test "requires a unique name" do
    assert_not ProductCategory.new(name: product_categories(:clothes).name).valid?
  end

  test "cannot be destroyed while it has products" do
    assert_no_difference("ProductCategory.count") { product_categories(:clothes).destroy }
  end
end

require "test_helper"

class Admin::ProductCategoriesControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:admin) }

  test "rejects non-admin users" do
    sign_in_as users(:one)
    get admin_product_categories_url

    assert_redirected_to root_url
  end

  test "creates a category and then destroys it" do
    get new_admin_product_category_url
    assert_response :success

    assert_difference("ProductCategory.count", 1) do
      post admin_product_categories_url, params: { product_category: { name: "식품", position: 3 } }
    end
    assert_redirected_to admin_product_categories_url

    assert_difference("ProductCategory.count", -1) do
      delete admin_product_category_url(ProductCategory.find_by!(name: "식품"))
    end
  end

  test "rejects a duplicate name" do
    post admin_product_categories_url, params: { product_category: { name: "의류", position: 3 } }

    assert_response :unprocessable_content
    assert_select "#error_explanation li"
  end

  test "updates a category" do
    get edit_admin_product_category_url(product_categories(:clothes))
    assert_response :success

    patch admin_product_category_url(product_categories(:clothes)), params: { product_category: { name: "패션" } }
    assert_equal "패션", product_categories(:clothes).reload.name
  end

  test "keeps a category that has products and explains why" do
    assert_no_difference("ProductCategory.count") do
      delete admin_product_category_url(product_categories(:clothes))
    end

    follow_redirect!
    assert_select ".flash.alert", /상품/
  end
end

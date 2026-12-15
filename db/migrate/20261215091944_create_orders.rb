class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      # 회원이 탈퇴해도 주문 기록은 남긴다
      t.references :user, foreign_key: true
      t.string :status, null: false, default: "pending"
      t.integer :total_price, null: false
      t.string :recipient_name, null: false
      t.string :phone, null: false
      t.string :postal_code, null: false
      t.string :address, null: false

      t.timestamps
    end
  end
end

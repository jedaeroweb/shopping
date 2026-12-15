# Devise도 bcrypt를 쓰므로 기존 비밀번호 해시는 has_secure_password에서 그대로 쓸 수 있다
class ConvertUsersToBuiltinAuthentication < ActiveRecord::Migration[8.1]
  def change
    remove_index :users, :reset_password_token, unique: true
    remove_column :users, :reset_password_token, :string
    remove_column :users, :reset_password_sent_at, :datetime
    remove_column :users, :remember_created_at, :datetime

    rename_column :users, :email, :email_address
    rename_column :users, :encrypted_password, :password_digest
    change_column_default :users, :email_address, from: "", to: nil
    change_column_default :users, :password_digest, from: "", to: nil
  end
end

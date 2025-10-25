class AddProfilePicToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :profile_pic, :string
  end
end

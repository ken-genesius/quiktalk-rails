require 'rails_helper'

RSpec.describe User, type: :model do
  # Test 1: Associations - has_many messages and roommembers
  it 'has many messages and roommembers' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')

    # Test messages association
    message = Message.create(user: user, room: room, body: 'Hello')
    expect(user.messages).to include(message)

    # Test roommembers association
    roommember = Roommember.create(user: user, room: room)
    expect(user.roommembers).to include(roommember)
  end

  # Test 2: Scopes - all_except scope
  it 'excludes specified user with all_except scope' do
    user1 = User.create(username: 'user1')
    user2 = User.create(username: 'user2')
    user3 = User.create(username: 'user3')

    result = User.all_except(user1.id)
    expect(result).to include(user2, user3)
    expect(result).not_to include(user1)
  end

  # Test 3: Callbacks - broadcasts after creation
  it 'broadcasts to users channel after creation' do
    expect {
      User.create(username: 'test_user')
    }.to have_broadcasted_to('users')
  end

  # Test 4: Validations - allows creation with or without attributes
  it 'can be created with or without username and profile_pic' do
    user_with_username = User.create(username: 'testuser')
    user_without_username = User.create
    user_with_duplicate = User.create(username: 'testuser')

    expect(user_with_username).to be_persisted
    expect(user_without_username).to be_persisted
    expect(user_with_duplicate).to be_persisted
  end

  # Test 5: Attributes - username and profile_pic can be set and updated
  it 'can set and update username and profile_pic' do
    user = User.create(username: 'oldname')

    expect(user.username).to eq('oldname')
    expect(user.profile_pic).to be_nil

    user.update(username: 'newname', profile_pic: 'https://example.com/pic.jpg')
    user.reload

    expect(user.username).to eq('newname')
    expect(user.profile_pic).to eq('https://example.com/pic.jpg')
  end

  # Test 6: CRUD - Create operation
  it 'creates a new user with attributes and timestamps' do
    expect {
      user = User.create(username: 'newuser', profile_pic: 'https://example.com/pic.jpg')
      expect(user).to be_persisted
      expect(user.username).to eq('newuser')
      expect(user.profile_pic).to eq('https://example.com/pic.jpg')
      expect(user.created_at).to be_present
      expect(user.updated_at).to be_present
    }.to change(User, :count).by(1)
  end

  # Test 7: CRUD - Read operation
  it 'can find users by id and username' do
    user = User.create(username: 'readuser')

    expect(User.find(user.id)).to eq(user)
    expect(User.find_by_username('readuser')).to eq(user)
    expect(User.find_by_username('nonexistent')).to be_nil
    expect { User.find(999999) }.to raise_error(ActiveRecord::RecordNotFound)
  end

  # Test 8: CRUD - Update and Delete operations
  it 'can update and delete users' do
    user = User.create(username: 'testuser')

    # Update
    user.update(username: 'updated')
    expect(user.reload.username).to eq('updated')

    # Delete
    user_id = user.id
    expect { user.destroy }.to change(User, :count).by(-1)
    expect { User.find(user_id) }.to raise_error(ActiveRecord::RecordNotFound)
  end

  # Test 9: Edge cases - special characters, unicode, and long strings
  it 'handles special characters, unicode, and long strings' do
    special_user = User.create(username: "user@#$%^&*()")
    unicode_user = User.create(username: '用户名🎉')
    long_user = User.create(username: 'a' * 1000)
    nil_user = User.create(username: nil)

    expect(special_user).to be_persisted
    expect(unicode_user).to be_persisted
    expect(long_user).to be_persisted
    expect(nil_user).to be_persisted
  end

  # Test 10: Integration - user workflow with rooms and messages
  it 'supports complete user workflow with rooms and messages' do
    user = User.create(username: 'chatuser')
    room = Room.create(name: 'Chat Room')

    # User joins room
    roommember = Roommember.create(user: user, room: room)
    expect(user.roommembers).to include(roommember)

    # User sends message
    message = Message.create(user: user, room: room, body: 'Hello!')
    expect(user.messages).to include(message)

    # User cannot be destroyed with associated messages (foreign key constraint)
    expect { user.destroy }.to raise_error(ActiveRecord::InvalidForeignKey)
  end
end

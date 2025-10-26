require 'rails_helper'

RSpec.describe Message, type: :model do
  # Test 1: Associations - belongs_to user and room
  it 'belongs to user and room' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')
    message = Message.create(user: user, room: room, body: 'Hello')

    expect(message.user).to eq(user)
    expect(message.room).to eq(room)
    expect(message).to be_persisted
  end

  # Test 2: Callbacks - has after_create_commit callback
  it 'has after_create_commit callback for broadcasting' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')

    # Verify message is created successfully (callback doesn't prevent creation)
    message = Message.create(user: user, room: room, body: 'Hello')
    expect(message).to be_persisted

    # Verify the callback is defined
    callbacks = Message._commit_callbacks.select { |cb| cb.kind == :after }
    expect(callbacks).not_to be_empty
  end

  # Test 3: Attributes and CRUD - create, read, update, delete
  it 'can create, read, update, and delete messages with body and image' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')

    # Create
    message = Message.create(
      user: user,
      room: room,
      body: 'Original message',
      image: 'https://example.com/image.jpg'
    )
    expect(message).to be_persisted
    expect(message.body).to eq('Original message')
    expect(message.image).to eq('https://example.com/image.jpg')
    expect(message.created_at).to be_present

    # Read
    found_message = Message.find(message.id)
    expect(found_message).to eq(message)

    # Update
    message.update(body: 'Updated message', image: 'https://example.com/new.jpg')
    expect(message.reload.body).to eq('Updated message')
    expect(message.image).to eq('https://example.com/new.jpg')

    # Delete
    message_id = message.id
    expect { message.destroy }.to change(Message, :count).by(-1)
    expect { Message.find(message_id) }.to raise_error(ActiveRecord::RecordNotFound)
  end

  # Test 4: Validations and edge cases
  it 'requires user and room but allows nil body and image' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')

    # Valid with body
    message_with_body = Message.create(user: user, room: room, body: 'Hello')
    expect(message_with_body).to be_persisted

    # Valid without body (nil)
    message_without_body = Message.create(user: user, room: room, body: nil)
    expect(message_without_body).to be_persisted

    # Valid with only image
    message_with_image = Message.create(user: user, room: room, image: 'https://example.com/pic.jpg')
    expect(message_with_image).to be_persisted

    # Invalid without user
    message_without_user = Message.new(room: room, body: 'Hello')
    expect(message_without_user.save).to be false

    # Invalid without room
    message_without_room = Message.new(user: user, body: 'Hello')
    expect(message_without_room.save).to be false
  end

  # Test 5: Integration - message workflow with user and room relationships
  it 'supports complete message workflow with associations' do
    user = User.create(username: 'chatuser')
    room = Room.create(name: 'Chat Room')

    # Create multiple messages
    message1 = Message.create(user: user, room: room, body: 'First message')
    message2 = Message.create(user: user, room: room, body: 'Second message')

    # Verify user has messages
    expect(user.messages).to include(message1, message2)
    expect(user.messages.count).to eq(2)

    # Verify room has messages
    expect(room.messages).to include(message1, message2)
    expect(room.messages.count).to eq(2)

    # Different user in same room
    another_user = User.create(username: 'anotheruser')
    message3 = Message.create(user: another_user, room: room, body: 'Third message')

    expect(room.messages.count).to eq(3)
    expect(another_user.messages).to include(message3)
    expect(another_user.messages).not_to include(message1, message2)
  end
end

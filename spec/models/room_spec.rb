require 'rails_helper'

RSpec.describe Room, type: :model do
  # Test 1: Associations - has_many messages and roommembers
  it 'has many messages and roommembers' do
    room = Room.create(name: 'Test Room')
    user = User.create(username: 'testuser')

    # Test messages association
    message = Message.create(user: user, room: room, body: 'Hello')
    expect(room.messages).to include(message)

    # Test roommembers association
    roommember = Roommember.create(user: user, room: room)
    expect(room.roommembers).to include(roommember)
  end

  # Test 2: Validations - unique name
  it 'validates uniqueness of name' do
    Room.create(name: 'Unique Room')
    duplicate_room = Room.new(name: 'Unique Room')

    expect(duplicate_room.save).to be false
    expect(duplicate_room.errors[:name]).to include('has already been taken')
  end

  # Test 3: Scopes - public_rooms scope
  it 'returns only public rooms with public_rooms scope' do
    public_room1 = Room.create(name: 'Public Room 1', is_private: false)
    public_room2 = Room.create(name: 'Public Room 2', is_private: false)
    private_room = Room.create(name: 'Private Room', is_private: true)

    public_rooms = Room.public_rooms
    expect(public_rooms).to include(public_room1, public_room2)
    expect(public_rooms).not_to include(private_room)
  end

  # Test 4: CRUD operations and attributes
  it 'can create, read, update, and delete rooms' do
    # Create
    room = Room.create(name: 'Chat Room', is_private: false)
    expect(room).to be_persisted
    expect(room.name).to eq('Chat Room')
    expect(room.is_private).to be false

    # Read
    found_room = Room.find(room.id)
    expect(found_room).to eq(room)

    # Update
    room.update(name: 'Updated Room', is_private: true)
    expect(room.reload.name).to eq('Updated Room')
    expect(room.is_private).to be true

    # Delete
    room_id = room.id
    expect { room.destroy }.to change(Room, :count).by(-1)
    expect { Room.find(room_id) }.to raise_error(ActiveRecord::RecordNotFound)
  end

  # Test 5: Class method - create_private_room
  it 'creates private room with users using create_private_room' do
    user1 = User.create(username: 'user1')
    user2 = User.create(username: 'user2')

    private_room = Room.create_private_room([ user1, user2 ], 'Private Chat')

    expect(private_room).to be_persisted
    expect(private_room.name).to eq('Private Chat')
    expect(private_room.is_private).to be true
    expect(private_room.roommembers.count).to eq(2)
    expect(private_room.roommembers.map(&:user)).to include(user1, user2)
  end
end

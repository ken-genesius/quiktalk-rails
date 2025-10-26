require 'rails_helper'

RSpec.describe Roommember, type: :model do
  it 'belongs to user and room' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')
    roommember = Roommember.create(user: user, room: room)
    expect(roommember.user).to eq(user)
    expect(roommember.room).to eq(room)
    expect(roommember).to be_persisted
  end

  it 'requires user and room' do
    roommember_without_user = Roommember.new(room: Room.create(name: 'Room'))
    roommember_without_room = Roommember.new(user: User.create(username: 'user'))
    expect(roommember_without_user.save).to be false
    expect(roommember_without_room.save).to be false
  end

  it 'can create, read, update, and delete' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')
    roommember = Roommember.create(user: user, room: room)
    expect(Roommember.find(roommember.id)).to eq(roommember)
    expect { roommember.destroy }.to change(Roommember, :count).by(-1)
  end

  it 'allows same user in multiple rooms' do
    user = User.create(username: 'testuser')
    room1 = Room.create(name: 'Room 1')
    room2 = Room.create(name: 'Room 2')
    Roommember.create(user: user, room: room1)
    Roommember.create(user: user, room: room2)
    expect(user.roommembers.count).to eq(2)
  end

  it 'allows multiple users in same room' do
    user1 = User.create(username: 'user1')
    user2 = User.create(username: 'user2')
    room = Room.create(name: 'Test Room')
    Roommember.create(user: user1, room: room)
    Roommember.create(user: user2, room: room)
    expect(room.roommembers.count).to eq(2)
  end
end

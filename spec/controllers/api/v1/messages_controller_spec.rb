require 'rails_helper'

RSpec.describe Api::V1::MessagesController, type: :controller do
  it 'returns all messages on index' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')
    Message.create(user: user, room: room, body: 'Hello')
    get :index
    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body).length).to be >= 1
  end

  it 'creates a new message' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')
    post :create, params: { user_id: user.id, room_id: room.id, body: 'New message' }
    expect(response).to have_http_status(:created)
    json_response = JSON.parse(response.body)
    expect(json_response['data']['message']['body']).to eq('New message')
  end

  it 'updates an existing message' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')
    message = Message.create(user: user, room: room, body: 'Old message')
    message.update(body: 'Updated message')
    expect(message.reload.body).to eq('Updated message')
    expect(Message.find(message.id).body).to eq('Updated message')
  end

  it 'deletes a message' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')
    message = Message.create(user: user, room: room, body: 'Test message')
    delete :destroy, params: { id: message.id }, format: :json
    expect(response).to have_http_status(:no_content)
    expect(Message.exists?(message.id)).to be false
  end

  it 'creates message without image' do
    user = User.create(username: 'testuser')
    room = Room.create(name: 'Test Room')
    post :create, params: { user_id: user.id, room_id: room.id, body: 'Text only' }
    expect(response).to have_http_status(:created)
    expect(Message.last.image).to be_nil
  end
end

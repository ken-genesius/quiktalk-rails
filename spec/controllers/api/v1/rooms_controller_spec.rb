require 'rails_helper'

RSpec.describe Api::V1::RoomsController, type: :controller do
  it 'returns only public rooms on index' do
    Room.create(name: 'Public Room', is_private: false)
    Room.create(name: 'Private Room', is_private: true)
    get :index
    expect(response).to have_http_status(:ok)
    json_response = JSON.parse(response.body)
    expect(json_response['data'].any? { |r| r['name'] == 'Private Room' }).to be false
  end

  it 'returns a specific room on show' do
    room = Room.create(name: 'Test Room')
    get :show, params: { id: room.id }
    expect(response).to have_http_status(:ok)
    json_response = JSON.parse(response.body)
    expect(json_response['name']).to eq('Test Room')
  end

  it 'creates a new room' do
    post :create, params: { name: 'New Room' }
    expect(response).to have_http_status(:created)
    json_response = JSON.parse(response.body)
    expect(json_response['data']['name']).to eq('New Room')
  end

  it 'updates an existing room' do
    room = Room.create(name: 'Old Name')
    put :update, params: { id: room.id, room: { name: 'New Name' } }
    expect(response).to have_http_status(:ok)
    expect(room.reload.name).to eq('New Name')
  end

  it 'initiates a private room between two users' do
    user1 = User.create(username: 'user1')
    user2 = User.create(username: 'user2')
    post :initiate_room, params: { currentId: user1.id, typeId: user2.id, typeName: 'user' }
    expect(response).to have_http_status(:ok)
    json_response = JSON.parse(response.body)
    expect(json_response['data']['typeData']['name']).to eq('user2')
  end
end


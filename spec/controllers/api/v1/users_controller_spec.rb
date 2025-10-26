require 'rails_helper'

RSpec.describe Api::V1::UsersController, type: :controller do
  it 'returns all users on index' do
    user1 = User.create(username: 'user1')
    user2 = User.create(username: 'user2')
    get :index
    expect(response).to have_http_status(:ok)
    json_response = JSON.parse(response.body)
    expect(json_response.length).to be >= 2
  end

  it 'returns a specific user on show' do
    user = User.create(username: 'testuser')
    get :show, params: { id: user.id }
    expect(response).to have_http_status(:ok)
    json_response = JSON.parse(response.body)
    expect(json_response['username']).to eq('testuser')
  end

  it 'creates a new user' do
    post :create, params: { user: { username: 'newuser' } }
    expect(response).to have_http_status(:created)
    json_response = JSON.parse(response.body)
    expect(json_response['user']['username']).to eq('newuser')
  end

  it 'updates an existing user' do
    user = User.create(username: 'oldname')
    put :update, params: { id: user.id, user: { username: 'newname' } }
    expect(response).to have_http_status(:ok)
    expect(user.reload.username).to eq('newname')
  end

  it 'returns users except specified id' do
    user1 = User.create(username: 'user1')
    user2 = User.create(username: 'user2')
    get :except, params: { id: user1.id }
    expect(response).to have_http_status(:ok)
    json_response = JSON.parse(response.body)
    expect(json_response['data'].any? { |u| u['id'] == user1.id }).to be false
  end
end


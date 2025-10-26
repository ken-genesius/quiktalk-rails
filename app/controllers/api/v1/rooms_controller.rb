class Api::V1::RoomsController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :set_room, only: %i[ show edit update destroy ]

  # GET /rooms or /rooms.json
  def index
    @rooms = Room.public_rooms

    render json: {
      message: "Rooms fetched successfully",
      data: @rooms
    }, status: :ok
  end

  # GET /rooms/1 or /rooms/1.json
  def show
    render json: @room
  end

  # GET /rooms/new
  def new
    @room = Room.new
  end

  def initiate_room
    currentUser = User.find(params[:currentId])
    typeId = params[:typeId]
    typeName = params[:typeName]

    single_room = nil
    targetName = nil

    if typeName == "user"
      targetUser = User.find(typeId)
      targetName = targetUser.username
      room_name = get_name(currentUser, targetUser)
      single_room = Room.where(name: room_name).first || Room.create_private_room([ currentUser, targetUser ], room_name)
    elsif typeName == "room"
      single_room = Room.find(typeId)
      targetName = single_room.name
    end

    messages = single_room.messages.order(created_at: :asc)

    messages_with_username = messages.map do |message|
      message.attributes.merge(user: message.user)
    end

    render json: {
      message: "Data fetched successfully",
      data: {
        typeName: typeName,
        typeData: {
          id: single_room.id,
          name: targetName,
          created_at: single_room.created_at,
          updated_at: single_room.updated_at
        },
        messages: messages_with_username
      }
    }, status: :ok
  end

  # GET /rooms/1/edit
  def edit
  end

  # POST /rooms or /rooms.json
  def create
    room = Room.create(name: params[:name])

    ActionCable.server.broadcast "RoomsChannel",
    {
      type: "newRoom",
      room: room
    }

    render json: {
      message: "Room created successfully",
      data: room
    }, status: :created
  end

  # PATCH/PUT /rooms/1 or /rooms/1.json
  def update
    if @room.update(room_params)
      render json: {
        message: "Room updated successfully",
        room: @room
      }, status: :ok
    else
      render json: {
        message: "Failed to update room",
        errors: @room.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /rooms/1 or /rooms/1.json
  def destroy
    @room.destroy!

    render json: {
      message: "Room deleted successfully"
    }, status: :ok
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_room
      @room = Room.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def room_params
      params.require(:room).permit(:name, :is_private)
    end

    def get_name(user1, user2)
      users = [ user1, user2 ].sort
      "private_#{users[0].id}.#{users[1].id}"
    end
end
